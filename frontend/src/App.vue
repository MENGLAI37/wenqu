<template>
  <div class="app">
    <div class="container">
      <!-- Header -->
      <header class="header">
        <div class="header-icon">
          <svg width="32" height="32" viewBox="0 0 32 32" fill="none">
            <rect width="32" height="32" rx="8" fill="#0055FF"/>
            <path d="M8 22L12 10L16 18L20 12L24 22" stroke="white" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
            <circle cx="12" cy="10" r="2" fill="white"/>
            <circle cx="20" cy="12" r="2" fill="white"/>
          </svg>
        </div>
        <h1>电厂数据智能查询助手</h1>
        <p class="header-sub">基于 RAG 增强的 NL2SQL 智能查询系统</p>
        <div class="version-tag">v2.0</div>
      </header>

      <!-- Status Bar -->
      <div class="status-bar">
        <div :class="['status-pill', dbStatusClass]">
          <span class="status-dot"></span>
          <span>{{ dbStatusText }}</span>
        </div>
        <div :class="['status-pill', aiStatusClass]">
          <span class="status-dot"></span>
          <span>{{ aiStatusText }}</span>
        </div>
        <div :class="['status-pill', vectorStatusClass]">
          <span class="status-dot"></span>
          <span>{{ vectorStatusText }}</span>
        </div>
      </div>

      <!-- Input Area -->
      <div class="input-area">
        <div class="input-row">
          <div class="input-wrapper">
            <svg class="input-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <circle cx="11" cy="11" r="8"/>
              <path d="m21 21-4.3-4.3"/>
            </svg>
            <input
              v-model="question"
              type="text"
              placeholder="输入你的问题，例如：查询1号机组上个月的发电量"
              @keyup.enter="submitQuestion"
            />
          </div>
          <button class="btn btn-primary" :disabled="isLoading || !question.trim()" @click="submitQuestion">
            <svg v-if="!isLoading" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
              <path d="M5 12h14"/>
              <path d="m12 5 7 7-7 7"/>
            </svg>
            <span class="btn-spinner" v-else></span>
            <span>{{ isLoading ? '查询中...' : '查询' }}</span>
          </button>
        </div>
        <div class="suggestions" v-if="suggestions.length">
          <div class="suggestions-label">试试这些：</div>
          <button
            v-for="(suggestion, index) in suggestions"
            :key="index"
            class="suggestion-chip"
            @click="selectSuggestion(suggestion)"
          >
            {{ suggestion }}
          </button>
        </div>
      </div>

      <!-- Loading -->
      <div v-if="isLoading" class="loading-area">
        <div class="loading-card">
          <div class="loading-animation">
            <div class="loading-ring"></div>
            <div class="loading-ring"></div>
            <div class="loading-ring"></div>
          </div>
          <p>AI 正在分析你的问题并生成查询语句</p>
          <span class="loading-hint">这可能需要几秒钟</span>
        </div>
      </div>

      <!-- Results -->
      <div v-if="showResult" class="result-area">
        <div v-if="error" class="result-card error-card">
          <div class="card-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <circle cx="12" cy="12" r="10"/>
              <path d="m15 9-6 6"/>
              <path d="m9 9 6 6"/>
            </svg>
            <span>错误</span>
          </div>
          <div class="error-msg">{{ error }}</div>
        </div>

        <template v-else>
          <!-- SQL Card -->
          <div class="result-card" v-if="result.sql">
            <div class="card-header">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <ellipse cx="12" cy="5" rx="9" ry="3"/>
                <path d="M3 5V19A9 3 0 0 0 21 19V5"/>
                <path d="M3 12A9 3 0 0 0 21 12"/>
              </svg>
              <span>生成的 SQL</span>
              <button class="copy-btn" @click="copyToClipboard(result.sql)" title="复制">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <rect width="14" height="14" x="8" y="8" rx="2" ry="2"/>
                  <path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>
                </svg>
              </button>
            </div>
            <div class="sql-block"><code>{{ result.sql }}</code></div>
          </div>

          <!-- AI Explanation Card -->
          <div class="result-card" v-if="result.explanation">
            <div class="card-header">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M12 8V4H8"/>
                <rect width="16" height="12" x="4" y="8" rx="2"/>
                <path d="M2 14h2"/>
                <path d="M20 14h2"/>
                <path d="M15 13v2"/>
                <path d="M9 13v2"/>
              </svg>
              <span>AI 分析</span>
            </div>
            <div class="explanation">{{ result.explanation }}</div>
          </div>

          <!-- Chart Card -->
          <div class="result-card" v-if="hasChartData">
            <div class="card-header">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M3 3v18h18"/>
                <path d="m19 9-5 5-4-4-3 3"/>
              </svg>
              <span>数据可视化</span>
            </div>
            <ChartRenderer :data="result.data" :recommended-type="result.chart_type" />
          </div>

          <!-- Data Table Card -->
          <div class="result-card" v-if="hasTableData">
            <div class="card-header">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M12 3v18"/>
                <rect width="18" height="18" x="3" y="3" rx="2"/>
                <path d="M3 9h18"/>
                <path d="M3 15h18"/>
              </svg>
              <span>查询结果</span>
            </div>
            <div class="data-table-wrapper">
              <table class="data-table">
                <thead>
                  <tr>
                    <th v-for="(col, index) in result.data.columns" :key="index">{{ col }}</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="(row, rowIndex) in displayRows" :key="rowIndex">
                    <td v-for="(cell, cellIndex) in row" :key="cellIndex" :class="{ 'null-val': cell === null || cell === undefined }">
                      {{ cell === null || cell === undefined ? 'NULL' : cell }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
            <div class="row-count">
              {{ result.data.row_count > 100 ? `显示前100行，共 ${result.data.row_count} 行` : `共 ${result.data.row_count} 行` }}
            </div>
          </div>
        </template>
      </div>

      <!-- History -->
      <div v-if="history.length > 0" class="history-area">
        <div class="section-header">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M12 12v6"/>
            <path d="M12 2a10 10 0 1 0 10 10"/>
          </svg>
          <h3>查询历史</h3>
        </div>
        <div class="history-list">
          <div
            v-for="(item, index) in history"
            :key="index"
            class="history-item"
            @click="selectHistory(item.question)"
          >
            <div class="history-content">
              <span class="history-q">{{ item.question }}</span>
              <span class="history-time">{{ item.time }}</span>
            </div>
            <svg class="history-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <path d="m9 18 6-6-6-6"/>
            </svg>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue';
import { askQuestion, getSuggestions, getHealth } from './utils/api';
import ChartRenderer from './components/ChartRenderer.vue';

const question = ref('');
const isLoading = ref(false);
const showResult = ref(false);
const result = ref({});
const error = ref('');
const suggestions = ref([]);
const history = ref([]);
const dbStatus = ref('checking');
const aiStatus = ref('ready');
const vectorStatus = ref('checking');

const dbStatusClass = computed(() => ({
  ok: dbStatus.value === 'connected',
  err: dbStatus.value === 'disconnected',
  checking: dbStatus.value === 'checking'
}));

const dbStatusText = computed(() => {
  const texts = {
    checking: '数据库: 检测中...',
    connected: '数据库: 已连接',
    disconnected: '数据库: 未连接'
  };
  return texts[dbStatus.value] || texts.checking;
});

const aiStatusClass = computed(() => ({
  ok: aiStatus.value === 'ready',
  err: aiStatus.value === 'error',
  checking: aiStatus.value === 'checking'
}));

const aiStatusText = computed(() => {
  const texts = {
    checking: 'AI服务: 检测中...',
    ready: 'AI服务: 就绪',
    error: 'AI服务: 未就绪'
  };
  return texts[aiStatus.value] || texts.checking;
});

const vectorStatusClass = computed(() => ({
  ok: vectorStatus.value === 'ready',
  err: vectorStatus.value === 'error',
  checking: vectorStatus.value === 'checking'
}));

const vectorStatusText = computed(() => {
  const texts = {
    checking: 'RAG: 初始化中...',
    ready: 'RAG: 就绪',
    error: 'RAG: 未就绪'
  };
  return texts[vectorStatus.value] || texts.checking;
});

const hasChartData = computed(() => {
  return result.value.data &&
    result.value.data.columns &&
    result.value.data.columns.length >= 1 &&
    result.value.data.rows &&
    result.value.data.rows.length > 0;
});

const hasTableData = computed(() => {
  return result.value.data &&
    result.value.data.columns &&
    result.value.data.columns.length > 0 &&
    result.value.data.rows &&
    result.value.data.rows.length > 0;
});

const displayRows = computed(() => {
  if (!result.value.data || !result.value.data.rows) return [];
  return result.value.data.rows.slice(0, 100);
});

const init = async () => {
  await checkHealth();
  await loadSuggestions();
};

const checkHealth = async () => {
  try {
    const health = await getHealth();
    dbStatus.value = health.database === 'connected' ? 'connected' : 'disconnected';
    aiStatus.value = health.status === 'ok' ? 'ready' : 'error';
    vectorStatus.value = 'ready';
  } catch {
    dbStatus.value = 'disconnected';
    aiStatus.value = 'error';
    vectorStatus.value = 'error';
  }
};

const loadSuggestions = async () => {
  try {
    suggestions.value = await getSuggestions();
  } catch {
    suggestions.value = ['查询所有表的数据量', '最近7天的数据统计', '查找异常数据'];
  }
};

const submitQuestion = async () => {
  if (!question.value.trim() || isLoading.value) return;
  isLoading.value = true;
  showResult.value = false;
  error.value = '';
  try {
    const response = await askQuestion(question.value.trim());
    result.value = response;
    if (response.error) {
      error.value = response.error;
    }
    addHistory(question.value.trim());
  } catch (e) {
    error.value = e.response?.data?.detail || '请求失败: ' + e.message;
  } finally {
    isLoading.value = false;
    showResult.value = true;
  }
};

const selectSuggestion = (text) => {
  question.value = text;
  submitQuestion();
};

const selectHistory = (text) => {
  question.value = text;
  submitQuestion();
};

const addHistory = (q) => {
  history.value.unshift({
    question: q,
    time: new Date().toLocaleTimeString('zh-CN')
  });
  if (history.value.length > 10) {
    history.value.pop();
  }
};

const copyToClipboard = (text) => {
  navigator.clipboard?.writeText(text);
};

onMounted(() => {
  init();
});
</script>

<style>
/* ===========================
   Design Tokens - Yuanli System
   =========================== */
:root {
  /* Primary Blue */
  --primary-7: #0055FF;
  --primary-6: #1664FF;
  --primary-5: #387BFF;
  --primary-4: #CCDDFF;
  --primary-3: #A0C0FF;
  --primary-2: #EBF1FF;
  --primary-1: #F3F7FF;

  /* Status */
  --success-7: #189959;
  --success-5: #00A32A;
  --success-3: #2A814B;
  --success-bg: rgba(22, 153, 89, 0.08);
  --danger-7: #C43138;
  --danger-5: #D7312A;
  --danger-3: #A41B1B;
  --danger-bg: rgba(215, 49, 42, 0.06);
  --warning-7: #DE9400;
  --warning-5: #BD7E00;
  --warning-bg: rgba(189, 126, 0, 0.08);

  /* Text */
  --text-1: #0C0D0E;
  --text-2: #1D2129;
  --text-3: #4E5969;
  --text-4: #333333;
  --text-5: #86909C;
  --text-7: #86909C;
  --text-8: #4E5969;
  --text-9: #1D2129;
  --text-10: #0C0D0E;
  --text-11: #000B1A;

  /* Surfaces */
  --surface-dim: #F2F3F5;
  --surface-base: #FFFFFF;
  --surface-container: #FFFFFF;
  --surface-container-high: #F7F8FA;
  --surface-elevated: #FFFFFF;
  --surface-sidebar: #F2F3F5;

  /* Borders */
  --border-1: #EAEDF1;
  --border-2: #E5E6EB;
  --border-3: #D1D5DA;
  --border-subtle: rgba(0, 0, 0, 0.06);
  --border-default: rgba(0, 0, 0, 0.10);
  --border-strong: rgba(0, 0, 0, 0.16);

  /* Spacing */
  --space-1: 4px;
  --space-2: 8px;
  --space-3: 12px;
  --space-4: 16px;
  --space-5: 20px;
  --space-6: 24px;
  --space-8: 32px;
  --space-10: 40px;

  /* Radius */
  --radius-sm: 4px;
  --radius-md: 8px;
  --radius-lg: 12px;
  --radius-xl: 16px;
  --radius-full: 9999px;

  /* Shadows */
  --shadow-1: 0 1px 2px rgba(0, 0, 0, 0.04);
  --shadow-2: 0 2px 8px rgba(0, 0, 0, 0.06);
  --shadow-3: 0 4px 16px rgba(0, 0, 0, 0.08), 0 1px 3px rgba(0, 0, 0, 0.04);
  --shadow-glow: 0 0 0 3px rgba(22, 100, 255, 0.12);

  /* Transitions */
  --transition-fast: 150ms cubic-bezier(0.4, 0, 0.2, 1);
  --transition-normal: 250ms cubic-bezier(0.4, 0, 0.2, 1);
  --transition-slow: 350ms cubic-bezier(0.4, 0, 0.2, 1);
}

/* ===========================
   Global Reset & Base
   =========================== */
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: 'Inter', 'PingFang SC', 'Microsoft YaHei', 'Helvetica Neue', Arial, sans-serif;
  background: var(--surface-dim);
  color: var(--text-2);
  min-height: 100vh;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
  line-height: 1.6;
}

