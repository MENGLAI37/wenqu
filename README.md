# 问渠 / WenQu

> 问渠那得清如许，为有源头活水来 — 向数据之源提问，获取清澈洞察

[English](#english) | [中文](#中文)

---

## 中文

### ✨ 项目简介

**问渠**是一个企业级 AI 数据智能查询平台，灵感源自朱熹《观书有感》："问渠那得清如许，为有源头活水来"。用户向数据之渠发问，AI 如清泉涌出，返回清澈洞察。

该项目解决了传统数据分析中"业务人员不会写 SQL、数据团队需求排队"的痛点，让业务人员能够自助获取数据洞察。

### 🏗️ 系统架构

```mermaid
graph TB
    User[用户<br/>向渠提问] -->|自然语言| Frontend[前端<br/>Vue 3 + ECharts]
    Frontend -->|HTTP| Backend[后端<br/>FastAPI]
    Backend -->|SQL生成| LLM[大模型<br/>DeepSeek]
    Backend -->|向量检索| VectorDB[向量库<br/>ChromaDB]
    Backend -->|SQL查询| Database[数据之源<br/>MySQL/Dameng]
    Backend -->|清澈洞察| Frontend
    LLM -->|RAG上下文| Backend
    VectorDB -->|表结构| Backend
    
    style User fill:#f9f,stroke:#333
    style Frontend fill:#9f9,stroke:#333
    style Backend fill:#99f,stroke:#333
    style LLM fill:#ff9,stroke:#333
    style VectorDB fill:#f99,stroke:#333
    style Database fill:#9ff,stroke:#333
```

[查看完整架构文档 →](docs/architecture.md)

### 🚀 核心功能

| 功能 | 说明 |
|---|---|
| **自然语言转 SQL** | RAG 增强的 NL2SQL，精准匹配业务表 |
| **智能图表推荐** | 自动识别数据类型，推荐折线/柱/饼图 |
| **多数据库适配** | MySQL / 达梦 / SQLite 一键切换 |
| **RAG 向量检索** | ChromaDB 存储表结构向量，提升 SQL 准确率 |
| **结果自然语言解释** | AI 自动总结数据洞察 |
| **RESTful API** | FastAPI 自动生成接口文档 |

### 🛠️ 技术栈

**前端**
- Vue 3 + Vite 5
- ECharts 5（数据可视化）
- Axios（HTTP 客户端）

**后端**
- FastAPI + Uvicorn（异步 API）
- Pydantic（数据校验）
- ChromaDB + sentence-transformers（RAG 向量检索）
- OpenAI SDK（LLM 调用）

**数据库**
- MySQL 8.0（演示数据库）
- 达梦数据库（企业生产适配）
- SQLite（轻量级选项）

**DevOps**
- Docker + Docker Compose
- Nginx（反向代理）

### 📦 快速开始

#### 方式一：Docker 一键启动（推荐）

```bash
# 1. 克隆项目
git clone https://github.com/你的用户名/wenqu.git
cd wenqu

# 2. 配置环境变量
cp .env.example .env
# 编辑 .env，填入 AI_API_KEY 等配置

# 3. 一键启动
docker-compose up -d

# 4. 访问
# 前端: http://localhost:8080
# 后端 API: http://localhost:8001
# API 文档: http://localhost:8001/docs
```

#### 方式二：本地开发

**前置要求**
- Python 3.11+
- Node.js 18+
- MySQL 8.0（或使用 SQLite）

```bash
# 1. 运行初始化脚本
./init.sh          # Linux/Mac
init.bat           # Windows

# 2. 配置环境变量
cp .env.example .env
# 编辑 .env，填入数据库密码和 AI API Key

# 3. 启动后端
cd backend
python main.py

# 4. 启动前端（新终端）
cd frontend
npm run dev

# 5. 访问
# 前端: http://localhost:5173
# 后端: http://localhost:8001
```

### 📁 项目结构

```
wenqu/
├── backend/              # 后端服务
│   ├── main.py           # FastAPI 入口
│   ├── db_manager.py     # 多数据库连接管理
│   ├── ai_service.py     # AI 服务（RAG + NL2SQL）
│   ├── requirements.txt  # Python 依赖
│   └── Dockerfile        # 后端 Dockerfile
├── frontend/             # 前端应用
│   ├── src/
│   │   ├── components/   # 组件
│   │   ├── utils/        # 工具函数
│   │   ├── App.vue       # 主组件
│   │   └── main.js       # 入口
│   ├── Dockerfile        # 前端 Dockerfile
│   └── nginx.conf        # Nginx 配置
├── database/             # 数据库脚本
│   ├── mysql_schema.sql  # 表结构
│   └── mysql_data_simple.sql  # 示例数据
├── docs/                 # 文档
│   ├── architecture.md   # 架构文档
│   ├── api.md            # API 文档
│   └── interview-faq.md  # 面试问答
├── docker-compose.yml    # 一键部署
├── .env.example          # 环境变量模板
├── .gitignore
└── README.md
```

### 💡 示例查询

试试这些问题：

- `"查询各机组的发电量统计"`
- `"最近7天的发电量趋势"`
- `"设备状态分布"`
- `"客户合同金额排名"`
- `"各部门员工数量"`

### 🎯 项目亮点

1. **RAG 增强 NL2SQL** — 向量检索精准匹配业务表，降低 token 成本，提升 SQL 准确率
2. **多数据库适配架构** — 抽象统一接口，支持 MySQL/达梦/SQLite，SQL 方言自动转换
3. **智能图表推荐算法** — 列名语义分析 + 样本值检测，自动过滤系统字段
4. **企业级鲁棒性** — 数据库连接容错、异常降级、Java 版本预检测（达梦适配）
5. **Docker 容器化部署** — 三容器架构（MySQL + 后端 + 前端），一键启动


### 📄 许可证

MIT License

---

## English

### ✨ Introduction

**WenQu** (问渠, "Ask the Canal") is an enterprise-level AI-powered data query platform. Inspired by Zhu Xi's poem: "问渠那得清如许，为有源头活水来" (How can the canal be so clear? Because fresh water flows from its source).

Users ask the data canal, and AI returns clear insights like spring water.

### 🏗️ Architecture

```mermaid
graph TB
    User[User<br/>Ask the Canal] -->|Natural Language| Frontend[Frontend<br/>Vue 3 + ECharts]
    Frontend -->|HTTP| Backend[Backend<br/>FastAPI]
    Backend -->|SQL Generation| LLM[LLM<br/>DeepSeek]
    Backend -->|Vector Search| VectorDB[Vector DB<br/>ChromaDB]
    Backend -->|SQL Query| Database[Data Source<br/>MySQL/Dameng]
    Backend -->|Clear Insights| Frontend
    LLM -->|RAG Context| Backend
    VectorDB -->|Schemas| Backend
```

[Full Architecture Docs →](docs/architecture.md)

### 🚀 Features

| Feature | Description |
|---|---|
| **NL2SQL** | RAG-enhanced natural language to SQL |
| **Smart Charts** | Auto-detect data types, recommend chart types |
| **Multi-DB** | MySQL / Dameng / SQLite with one switch |
| **RAG Retrieval** | ChromaDB vector search for table schemas |
| **AI Explanation** | Natural language summary of results |
| **RESTful API** | Auto-generated API docs with FastAPI |

### 📦 Quick Start

#### Option 1: Docker (Recommended)

```bash
git clone https://github.com/your-username/wenqu.git
cd wenqu
cp .env.example .env  # Configure your settings
docker-compose up -d
# Frontend: http://localhost:8080
# Backend:  http://localhost:8001
```

#### Option 2: Local Development

```bash
./init.sh          # Run initialization script
cp .env.example .env
cd backend && python main.py
cd frontend && npm run dev
```

### 🎯 Highlights

1. **RAG-enhanced NL2SQL** — Vector search precisely matches business tables
2. **Multi-database architecture** — Unified interface with automatic SQL dialect conversion
3. **Smart chart recommendation** — Column semantic analysis + sample value detection
4. **Enterprise robustness** — DB connection fault tolerance, Java version pre-check
5. **Docker containerized deployment** — 3-container architecture, one-click startup


### 📄 License

MIT License
