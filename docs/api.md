# API Documentation

## Base URL

`http://localhost:8001`

## Endpoints

### 1. Health Check

**GET** `/api/health`

Check service status.

**Response:**
```json
{
  "status": "ok",
  "version": "2.0.0",
  "service": "power-ai-assistant",
  "database": "connected",
  "features": ["NL2SQL", "RAG", "Charts"]
}
```

---

### 2. Natural Language Query

**POST** `/api/ask`

Core endpoint: natural language → SQL → query → chart recommendation.

**Request:**
```json
{
  "question": "query daily power generation for each unit"
}
```

**Response:**
```json
{
  "question": "query daily power generation for each unit",
  "sql": "SELECT ...",
  "data": {
    "columns": ["unit_name", "stat_date", "power_generation"],
    "rows": [["Unit 1", "2026-07-01", 7200.00], ...],
    "row_count": 240
  },
  "explanation": "Natural language summary...",
  "chart_type": {
    "type": "line",
    "x_column": "stat_date",
    "y_columns": ["power_generation"],
    "reason": "Time series + numeric fields"
  },
  "error": null
}
```

---

### 3. Get Database Schema

**GET** `/api/schema`

Retrieve all table structures in the database.

**Response:**
```json
{
  "schema": "Database table structure...",
  "error": null
}
```

---

### 4. Suggest Example Questions

**GET** `/api/suggestions`

Get default example questions.

**Response:**
```json
{
  "suggestions": [
    "查询各机组的发电量统计",
    "最近7天的发电量趋势",
    "查找发电量最高的机组"
  ]
}
```

---

### 5. API Docs (Swagger UI)

**GET** `/docs`

Interactive API documentation powered by FastAPI's built-in Swagger UI.