.app {
  min-height: 100vh;
  background:
    radial-gradient(ellipse 80% 50% at 50% 0%, rgba(0, 85, 255, 0.04) 0%, transparent 60%),
    radial-gradient(ellipse 50% 30% at 80% 100%, rgba(56, 123, 255, 0.03) 0%, transparent 50%),
    var(--surface-dim);
}

.container {
  max-width: 960px;
  margin: 0 auto;
  padding: var(--space-6) var(--space-6) var(--space-10);
}

/* ===========================
   Header
   =========================== */
.header {
  text-align: center;
  padding: var(--space-10) 0 var(--space-6);
  position: relative;
}

.header-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  margin-bottom: var(--space-4);
}

.header h1 {
  font-size: 28px;
  font-weight: 700;
  color: var(--text-1);
  letter-spacing: -0.02em;
  margin-bottom: var(--space-2);
}

.header-sub {
  color: var(--text-5);
  font-size: 14px;
  font-weight: 400;
}

.version-tag {
  display: inline-block;
  margin-top: var(--space-3);
  padding: 2px 10px;
  font-size: 11px;
  font-weight: 600;
  color: var(--primary-5);
  background: rgba(56, 123, 255, 0.12);
  border-radius: var(--radius-full);
  letter-spacing: 0.04em;
}

