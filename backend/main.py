"""
问渠 - FastAPI 后端应用
问渠那得清如许，为有源头活水来 — 向数据之源提问，获取清澈洞察
提供：查询接口、表结构接口、示例问题接口、RAG检索接口
"""

import asyncio
import re
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse
from pydantic import BaseModel
import os
from dotenv import load_dotenv

from db_manager import get_table_schema, execute_query
from ai_service import (
    question_to_sql,
    explain_result,
    suggest_questions,
    get_cached_schema,
    clear_schema_cache,
    init_vector_db,
    retrieve_relevant_schema,
)

load_dotenv()

app = FastAPI(
    title="问渠 WenQu",
    description="问渠那得清如许，为有源头活水来 — 向数据之源提问，获取清澈洞察",
    version="2.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

static_dir = os.path.join(os.path.dirname(__file__), "static")
if os.path.exists(static_dir):
    app.mount("/static", StaticFiles(directory=static_dir), name="static")

PORT = int(os.getenv("PORT", "8000"))

class AskRequest(BaseModel):
    question: str

class AskResponse(BaseModel):
    question: str
    sql: str
    data: dict
    explanation: str
    error: str | None = None
    chart_type: str | None = None

@app.on_event("startup")
async def startup_event():
    print("=" * 60)
    print("  问渠 WenQu v2.0")
    print("  问渠那得清如许，为有源头活水来")
    print(f"  API Docs: http://localhost:{PORT}/docs")
    print("=" * 60)
    print("\nService started successfully!")
    print("Database will connect on first query.\n")

@app.post("/api/ask", summary="核心查询接口")
async def ask(request: AskRequest):
    """
    用户提问 → RAG检索相关表结构 → AI生成SQL → 查询数据库 → 返回结果
    """
    question = request.question.strip()
    
    if not question:
        raise HTTPException(status_code=400, detail="问题不能为空")
    
    try:
        full_schema = get_cached_schema(get_table_schema)
        
        relevant_schema = await retrieve_relevant_schema(question, full_schema)
        
        sql_result = question_to_sql(question, relevant_schema)
        if sql_result["error"]:
            return {
                "question": question,
                "sql": "",
                "data": {},
                "explanation": "",
                "error": sql_result["error"],
                "chart_type": None
            }

        sql = sql_result["sql"]

        query_result = execute_query(sql)
        if query_result.get("error"):
            return {
                "question": question,
                "sql": str(sql) if sql else "",
                "data": {},
                "explanation": "",
                "error": query_result["error"],
                "chart_type": None
            }
        
        explanation = ""
        try:
            explanation = await asyncio.to_thread(
                explain_result, question, sql, query_result
            )
        except Exception:
            explanation = ""
        
        chart_type = recommend_chart_type(query_result)

        # 把 query_result 强转成纯 dict，避免残留 java 类型
        return {
            "question": question,
            "sql": str(sql) if sql else "",
            "data": {
                "columns": list(query_result.get("columns", [])),
                "rows": [list(r) for r in query_result.get("rows", [])],
                "row_count": int(query_result.get("row_count", 0)),
            },
            "explanation": str(explanation) if explanation else "",
            "chart_type": chart_type,
            "error": None
        }
    
    except Exception as e:
        # 数据库连接等异常不抛 500，而是返回包含错误信息的正常响应
        return {
            "question": question,
            "sql": "",
            "data": {},
            "explanation": "",
            "error": f"服务异常: {str(e)}",
            "chart_type": None
        }

def _is_meaningless_column(name: str) -> bool:
    """系统/无效列名：ID、审计字段、URL、含 SQL 残留字符的字段"""
    if not name or not isinstance(name, str):
        return True
    n = name.strip().lower()
    # 包含 SQL 残留字符（AI 生成错误 SQL 时字段名会混入 SQL 片段）
    if any(c in name for c in ['"', ')', '(', ';', '\\', "values", "select"]):
        return True
    # 系统/审计列名
    sys_keywords = [
        "id", "uuid", "guid",
        "create_user", "create_by", "creator",
        "update_user", "update_by", "updater",
        "create_time", "update_time", "create_date", "update_date",
        "delete_flag", "is_delete", "deleted",
        "tenant_id", "org_id",
        "url", "path", "expression", "remark", "memo", "description", "desc",
    ]
    for kw in sys_keywords:
        if n == kw or n.endswith("_" + kw) or n.startswith(kw + "_"):
            return True
    # 纯下划线/数字
    if re.fullmatch(r"[_0-9]+", n):
        return True
    return False


def _is_date_column(name: str, sample_values: list) -> bool:
    n = (name or "").lower()
    # 强信号：列名含 date/time/datetime/ts 等
    strong_kw = ["date", "time", "datetime", "timestamp", "ts_", "_ts", "日期", "时间"]
    if any(k in n for k in strong_kw):
        return True
    # 弱信号：day/month/year，需配合样本值正则
    weak_kw = ["day", "month", "year", "年月"]
    if any(k in n for k in weak_kw):
        date_re = re.compile(r"^\s*\d{4}[-/]\d{1,2}([-/]\d{1,2})?([ T]\d{1,2}:\d{2}(:\d{2})?)?\s*$")
        hit = 0
        for v in sample_values[:5]:
            s = str(v) if v is not None else ""
            if date_re.match(s):
                hit += 1
        return hit >= max(1, len(sample_values[:5]) // 2)
    # 无关键字，按样本值正则
    date_re = re.compile(r"^\s*\d{4}[-/]\d{1,2}([-/]\d{1,2})?([ T]\d{1,2}:\d{2}(:\d{2})?)?\s*$")
    hit = 0
    for v in sample_values[:5]:
        s = str(v) if v is not None else ""
        if date_re.match(s):
            hit += 1
    return hit >= max(1, len(sample_values[:5]) // 2)


def _is_numeric_column(name: str, sample_values: list) -> bool:
    num_kw = [
        "amount", "count", "num", "qty", "quantity", "total", "sum",
        "value", "price", "rate", "ratio", "score",
        "发电量", "电量", "功率", "负荷", "用", "量", "率", "价", "额", "数",
    ]
    n = (name or "").lower()
    if any(k in n for k in num_kw):
        return True
    nums = 0
    total = 0
    for v in sample_values[:10]:
        if v is None or v == "":
            continue
        total += 1
        if isinstance(v, (int, float)):
            nums += 1
        else:
            try:
                float(str(v))
                nums += 1
            except (ValueError, TypeError):
                pass
    return total > 0 and nums / total >= 0.7


def _is_category_column(name: str, sample_values: list) -> bool:
    cat_kw = [
        "name", "type", "category", "kind", "class", "group", "status",
        "code", "no", "level", "region", "province", "city", "area",
        "机组", "名称", "类型", "类别", "状态", "区域", "等级", "编码", "代码",
    ]
    n = (name or "").lower()
    if any(k in n for k in cat_kw):
        return True
    return False


def recommend_chart_type(data: dict):
    """
    智能推荐图表。
    返回: { "type": "bar|line|pie|table", "x_column": str|None,
            "y_columns": [str], "reason": str }
    """
    empty = {"type": "table", "x_column": None, "y_columns": [], "reason": "无数据"}

    if not data or not data.get("columns") or not data.get("rows"):
        return empty

    columns = [str(c) for c in data["columns"]]
    rows = data["rows"]
    row_count = data.get("row_count", len(rows))

    if row_count < 1 or len(columns) < 1:
        return empty

    # 1. 过滤掉系统/无效列
    valid_cols = [c for c in columns if not _is_meaningless_column(c)]
    if not valid_cols:
        # 全是系统列，退化为表
        return {"type": "table", "x_column": None, "y_columns": [], "reason": "无可视化业务字段"}

    # 2. 准备每列的样本值
    col_idx = {c: columns.index(c) for c in valid_cols}
    samples = {c: [r[col_idx[c]] for r in rows[:20] if col_idx[c] < len(r)] for c in valid_cols}

    # 3. 分类每列
    # 优先级：分类列名(强信号) > 数值(强信号) > 日期(弱信号)
    # 若列名明确是分类(code/name/type 等)，即使值像数字也归类为分类
    date_cols = [c for c in valid_cols if _is_date_column(c, samples[c])]
    category_cols = [c for c in valid_cols if c not in date_cols and _is_category_column(c, samples[c])]
    numeric_cols = [
        c for c in valid_cols
        if c not in date_cols and c not in category_cols and _is_numeric_column(c, samples[c])
    ]
    # 数值/日期外的剩余列：若去重后唯一值数 <= 20 也算分类
    other_cols = [c for c in valid_cols if c not in date_cols and c not in numeric_cols and c not in category_cols]
    for c in other_cols:
        uniq = set(str(v) for v in samples[c] if v is not None)
        if 0 < len(uniq) <= max(20, row_count // 2):
            category_cols.append(c)
        else:
            numeric_cols.append(c)

    # 4. 决策
    # 4.1 日期 + 数值 -> 折线
    if date_cols and numeric_cols:
        return {
            "type": "line",
            "x_column": date_cols[0],
            "y_columns": numeric_cols[:5],
            "reason": f"时间序列「{date_cols[0]}」+ 数值字段",
        }
    # 4.2 分类 + 1 个数值 -> 饼/柱
    if category_cols and numeric_cols:
        x = category_cols[0]
        ys = numeric_cols[:5]
        if row_count <= 8 and len(numeric_cols) == 1:
            return {"type": "pie", "x_column": x, "y_columns": ys, "reason": f"分类「{x}」占比"}
        return {"type": "bar", "x_column": x, "y_columns": ys, "reason": f"分类「{x}」数值对比"}
    # 4.3 仅数值
    if numeric_cols and not category_cols and not date_cols:
        if row_count <= 20:
            return {
                "type": "bar",
                "x_column": None,
                "y_columns": numeric_cols[:5],
                "reason": "数值字段对比",
            }
        return {
            "type": "line",
            "x_column": None,
            "y_columns": numeric_cols[:5],
            "reason": "数值趋势",
        }
    # 4.4 仅分类
    if category_cols and not numeric_cols:
        return {
            "type": "table",
            "x_column": category_cols[0],
            "y_columns": [],
            "reason": "仅分类字段，使用表格",
        }
    # 4.5 兜底：表格
    return {"type": "table", "x_column": valid_cols[0], "y_columns": [], "reason": "未识别业务结构"}

@app.get("/api/schema", summary="获取数据库表结构")
async def get_schema():
    """获取数据库所有表的结构信息"""
    try:
        clear_schema_cache()
        table_schema = get_table_schema()
        return {"schema": table_schema}
    except Exception as e:
        # 数据库连接异常时返回友好错误，不抛 500 导致服务崩溃
        return {"schema": "", "error": str(e)}

@app.get("/api/suggestions", summary="获取推荐的示例问题")
async def get_suggestions():
    """返回默认的示例问题列表（不连接数据库，避免崩溃）"""
    default_questions = [
        "查询各机组的发电量统计",
        "最近7天的发电量趋势",
        "查找发电量最高的机组",
        "查询机组运行状态统计",
        "本月各机组电量对比"
    ]
    # 暂不根据表结构生成问题，避免触发数据库连接导致进程崩溃
    return {"suggestions": default_questions}

@app.get("/", summary="首页")
async def index():
    """返回前端页面"""
    index_path = os.path.join(os.path.dirname(__file__), "static", "index.html")
    if os.path.exists(index_path):
        return FileResponse(index_path)
    return {"message": "问渠 WenQu v2.0 - 向数据之源提问，获取清澈洞察"}

@app.get("/api/health", summary="健康检查")
async def health_check():
    """检查服务状态（不连接数据库，避免崩溃）"""
    from db_manager import _check_java, _jdbc_driver_path
    import os

    java_ok = _check_java()
    driver_exists = os.path.exists(_jdbc_driver_path) if _jdbc_driver_path else False

    # 数据库状态：仅检测配置是否完整，不实际连接
    # 返回 disconnected 让前端状态显示一致
    db_status = "connected" if (java_ok and driver_exists) else "disconnected"

    return {
        "status": "ok",
        "version": "2.0.0",
        "service": "wenqu",
        "database": db_status,
        "features": ["NL2SQL", "RAG", "Charts"]
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=PORT)
