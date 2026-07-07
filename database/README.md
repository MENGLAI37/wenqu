# Database Setup Guide / 数据库初始化指南

[English](#english) | [中文](#中文)

---

## 中文

### 概述

本项目包含一套完整的电厂业务演示数据库，覆盖组织架构、机组发电量、市场营销、设备运维、通知公告等五大业务模块。

### 支持的数据库类型

| 数据库 | 状态 | 说明 |
|---|---|---|
| **MySQL** | ✅ 推荐 | 本地演示用，初始化简单 |
| **达梦 (Dameng)** | ✅ 支持 | 企业生产环境 |
| **SQLite** | ✅ 支持 | 最轻量，无需额外服务 |

### 快速初始化（MySQL）

#### 方式一：命令行（推荐）

```bash
# 登录 MySQL
mysql -u root -p

# 执行建表脚本
source /path/to/power-ai-assistant/database/mysql_schema.sql

# 执行示例数据脚本（英文版，避免编码问题）
source /path/to/power-ai-assistant/database/mysql_data_simple.sql

# 验证
USE power_plant_demo;
SHOW TABLES;
SELECT COUNT(*) FROM units;       -- 应该返回 10
SELECT COUNT(*) FROM power_daily; -- 应该返回 240
```

#### 方式二：Docker（无需手动安装 MySQL）

使用项目根目录的 `docker-compose.yml`，MySQL 容器会自动初始化：

```bash
docker-compose up -d mysql
```

### 数据库结构

```
power_plant_demo/
├── 组织架构
│   ├── departments (部门表)
│   └── employees (员工表)
├── 机组发电量
│   ├── units (机组表)
│   ├── power_daily (日发电量表)
│   ├── power_plan (发电计划表)
│   └── unit_status_log (状态变更日志)
├── 市场营销
│   ├── customers (客户表)
│   ├── contracts (合同表)
│   ├── electricity_prices (电价表)
│   └── sales_records (销售记录表)
├── 设备运维
│   ├── equipment (设备表)
│   ├── maintenance_plan (检修计划表)
│   ├── maintenance_log (检修记录表)
│   ├── fault_log (故障记录表)
│   ├── spare_parts (备件表)
│   └── spare_usage (备件使用记录)
└── 通知公告
    └── announcements (公告表)
```

### 示例查询 SQL

```sql
-- 1. 查询各机组基本信息
SELECT unit_code, unit_name, unit_type, capacity, status FROM units;

-- 2. 最近7天各机组发电量
SELECT u.unit_name, SUM(p.power_generation) AS total_power
FROM units u
JOIN power_daily p ON u.id = p.unit_id
WHERE p.stat_date >= DATE_SUB(CURRENT_DATE, INTERVAL 7 DAY)
GROUP BY u.unit_name
ORDER BY total_power DESC;

-- 3. 发电量最高的机组 TOP5
SELECT u.unit_name, SUM(p.power_generation) AS total_power
FROM units u
JOIN power_daily p ON u.id = p.unit_id
GROUP BY u.unit_name
ORDER BY total_power DESC
LIMIT 5;

-- 4. 客户合同信息
SELECT c.customer_name, ct.contract_no, ct.contract_power, ct.unit_price
FROM customers c
JOIN contracts ct ON c.id = ct.customer_id;

-- 5. 设备状态统计
SELECT status, COUNT(*) AS count FROM equipment GROUP BY status;

-- 6. 各部门员工数量
SELECT d.dept_name, COUNT(e.id) AS emp_count
FROM departments d
LEFT JOIN employees e ON d.id = e.dept_id
GROUP BY d.dept_name;
```

### 切换数据库类型

修改项目根目录 `.env` 文件的 `DB_TYPE` 参数：

```ini
# MySQL（默认）
DB_TYPE=mysql

# 达梦数据库
DB_TYPE=dameng

# SQLite（最轻量）
DB_TYPE=sqlite
DB_PATH=./database/power_plant_demo.db
```

SQL 方言差异会由系统自动适配，无需修改代码。

---

## English

### Overview

This project includes a complete power plant business demo database covering five modules: Organization, Power Generation, Marketing, Equipment Maintenance, and Announcements.

### Supported Databases

| Database | Status | Description |
|---|---|---|
| **MySQL** | ✅ Recommended | For local demo, easy setup |
| **Dameng (达梦)** | ✅ Supported | Enterprise production |
| **SQLite** | ✅ Supported | Lightweight, no extra service |

### Quick Start (MySQL)

#### Option 1: Command Line (Recommended)

```bash
# Login to MySQL
mysql -u root -p

# Run schema script
source /path/to/power-ai-assistant/database/mysql_schema.sql

# Run sample data script (English version)
source /path/to/power-ai-assistant/database/mysql_data_simple.sql

# Verify
USE power_plant_demo;
SHOW TABLES;
SELECT COUNT(*) FROM units;       -- Should return 10
SELECT COUNT(*) FROM power_daily; -- Should return 240
```

#### Option 2: Docker

Use `docker-compose.yml` in the project root. The MySQL container auto-initializes:

```bash
docker-compose up -d mysql
```

### Database Structure

```
power_plant_demo/
├── Organization
│   ├── departments
│   └── employees
├── Power Generation
│   ├── units
│   ├── power_daily
│   ├── power_plan
│   └── unit_status_log
├── Marketing
│   ├── customers
│   ├── contracts
│   ├── electricity_prices
│   └── sales_records
├── Equipment Maintenance
│   ├── equipment
│   ├── maintenance_plan
│   ├── maintenance_log
│   ├── fault_log
│   ├── spare_parts
│   └── spare_usage
└── Announcements
    └── announcements
```

### Example Queries

```sql
-- 1. Basic unit info
SELECT unit_code, unit_name, unit_type, capacity, status FROM units;

-- 2. Last 7 days generation by unit
SELECT u.unit_name, SUM(p.power_generation) AS total_power
FROM units u
JOIN power_daily p ON u.id = p.unit_id
WHERE p.stat_date >= DATE_SUB(CURRENT_DATE, INTERVAL 7 DAY)
GROUP BY u.unit_name
ORDER BY total_power DESC;

-- 3. Top 5 units by total generation
SELECT u.unit_name, SUM(p.power_generation) AS total_power
FROM units u
JOIN power_daily p ON u.id = p.unit_id
GROUP BY u.unit_name
ORDER BY total_power DESC
LIMIT 5;

-- 4. Customer contracts
SELECT c.customer_name, ct.contract_no, ct.contract_power, ct.unit_price
FROM customers c
JOIN contracts ct ON c.id = ct.customer_id;

-- 5. Equipment status distribution
SELECT status, COUNT(*) AS count FROM equipment GROUP BY status;

-- 6. Employee count by department
SELECT d.dept_name, COUNT(e.id) AS emp_count
FROM departments d
LEFT JOIN employees e ON d.id = e.dept_id
GROUP BY d.dept_name;
```

### Switch Database Type

Modify `DB_TYPE` in the `.env` file at project root:

```ini
# MySQL (default)
DB_TYPE=mysql

# Dameng Database
DB_TYPE=dameng

# SQLite (lightest)
DB_TYPE=sqlite
DB_PATH=./database/power_plant_demo.db
```

SQL dialect differences are handled automatically by the system.
