"""
AI 自然语言转SQL模块 - 集成RAG增强 + 多数据库方言适配
负责：调用大模型API，将用户自然语言问题转为SQL查询
支持：MySQL / 达梦 / SQLite 三种数据库的 SQL 方言自动适配
"""

import os
import re
import asyncio
from openai import OpenAI
from dotenv import load_dotenv
from db_manager import get_db_type

try:
    import chromadb
    from chromadb.config import Settings
    CHROMADB_AVAILABLE = True
except ImportError:
    CHROMADB_AVAILABLE = False
    chromadb = None
    Settings = None

load_dotenv()

client = OpenAI(
    api_key=os.getenv("AI_API_KEY"),
    base_url=os.getenv("AI_BASE_URL"),
)

MODEL = os.getenv("AI_MODEL", "deepseek-chat")

_cached_schema = None
_chroma_client = None
_chroma_collection = None

def get_cached_schema(get_schema_func):
    """获取缓存的表结构"""
    global _cached_schema
    if _cached_schema is None:
        _cached_schema = get_schema_func()
    return _cached_schema

def clear_schema_cache():
    """清除表结构缓存"""
    global _cached_schema
    _cached_schema = None

async def init_vector_db(schema: str):
    """初始化向量数据库"""
    global _chroma_client, _chroma_collection
    
    if not CHROMADB_AVAILABLE:
        print("   ⚠️  ChromaDB 未安装，跳过向量数据库初始化")
        _chroma_client = None
        return
    
    try:
        _chroma_client = chromadb.PersistentClient(
            path="./chroma_db",
            settings=Settings(anonymized_telemetry=False)
        )
        
        _chroma_collection = _chroma_client.get_or_create_collection(
            name="power_db_schema",
            metadata={"description": "电厂数据库表结构向量存储"}
        )
        
        documents = _split_schema_into_chunks(schema)
        if documents:
            ids = [f"doc_{i}" for i in range(len(documents))]
            _chroma_collection.add(documents=documents, ids=ids)
            
    except Exception as e:
        print(f"向量数据库初始化失败: {e}")
        _chroma_client = None

def _split_schema_into_chunks(schema: str, chunk_size: int = 500) -> list:
    """将表结构拆分为适合向量化的小块"""
    lines = schema.split('\n')
    chunks = []
    current_chunk = ""
    
    for line in lines:
        if len(current_chunk) + len(line) < chunk_size:
            current_chunk += line + "\n"
        else:
            if current_chunk.strip():
                chunks.append(current_chunk.strip())
            current_chunk = line + "\n"
    
    if current_chunk.strip():
        chunks.append(current_chunk.strip())
    
    return chunks

async def retrieve_relevant_schema(question: str, full_schema: str, top_k: int = 3) -> str:
    """根据用户问题检索相关的表结构"""
    if not _chroma_client or not _chroma_collection:
        return full_schema
    
    try:
        results = _chroma_collection.query(
            query_texts=[question],
            n_results=top_k
        )
        
        if results and results['documents'] and len(results['documents'][0]) > 0:
            relevant_chunks = results['documents'][0]
            return "\n\n".join(relevant_chunks)
        else:
            return full_schema
    except Exception as e:
        print(f"RAG检索失败，使用完整表结构: {e}")
        return full_schema