/* ===========================
   Status Bar
   =========================== */
.status-bar {
  display: flex;
  gap: var(--space-3);
  justify-content: center;
  flex-wrap: wrap;
  margin-bottom: var(--space-6);
}

.status-pill {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 5px 14px;
  border-radius: var(--radius-full);
  font-size: 12px;
  font-weight: 500;
  background: var(--surface-container);
  border: 1px solid var(--border-subtle);
  color: var(--text-5);
  transition: all var(--transition-fast);
}

.status-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--text-5);
  transition: background var(--transition-fast);
}

.status-pill.ok {
  color: var(--success-5);
  border-color: rgba(30, 191, 111, 0.2);
  background: var(--success-bg);
}

.status-pill.ok .status-dot {
  background: var(--success-5);
  box-shadow: 0 0 6px rgba(30, 191, 111, 0.5);
}

.status-pill.err {
  color: var(--danger-5);
  border-color: rgba(246, 81, 89, 0.2);
  background: var(--danger-bg);
}

.status-pill.err .status-dot {
  background: var(--danger-5);
  box-shadow: 0 0 6px rgba(246, 81, 89, 0.5);
}

.status-pill.checking .status-dot {
  animation: pulse-dot 1.5s ease-in-out infinite;
}

@keyframes pulse-dot {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.3; }
}

