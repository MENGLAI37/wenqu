"""
数据库连接与表结构读取模块 - 多数据库支持
负责：连接多种数据库（MySQL/达梦/SQLite）、读取表结构、执行查询
支持的数据库类型通过 DB_TYPE 环境变量配置
"""

import os
import subprocess
from dotenv import load_dotenv

load_dotenv()

# 数据库类型配置（mysql/dameng/sqlite）
DB_TYPE = os.getenv("DB_TYPE", "mysql").lower().strip()

# ========================================
# MySQL 配置
# ========================================
_mysql_host = os.getenv("DB_HOST", "localhost")
_mysql_port = int(os.getenv("DB_PORT", "3306"))
_mysql_name = os.getenv("DB_NAME", "power_plant_demo")
_mysql_user = os.getenv("DB_USER", "root")
_mysql_password = os.getenv("DB_PASSWORD", "")

# ========================================
# 达梦配置（JDBC）
# ========================================
_jdbc_driver_path = os.getenv("DB_JDBC_DRIVER", "")
_jdbc_driver_class = "dm.jdbc.driver.DmDriver"
_jdbc_url = (
    f"jdbc:dm://{os.getenv('DB_HOST')}:{os.getenv('DB_PORT')}/{os.getenv('DB_NAME')}"
)
_jdbc_user = os.getenv("DB_USER", "")
_jdbc_password = os.getenv("DB_PASSWORD", "")

# ========================================
# SQLite 配置
# ========================================
_sqlite_path = os.getenv("DB_PATH", "./database/power_plant_demo.db")

# ========================================
# Java 环境检测（仅达梦需要）
# ========================================
_JAVA_AVAILABLE = None
_JAVA_EXE_PATH = os.getenv("JAVA_EXE", "").strip().strip('"').strip("'")

def _extract_java_major_version(version_text: str) -> int:
    """从 java -version 输出中提取主版本号"""
    import re
    match = re.search(r'version\s+"(\d+)(?:\.(\d+))?', version_text)
    if not match:
        return 0
    major = int(match.group(1))
    minor = match.group(2)
    if major == 1 and minor:
        return int(minor)
    return major

def _check_java():
    """检测 Java 是否可用且版本 >= 9（仅达梦需要）"""
    global _JAVA_AVAILABLE
    if _JAVA_AVAILABLE is not None:
        return _JAVA_AVAILABLE
    java_cmd = None
    if _JAVA_EXE_PATH and os.path.exists(_JAVA_EXE_PATH):
        java_cmd = _JAVA_EXE_PATH
    else:
        java_cmd = "java"
    try:
        result = subprocess.run(
            [java_cmd, "-version"],
            capture_output=True,
            timeout=5,
            creationflags=subprocess.CREATE_NO_WINDOW
        )
        version_text = result.stderr.decode('utf-8', errors='ignore') + result.stdout.decode('utf-8', errors='ignore')
        major = _extract_java_major_version(version_text)
        _JAVA_AVAILABLE = major >= 9
    except Exception:
        _JAVA_AVAILABLE = False
    return _JAVA_AVAILABLE

def _jvm_started():
    """检查 JVM 是否已启动（仅达梦）"""
    try:
        import jpype
        return jpype.isJVMStarted()
    except Exception:
        return False

# ========================================
# 连接获取函数（按数据库类型）
# ========================================

def get_connection():
    """获取数据库连接（根据 DB_TYPE 自动选择）"""
    if DB_TYPE == "mysql":
        return _get_mysql_connection()
    elif DB_TYPE == "dameng":
        return _get_dameng_connection()
    elif DB_TYPE == "sqlite":
        return _get_sqlite_connection()
    else:
        raise ValueError(f"不支持的数据库类型: {DB_TYPE}，请配置 DB_TYPE=mysql/dameng/sqlite")

def _get_mysql_connection():
    """获取 MySQL 连接"""
    import mysql.connector
    conn = mysql.connector.connect(
        host=_mysql_host,
        port=_mysql_port,
        database=_mysql_name,
        user=_mysql_user,
        password=_mysql_password,
        charset='utf8mb4',
        autocommit=True
    )
    return conn

