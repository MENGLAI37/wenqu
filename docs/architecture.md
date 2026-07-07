# 问渠 (WenQu) - 系统架构

## 品牌寓意

**问渠那得清如许，为有源头活水来** — 朱熹《观书有感》

用户向数据之渠发问，AI 如清泉涌出，返回清澈洞察。

---

## 系统架构图

```mermaid
graph TB
    subgraph 用户层
        User[用户<br/>向渠提问]
    end
    
    subgraph 前端层
        FE[问渠前端<br/>Vue 3 + Vite + ECharts]
    end
    
    subgraph 后端层
        API[问渠后端<br/>FastAPI + Python]
        RAG[RAG引擎<br/>ChromaDB]
        NL2SQL[NL2SQL引擎<br/>DeepSeek LLM]
    end
    
    subgraph 数据层
        MySQL[MySQL<br/>演示数据库]
        Dameng[达梦数据库<br/>企业生产]
        SQLite[SQLite<br/>轻量方案]
    end
    
    User -->|自然语言提问| FE
    FE -->|POST /api/ask| API
    API -->|向量检索| RAG
    RAG -->|相关表结构| API
    API -->|Schema+Question| NL2SQL
    NL2SQL -->|SQL| API
    API -->|执行SQL| MySQL
    API -->|执行SQL| Dameng
    API -->|执行SQL| SQLite
    MySQL -->|查询结果| API
    Dameng -->|查询结果| API
    SQLite -->|查询结果| API
    API -->|图表推荐+解释| FE
    FE -->|清澈洞察| User
    
    style User fill:#f9f,stroke:#333,stroke-width:2px
    style FE fill:#9f9,stroke:#333,stroke-width:2px
    style API fill:#99f,stroke:#333,stroke-width:2px
    style RAG fill:#f99,stroke:#333,stroke-width:2px
    style NL2SQL fill:#ff9,stroke:#333,stroke-width:2px
    style MySQL fill:#9ff,stroke:#333,stroke-width:2px
    style Dameng fill:#9ff,stroke:#333,stroke-width:2px
    style SQLite fill:#9ff,stroke:#333,stroke-width:2px
```

---

## 数据流图

```mermaid
sequenceDiagram
    participant U as 用户
    participant F as 前端
    participant B as 后端
    participant R as ChromaDB
    participant L as LLM
    participant D as 数据库

    U->>F: 向渠提问
    F->>B: POST /api/ask
    
    B->>R: 检索相关表结构
    R-->>B: Top-K 表结构
    
    B->>L: Schema + Question → SQL
    L-->>B: SQL 语句
    
    B->>D: 执行 SQL
    D-->>B: 数据结果
    
    B->>B: 智能图表推荐
    B->>L: 生成自然语言解释
    L-->>B: 洞察总结
    
    B-->>F: 清澈洞察（数据+图表+解释）
    F-->>U: 可视化呈现
```

---

## 核心技术栈

| 层级 | 技术 | 用途 |
|---|---|---|
| **前端** | Vue 3 + Vite | UI 框架 |
| | ECharts 5 | 数据可视化 |
| | Axios | HTTP 客户端 |
| **后端** | FastAPI | 异步 API 框架 |
| | Pydantic | 数据校验 |
| | Uvicorn | ASGI 服务器 |
| **AI** | DeepSeek / OpenAI | LLM for NL2SQL |
| | ChromaDB | 向量数据库（RAG） |
| | Sentence-Transformers | 嵌入模型 |
| **数据库** | MySQL 8.0 | 演示数据库 |
| | 达梦（Dameng） | 企业生产数据库 |
| | SQLite | 轻量方案 |
| **部署** | Docker Compose | 容器化部署 |
| | Nginx | 反向代理 |

---

## 项目结构

```
wenqu/
├── backend/                    # 后端服务
│   ├── main.py                 # FastAPI 入口
│   ├── db_manager.py           # 多数据库连接
│   ├── ai_service.py           # AI 服务（RAG + NL2SQL）
│   ├── requirements.txt        # Python 依赖
│   └── Dockerfile              # 后端 Dockerfile
├── frontend/                   # 前端应用
│   ├── src/
│   │   ├── components/         # 组件
│   │   ├── utils/              # 工具函数
│   │   ├── App.vue             # 主组件
│   │   └── main.js             # 入口
│   ├── Dockerfile              # 前端 Dockerfile
│   └── nginx.conf              # Nginx 配置
├── database/                   # 数据库脚本
│   ├── mysql_schema.sql        # 表结构
│   └── mysql_data_simple.sql   # 示例数据
├── docs/                       # 文档
│   ├── architecture.md         # 本文档
│   ├── api.md                  # API 文档
│   └── interview-faq.md        # 面试问答
├── docker-compose.yml          # 一键部署
├── .env.example                # 环境变量模板
├── .gitignore
└── README.md                   # 项目 README
```

---

## 核心设计决策

### 1. 多数据库适配

问渠支持三种数据库类型，通过统一的 `db_manager` 模块：

- **MySQL**：本地演示和开发
- **达梦（Dameng）**：企业生产环境
- **SQLite**：超轻量方案

SQL 方言差异在 `ai_service.py` 中自动处理。

### 2. RAG 增强 NL2SQL

问渠使用 RAG（检索增强生成）来提升 SQL 生成准确率：

1. 将所有表结构嵌入 ChromaDB
2. 每次查询只检索最相关的表
3. 将相关 Schema + 问题发送给 LLM

优势：降低 token 成本，提升 SQL 准确率。

### 3. 智能图表推荐

后端分析查询结果，自动推荐图表类型：

- 日期 + 数值 → 折线图
- 分类 + 数值 → 柱图/饼图
- 多数值 → 对比图
- 兜底 → 表格

自动过滤系统字段（ID、时间戳、审计字段）。