/* ===========================
   Input Area
   =========================== */
.input-area {
  background: var(--surface-container);
  border-radius: var(--radius-xl);
  padding: var(--space-5);
  margin-bottom: var(--space-5);
  border: 1px solid var(--border-default);
  box-shadow: var(--shadow-3);
  transition: border-color var(--transition-normal), box-shadow var(--transition-normal);
}

.input-area:focus-within {
  border-color: rgba(56, 123, 255, 0.3);
  box-shadow: var(--shadow-3), var(--shadow-glow);
}

.input-row {
  display: flex;
  gap: var(--space-3);
}

.input-wrapper {
  flex: 1;
  position: relative;
  display: flex;
  align-items: center;
}

.input-icon {
  position: absolute;
  left: 14px;
  color: var(--text-5);
  pointer-events: none;
  opacity: 0.6;
  transition: opacity var(--transition-fast);
}

.input-wrapper:focus-within .input-icon {
  opacity: 1;
  color: var(--primary-5);
}

.input-row input {
  width: 100%;
  padding: 13px 16px 13px 42px;
  border-radius: var(--radius-md);
  border: 1px solid var(--border-default);
  background: var(--surface-base);
  color: var(--text-2);
  font-size: 14px;
  font-family: inherit;
  outline: none;
  transition: all var(--transition-fast);
}