def build_prompt(question, table_schema):
    """构建发送给AI的Prompt（根据数据库类型生成不同规则）"""
    
    db_type = get_db_type()
    
    # 根据数据库类型生成不同的 SQL 语法规则
    if db_type == "mysql":
        dialect_rules = """
## MySQL 数据库SQL语法规则：
1. 只生成 SELECT 查询语句，绝对不能生成 INSERT/UPDATE/DELETE/DROP 等修改数据的语句
2. 表名和列名直接使用原名，MySQL 不需要用双引号包裹（除非表名/列名含特殊字符）
   - 正确：SELECT col1, col2 FROM units WHERE ...
   - 正确：SELECT * FROM power_daily WHERE stat_date >= '2024-01-01'
3. 字符串用单引号包裹，如 '合山电厂'
4. 分页/限制行数用 **LIMIT N**
   - 正确：SELECT * FROM units LIMIT 10
   - 错误：SELECT TOP 10 * FROM units
   - 错误：SELECT * FROM units WHERE ROWNUM <= 10
5. 日期字段请使用标准格式 'YYYY-MM-DD'
6. MySQL 不支持 ROWNUM，请用 LIMIT 或子查询模拟行号
7. 如果用户问的是模糊问题，尽量查询最相关的表
8. 只返回一条SQL语句，不要任何解释说明
9. 如果用户的问题无法用现有表结构回答，返回：SELECT '无法回答该问题' AS 提示
"""
    elif db_type == "dameng":
        dialect_rules = """
## 达梦数据库SQL语法规则（非常重要）：
1. 只生成 SELECT 查询语句，绝对不能生成 INSERT/UPDATE/DELETE/DROP 等修改数据的语句
2. 表名必须用**双引号**包裹（达梦表名常常包含下划线和数字，必须用双引号）
   - 正确：SELECT * FROM "bc1011" WHERE ...
   - 正确：SELECT * FROM "bc1011_link01" WHERE ...
   - 错误：SELECT * FROM bc1011_link01 WHERE ...  ← 不加引号会被解析成 OOP 成员访问！
3. 列名直接用原名，**不要**在列名前加表名（达梦不支持 table.column 形式）
   - 正确：SELECT col1, col2 FROM "table_name"
   - 错误：SELECT table_name.col1 FROM "table_name"  ← 表名.列名在达梦中是错误的！
4. 字符串用单引号包裹，如 '合山电厂'
5. 分页/限制行数用 **ROWNUM** 或 **LIMIT**，绝对不要用 TOP N
   - 正确：SELECT * FROM "table" WHERE ROWNUM <= 10
   - 错误：SELECT TOP 10 * FROM table
6. 日期字段请使用标准格式 'YYYY-MM-DD'
7. 如果涉及中文列名，保持原样（也不要加引号）
8. 只返回一条SQL语句，不要任何解释说明
9. 如果用户的问题无法用现有表结构回答，返回：SELECT '无法回答该问题' AS 提示
"""
    elif db_type == "sqlite":
        dialect_rules = """
## SQLite 数据库SQL语法规则：
1. 只生成 SELECT 查询语句，绝对不能生成 INSERT/UPDATE/DELETE/DROP 等修改数据的语句
2. 表名和列名直接使用原名，SQLite 不强制使用双引号
   - 正确：SELECT col1, col2 FROM units WHERE ...
3. 字符串用单引号包裹，如 '合山电厂'
4. 分页/限制行数用 **LIMIT N**
   - 正确：SELECT * FROM units LIMIT 10
   - 错误：SELECT TOP 10 * FROM units
5. 日期字段请使用标准格式 'YYYY-MM-DD'
6. SQLite 不支持 ROWNUM，请用 LIMIT 或子查询模拟
7. 只返回一条SQL语句，不要任何解释说明
8. 如果用户的问题无法用现有表结构回答，返回：SELECT '无法回答该问题' AS 提示
"""
    else:
        dialect_rules = """
## 通用SQL语法规则：
1. 只生成 SELECT 查询语句
2. 表名和列名直接使用原名
3. 字符串用单引号包裹
4. 分页用 LIMIT N
5. 日期字段用 'YYYY-MM-DD' 格式
"""
    
    prompt = f"""你是一个电厂数据查询助手。用户会用自然语言提问，你需要根据数据库表结构生成 SQL 查询语句。

{dialect_rules}

## 数据库表结构：
{table_schema}

## 用户问题：
{question}

## 请直接输出SQL："""
    
    return prompt

def question_to_sql(question, table_schema):
    """将自然语言问题转为SQL"""
    prompt = build_prompt(question, table_schema)
    
    try:
        response = client.chat.completions.create(
            model=MODEL,
            messages=[
                {"role": "system", "content": "你是一个专业的SQL生成助手，只输出SQL语句，不做任何解释。"},
                {"role": "user", "content": prompt}
            ],
            temperature=0.1,
            max_tokens=2000,
        )
        
        sql = response.choices[0].message.content.strip()
        
        # 去掉代码块标记
        if sql.startswith("```sql"):
            sql = sql[6:]
        if sql.startswith("```"):
            sql = sql[3:]
        if sql.endswith("```"):
            sql = sql[:-3]
        sql = sql.strip()
        
        # 安全检查
        sql_upper = sql.upper().strip()
        if not sql_upper.startswith("SELECT"):
            return {"sql": "", "error": "安全限制：只允许SELECT查询"}
        
        # 根据数据库类型进行方言转换
        db_type = get_db_type()
        if db_type == "dameng":
            sql = _convert_to_dm_sql(sql)
        elif db_type == "mysql":
            sql = _convert_to_mysql_sql(sql)
        elif db_type == "sqlite":
            sql = _convert_to_sqlite_sql(sql)
        
        return {"sql": sql, "error": None}
    
    except Exception as e:
        return {"sql": "", "error": f"AI服务调用失败: {str(e)}"}