def _get_dameng_connection():
    """获取达梦数据库连接（JDBC）"""
    import jaydebeapi
    if not _check_java():
        raise RuntimeError("Java 环境未找到或不可用，请安装 Java 9+")
    if not os.path.exists(_jdbc_driver_path):
        raise FileNotFoundError(f"JDBC驱动不存在: {_jdbc_driver_path}")
    if not _jvm_started():
        import jpype
        jvmpath = None
        if _JAVA_EXE_PATH and os.path.exists(_JAVA_EXE_PATH):
            java_dir = os.path.dirname(_JAVA_EXE_PATH)
            candidate = os.path.join(java_dir, "server", "jvm.dll")
            if os.path.exists(candidate):
                jvmpath = candidate
        classpath_args = f"-Djava.class.path={_jdbc_driver_path}"
        if jvmpath:
            jpype.startJVM(jvmpath, classpath_args)
        else:
            jpype.startJVM(classpath_args)
    conn = jaydebeapi.connect(
        _jdbc_driver_class,
        _jdbc_url,
        [_jdbc_user, _jdbc_password],
        _jdbc_driver_path
    )
    return conn

def _get_sqlite_connection():
    """获取 SQLite 连接"""
    import sqlite3
    if not os.path.exists(_sqlite_path):
        raise FileNotFoundError(f"SQLite 数据库文件不存在: {_sqlite_path}")
    conn = sqlite3.connect(_sqlite_path)
    return conn

# ========================================
# 表结构读取函数（按数据库类型）
# ========================================

def get_table_schema():
    """读取数据库中所有用户表的表结构信息"""
    if DB_TYPE == "mysql":
        return _get_mysql_schema()
    elif DB_TYPE == "dameng":
        return _get_dameng_schema()
    elif DB_TYPE == "sqlite":
        return _get_sqlite_schema()
    else:
        raise ValueError(f"不支持的数据库类型: {DB_TYPE}")