.input-row input:focus {
  border-color: var(--primary-6);
  box-shadow: 0 0 0 3px rgba(22, 100, 255, 0.15);
}

.input-row input::placeholder {
  color: var(--text-7);
  font-weight: 400;
}

/* Button */
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 13px 24px;
  border-radius: var(--radius-md);
  border: none;
  font-size: 14px;
  font-weight: 600;
  font-family: inherit;
  cursor: pointer;
  transition: all var(--transition-fast);
  white-space: nowrap;
}

.btn-primary {
  background: var(--primary-7);
  color: white;
  box-shadow: 0 2px 8px rgba(0, 85, 255, 0.3);
}

.btn-primary:hover:not(:disabled) {
  background: var(--primary-6);
  box-shadow: 0 4px 12px rgba(0, 85, 255, 0.4);
  transform: translateY(-1px);
}

.btn-primary:active:not(:disabled) {
  transform: translateY(0);
  box-shadow: 0 1px 4px rgba(0, 85, 255, 0.3);
}

.btn-primary:disabled {
  opacity: 0.45;
  cursor: not-allowed;
  transform: none;
  box-shadow: none;
}

.btn-spinner {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255, 255, 255, 0.3);
  border-top-color: white;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

/* Suggestions */
.suggestions {
  display: flex;
  flex-wrap: wrap;
  gap: var(--space-2);
  margin-top: var(--space-4);
  align-items: center;
}

.suggestions-label {
  font-size: 12px;
  color: var(--text-7);
  margin-right: var(--space-1);
}

.suggestion-chip {
  padding: 6px 14px;
  border-radius: var(--radius-full);
  font-size: 12px;
  font-weight: 500;
  font-family: inherit;
  background: var(--surface-base);
  color: var(--text-3);
  cursor: pointer;
  border: 1px solid var(--border-default);
  transition: all var(--transition-fast);
}

.suggestion-chip:hover {
  background: var(--primary-7);
  color: white;
  border-color: var(--primary-7);
  box-shadow: 0 2px 8px rgba(0, 85, 255, 0.25);
  transform: translateY(-1px);
}

/* ===========================
   Loading
   =========================== */
.loading-area {
  display: flex;
  justify-content: center;
  padding: var(--space-10) 0;
}

.loading-card {
  text-align: center;
  padding: var(--space-8);
}

.loading-animation {
  display: flex;
  justify-content: center;
  gap: var(--space-2);
  margin-bottom: var(--space-5);
}

.loading-ring {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  background: var(--primary-5);
  animation: loading-bounce 1.4s ease-in-out infinite;
}

.loading-ring:nth-child(1) { animation-delay: -0.32s; }
.loading-ring:nth-child(2) { animation-delay: -0.16s; }
.loading-ring:nth-child(3) { animation-delay: 0s; }

@keyframes loading-bounce {
  0%, 80%, 100% {
    transform: scale(0.6);
    opacity: 0.3;
  }
  40% {
    transform: scale(1);
    opacity: 1;
  }
}

.loading-card p {
  color: var(--text-3);
  font-size: 14px;
  font-weight: 500;
}

.loading-hint {
  display: block;
  margin-top: var(--space-1);
  font-size: 12px;
  color: var(--text-7);
}

/* ===========================
   Result Area
   =========================== */