def _convert_to_dm_sql(sql):
    """将AI生成的SQL转换为达梦数据库兼容的语法"""
    # 1. 去掉方括号包裹（SQL Server 风格）
    sql = re.sub(r'\[([^\]]+)\]', r'\1', sql)
    
    # 2. 把表名（FROM/JOIN 后）加上双引号
    def quote_table(m):
        kw = m.group(1)
        identifier = m.group(2)
        if identifier.startswith('"') and identifier.endswith('"'):
            return f"{kw} {identifier}"
        if re.match(r'^[a-zA-Z_][a-zA-Z0-9_]*$', identifier):
            return f'{kw} "{identifier}"'
        return f"{kw} {identifier}"
    sql = re.sub(
        r'\b(FROM|JOIN)\s+("[^"]+"|[a-zA-Z_][a-zA-Z0-9_]*)',
        quote_table,
        sql,
        flags=re.IGNORECASE
    )
    
    # 3. TOP N 转换为 ROWNUM
    top_pattern = re.compile(
        r'SELECT\s+TOP\s+(\d+)\s+(.*?)\s+FROM\s+',
        re.IGNORECASE | re.DOTALL
    )
    match = top_pattern.search(sql)
    if match:
        n = match.group(1)
        sql = f"SELECT * FROM ({sql}) t WHERE ROWNUM <= {n}"
    
    # 4. 函数语法兼容
    sql = re.sub(
        r"DATE_TRUNC\s*\(\s*'month'\s*,\s*CURRENT_TIMESTAMP\s*\)",
        "TRUNC(SYSDATE, 'MM')",
        sql,
        flags=re.IGNORECASE
    )
    sql = re.sub(
        r'\bCURRENT_TIMESTAMP\b',
        'SYSDATE',
        sql,
        flags=re.IGNORECASE
    )
    sql = re.sub(r'\bNOW\(\)', 'SYSDATE', sql, flags=re.IGNORECASE)
    sql = re.sub(r'\bGETDATE\(\)', 'SYSDATE', sql, flags=re.IGNORECASE)
    
    return sql

def _convert_to_mysql_sql(sql):
    """将AI生成的SQL转换为 MySQL 兼容的语法"""
    # 1. 去掉方括号包裹（SQL Server 风格）
    sql = re.sub(r'\[([^\]]+)\]', r'\1', sql)
    
    # 2. 去掉双引号包裹表名（MySQL 不强制）
    sql = re.sub(r'FROM\s+"([^"]+)"', r'FROM \1', sql, flags=re.IGNORECASE)
    sql = re.sub(r'JOIN\s+"([^"]+)"', r'JOIN \1', sql, flags=re.IGNORECASE)
    
    # 3. TOP N 转换为 LIMIT
    top_pattern = re.compile(
        r'SELECT\s+TOP\s+(\d+)\s+(.*?)\s+FROM\s+',
        re.IGNORECASE | re.DOTALL
    )
    match = top_pattern.search(sql)
    if match:
        n = match.group(1)
        rest = match.group(2)
        sql = re.sub(top_pattern, f"SELECT {rest} FROM ", sql)
        sql = sql.rstrip() + f" LIMIT {n}"
    
    # 4. ROWNUM 转换为 LIMIT（达梦/Oracle 风格）
    rownum_pattern = re.compile(r'WHERE\s+ROWNUM\s*<=\s*(\d+)', re.IGNORECASE)
    match = rownum_pattern.search(sql)
    if match:
        n = match.group(1)
        sql = re.sub(rownum_pattern, "", sql)
        sql = sql.rstrip() + f" LIMIT {n}"
    
    # 5. 函数语法兼容
    sql = re.sub(r'\bSYSDATE\b', 'NOW()', sql, flags=re.IGNORECASE)
    sql = re.sub(r'\bGETDATE\(\)', 'NOW()', sql, flags=re.IGNORECASE)
    sql = re.sub(r'\bCURDATE\(\)', 'CURDATE()', sql, flags=re.IGNORECASE)
    
    return sql