def _get_mysql_schema():
    """读取 MySQL 表结构"""
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT TABLE_NAME
        FROM INFORMATION_SCHEMA.TABLES
        WHERE TABLE_SCHEMA = %s AND TABLE_TYPE = 'BASE TABLE'
        ORDER BY TABLE_NAME
    """, (_mysql_name,))
    tables = [row[0] for row in cursor.fetchall()]

    schema_parts = []
    for table in tables:
        cursor.execute("""
            SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE,
                   COLUMN_COMMENT
            FROM INFORMATION_SCHEMA.COLUMNS
            WHERE TABLE_SCHEMA = %s AND TABLE_NAME = %s
            ORDER BY ORDINAL_POSITION
        """, (_mysql_name, table))
        columns = cursor.fetchall()

        col_desc = []
        for col_name, col_type, nullable, comment in columns:
            desc = f"    {col_name} ({col_type}"
            desc += f", {'可空' if nullable == 'YES' else '非空'})"
            if comment:
                desc += f" COMMENT '{comment}'"
            col_desc.append(desc)

        # 示例数据
        sample_data = ""
        try:
            cursor.execute(f"SELECT * FROM `{table}` LIMIT 3")
            rows = cursor.fetchall()
            if rows:
                sample_lines = []
                for row in rows:
                    row_str = " | ".join(str(v) if v is not None else "NULL" for v in row)
                    sample_lines.append(f"      {row_str}")
                sample_data = "\n    示例数据:\n" + "\n".join(sample_lines)
        except Exception:
            sample_data = "    (无法获取示例数据)"

        schema_parts.append(
            f'  表名: {table}\n'
            f"    列信息:\n" + "\n".join(col_desc) + "\n"
            + sample_data
        )

    cursor.close()
    conn.close()

    return "数据库表结构如下:\n\n" + "\n\n".join(schema_parts)

def _get_dameng_schema():
    """读取达梦表结构（原有逻辑）"""
    conn = get_connection()
    cursor = conn.cursor()

    def _to_str(value):
        if value is None:
            return ""
        return str(value)

    cursor.execute("""
        SELECT TABLE_NAME
        FROM USER_TABLES
        ORDER BY TABLE_NAME
    """)
    tables = [_to_str(row[0]) for row in cursor.fetchall()]

    schema_parts = []
    for table in tables:
        cursor.execute(f"""
            SELECT COLUMN_NAME, DATA_TYPE, NULLABLE,
                   DATA_LENGTH
            FROM USER_TAB_COLUMNS
            WHERE TABLE_NAME = '{table}'
            ORDER BY COLUMN_ID
        """)
        columns = cursor.fetchall()

        col_desc = []
        for col_name, data_type, nullable, max_len in columns:
            col_name = _to_str(col_name)
            data_type = _to_str(data_type)
            nullable = _to_str(nullable)
            max_len = _to_str(max_len) if max_len is not None else None
            desc = f"    {col_name} ({data_type}"
            if max_len:
                desc += f"({max_len})"
            desc += f", {'可空' if nullable == 'Y' else '非空'})"
            col_desc.append(desc)

        sample_data = ""
        try:
            cursor.execute(f'SELECT * FROM "{table}" WHERE ROWNUM <= 3')
            rows = cursor.fetchall()
            if rows:
                sample_lines = []
                for row in rows:
                    row_str = " | ".join(_to_str(v) if v is not None else "NULL" for v in row)
                    sample_lines.append(f"      {row_str}")
                sample_data = "\n    示例数据:\n" + "\n".join(sample_lines)
        except Exception:
            sample_data = "    (无法获取示例数据)"

        schema_parts.append(
            f'  表名: {table}\n'
            f"    列信息:\n" + "\n".join(col_desc) + "\n"
            + sample_data
        )

    cursor.close()
    conn.close()

    return "数据库表结构如下:\n\n" + "\n\n".join(schema_parts)

def _get_sqlite_schema():
    """读取 SQLite 表结构"""
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT name FROM sqlite_master
        WHERE type='table' AND name NOT LIKE 'sqlite_%'
        ORDER BY name
    """)
    tables = [row[0] for row in cursor.fetchall()]

    schema_parts = []
    for table in tables:
        cursor.execute(f"PRAGMA table_info(`{table}`)")
        columns = cursor.fetchall()

        col_desc = []
        for col in columns:
            col_name = col[1]
            col_type = col[2]
            nullable = "可空" if col[3] == 0 else "非空"
            desc = f"    {col_name} ({col_type}, {nullable})"
            col_desc.append(desc)

        sample_data = ""
        try:
            cursor.execute(f"SELECT * FROM `{table}` LIMIT 3")
            rows = cursor.fetchall()
            if rows:
                sample_lines = []
                for row in rows:
                    row_str = " | ".join(str(v) if v is not None else "NULL" for v in row)
                    sample_lines.append(f"      {row_str}")
                sample_data = "\n    示例数据:\n" + "\n".join(sample_lines)
        except Exception:
            sample_data = "    (无法获取示例数据)"

        schema_parts.append(
            f'  表名: {table}\n'
            f"    列信息:\n" + "\n".join(col_desc) + "\n"
            + sample_data
        )

    cursor.close()
    conn.close()

    return "数据库表结构如下:\n\n" + "\n\n".join(schema_parts)

# ========================================
# 查询执行函数（通用）
# ========================================

def execute_query(sql):
    """执行SQL查询并返回结果"""
    conn = get_connection()
    cursor = conn.cursor()

    def _to_python(value):
        """把值转换为 Python 原生类型"""
        if value is None:
            return None
        if hasattr(value, "toString"):
            try:
                return str(value)
            except Exception:
                return None
        if isinstance(value, (str, int, float, bool)):
            return value
        return str(value)

    try:
        cursor.execute(sql)

        if cursor.description:
            columns = [_to_python(desc[0]) for desc in cursor.description]
            rows = []
            for row in cursor.fetchall():
                rows.append([_to_python(cell) for cell in row])
            result = {
                "columns": columns,
                "rows": rows,
                "row_count": len(rows)
            }
        else:
            conn.commit()
            result = {
                "columns": [],
                "rows": [],
                "row_count": _to_python(cursor.rowcount),
                "message": f"执行成功，影响 {_to_python(cursor.rowcount)} 行"
            }

    except Exception as e:
        result = {
            "columns": [],
            "rows": [],
            "row_count": 0,
            "error": str(e)
        }

    cursor.close()
    conn.close()
    return result

def get_db_type():
    """返回当前数据库类型"""
    return DB_TYPE