.result-area {
  margin-top: var(--space-5);
  animation: fadeInUp 0.4s ease-out;
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(12px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.result-card {
  background: var(--surface-container);
  border-radius: var(--radius-lg);
  padding: var(--space-5);
  margin-bottom: var(--space-4);
  border: 1px solid var(--border-subtle);
  box-shadow: var(--shadow-2);
  transition: border-color var(--transition-fast);
}

.result-card:hover {
  border-color: var(--border-default);
}

.card-header {
  display: flex;
  align-items: center;
  gap: var(--space-2);
  margin-bottom: var(--space-4);
  font-size: 13px;
  font-weight: 600;
  color: var(--text-3);
}

.card-header svg {
  opacity: 0.6;
}

.copy-btn {
  margin-left: auto;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 4px;
  border-radius: var(--radius-sm);
  border: none;
  background: transparent;
  color: var(--text-5);
  cursor: pointer;
  transition: all var(--transition-fast);
}

.copy-btn:hover {
  background: rgba(0, 0, 0, 0.05);
  color: var(--text-1);
}

/* SQL Block */
.sql-block {
  background: var(--surface-base);
  border-radius: var(--radius-md);
  padding: var(--space-4);
  font-family: 'JetBrains Mono', 'SF Mono', 'Consolas', monospace;
  font-size: 13px;
  color: var(--primary-3);
  overflow-x: auto;
  white-space: pre-wrap;
  word-break: break-all;
  line-height: 1.7;
  border: 1px solid var(--border-subtle);
}

.sql-block code {
  font-family: inherit;
}

/* Explanation */
.explanation {
  background: var(--surface-base);
  border-radius: var(--radius-md);
  padding: var(--space-4);
  font-size: 14px;
  line-height: 1.8;
  color: var(--text-4);
  border-left: 3px solid var(--primary-6);
}

/* Error */
.error-card {
  background: rgba(246, 81, 89, 0.06);
  border-color: rgba(246, 81, 89, 0.15);
}

.error-card .card-header {
  color: var(--danger-5);
}

.error-card .card-header svg {
  opacity: 1;
}

.error-msg {
  color: var(--danger-3);
  font-size: 14px;
  line-height: 1.6;
}

/* Data Table */
.data-table-wrapper {
  overflow-x: auto;
  border-radius: var(--radius-md);
  border: 1px solid var(--border-subtle);
}

.data-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 13px;
}

.data-table th {
  background: var(--surface-container-high);
  padding: 11px var(--space-4);
  text-align: left;
  font-weight: 600;
  font-size: 12px;
  color: var(--text-3);
  white-space: nowrap;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  border-bottom: 1px solid var(--border-default);
}

.data-table td {
  padding: 10px var(--space-4);
  border-bottom: 1px solid var(--border-subtle);
  color: var(--text-2);
  white-space: nowrap;
  font-variant-numeric: tabular-nums;
}

.data-table tbody tr {
  transition: background var(--transition-fast);
}

.data-table tbody tr:hover td {
  background: rgba(0, 85, 255, 0.03);
}

.data-table tbody tr:last-child td {
  border-bottom: none;
}

.data-table .null-val {
  color: var(--text-7);
  font-style: italic;
  opacity: 0.6;
}

.row-count {
  font-size: 12px;
  color: var(--text-7);
  margin-top: var(--space-2);
}

/* ===========================
   History
   =========================== */
.history-area {
  margin-top: var(--space-8);
}

.section-header {
  display: flex;
  align-items: center;
  gap: var(--space-2);
  margin-bottom: var(--space-4);
}

.section-header svg {
  color: var(--text-7);
  opacity: 0.6;
}

.section-header h3 {
  font-size: 14px;
  font-weight: 600;
  color: var(--text-3);
}

.history-list {
  display: flex;
  flex-direction: column;
  gap: var(--space-2);
}

.history-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: var(--space-3) var(--space-4);
  cursor: pointer;
  border-radius: var(--radius-md);
  background: var(--surface-container);
  border: 1px solid var(--border-subtle);
  transition: all var(--transition-fast);
}

.history-item:hover {
  border-color: rgba(56, 123, 255, 0.25);
  background: var(--surface-elevated);
}

.history-content {
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}

.history-q {
  font-size: 14px;
  color: var(--text-4);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.history-time {
  font-size: 11px;
  color: var(--text-7);
  font-variant-numeric: tabular-nums;
}

.history-arrow {
  color: var(--text-7);
  opacity: 0;
  transform: translateX(-4px);
  transition: all var(--transition-fast);
  flex-shrink: 0;
  margin-left: var(--space-3);
}

.history-item:hover .history-arrow {
  opacity: 1;
  transform: translateX(0);
}

/* ===========================
   Scrollbar
   =========================== */
::-webkit-scrollbar {
  width: 6px;
  height: 6px;
}

::-webkit-scrollbar-track {
  background: transparent;
}

::-webkit-scrollbar-thumb {
  background: rgba(0, 0, 0, 0.12);
  border-radius: 3px;
}

::-webkit-scrollbar-thumb:hover {
  background: rgba(0, 0, 0, 0.2);
}

/* ===========================
   Selection
   =========================== */
::selection {
  background: rgba(22, 100, 255, 0.2);
  color: #0C0D0E;
}
</style>