def _convert_to_sqlite_sql(sql):
    """将AI生成的SQL转换为 SQLite 兼容的语法"""
    # 1. 去掉方括号包裹（SQL Server 风格）
    sql = re.sub(r'\[([^\]]+)\]', r'\1', sql)
    
    # 2. 去掉双引号包裹表名（SQLite 不强制）
    sql = re.sub(r'FROM\s+"([^"]+)"', r'FROM \1', sql, flags=re.IGNORECASE)
    sql = re.sub(r'JOIN\s+"([^"]+)"', r'JOIN \1', sql, flags=re.IGNORECASE)
    
    # 3. TOP N / ROWNUM 转换为 LIMIT
    top_pattern = re.compile(
        r'SELECT\s+TOP\s+(\d+)\s+(.*?)\s+FROM\s+',
        re.IGNORECASE | re.DOTALL
    )
    match = top_pattern.search(sql)
    if match:
        n = match.group(1)
        rest = match.group(2)
        sql = re.sub(top_pattern, f"SELECT {rest} FROM ", sql)
        sql = sql.rstrip() + f" LIMIT {n}"
    
    rownum_pattern = re.compile(r'WHERE\s+ROWNUM\s*<=\s*(\d+)', re.IGNORECASE)
    match = rownum_pattern.search(sql)
    if match:
        n = match.group(1)
        sql = re.sub(rownum_pattern, "", sql)
        sql = sql.rstrip() + f" LIMIT {n}"
    
    # 4. 函数语法兼容
    sql = re.sub(r'\bSYSDATE\b', "DATE('now')", sql, flags=re.IGNORECASE)
    sql = re.sub(r'\bNOW\(\)', "DATE('now')", sql, flags=re.IGNORECASE)
    sql = re.sub(r'\bGETDATE\(\)', "DATE('now')", sql, flags=re.IGNORECASE)
    sql = re.sub(r'\bCURRENT_TIMESTAMP\b', "DATETIME('now')", sql, flags=re.IGNORECASE)
    
    return sql

def explain_result(question, sql, result):
    """用AI对查询结果进行自然语言解释"""
    if result.get("error"):
        return f"查询出错: {result['error']}"
    
    columns = result.get("columns", [])
    rows = result.get("rows", [])
    row_count = result.get("row_count", 0)
    
    if row_count == 0:
        return "查询完成，但没有找到匹配的数据。"
    
    result_summary = f"查询到 {row_count} 条数据。\n列: {', '.join(columns)}\n"
    for i, row in enumerate(rows[:5]):
        row_str = " | ".join(str(v) if v is not None else "NULL" for v in row)
        result_summary += f"第{i+1}行: {row_str}\n"
    if row_count > 5:
        result_summary += f"... 共 {row_count} 行"
    
    try:
        response = client.chat.completions.create(
            model=MODEL,
            messages=[
                {
                    "role": "system",
                    "content": "你是一个电厂运行数据分析师。请用简洁的中文解释查询结果，突出关键数据。"
                },
                {
                    "role": "user",
                    "content": f"用户问题: {question}\n执行的SQL: {sql}\n查询结果:\n{result_summary}\n请用2-3句话总结关键信息。"
                }
            ],
            temperature=0.3,
            max_tokens=300,
        )
        return response.choices[0].message.content.strip()
    except Exception:
        return f"查询到 {row_count} 条数据，AI解释暂时不可用。"

def suggest_questions(table_schema):
    """根据表结构，生成一些用户可能想问的示例问题"""
    try:
        response = client.chat.completions.create(
            model=MODEL,
            messages=[
                {
                    "role": "system",
                    "content": "你是一个电厂数据分析助手。"
                },
                {
                    "role": "user",
                    "content": f"根据以下数据库表结构，生成5个用户可能想问的问题示例。问题要简短、实用、贴近电厂日常运营。\n\n表结构:\n{table_schema}\n\n请用JSON数组格式返回，如: [\"问题1\", \"问题2\", ...]\n只返回JSON，不要其他内容。"
                }
            ],
            temperature=0.5,
            max_tokens=300,
        )
        content = response.choices[0].message.content.strip()
        import json
        if content.startswith("```"):
            content = content.split("\n", 1)[1].rsplit("```", 1)[0].strip()
        return json.loads(content)
    except Exception:
        return [
            "查询所有机组的基本信息",
            "最近7天的发电量统计",
            "发电量最高的机组排名",
            "本月销售电量汇总",
            "设备故障记录查询",
        ]