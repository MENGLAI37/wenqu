<template>
  <div class="chart-container">
    <div ref="chartRef" class="chart"></div>
    <div v-if="reasonText" class="chart-reason">{{ reasonText }}</div>
    <div class="chart-type-selector" v-if="chartTypesAvailable.length > 1">
      <span class="label">图表类型:</span>
      <button
        v-for="type in chartTypesAvailable"
        :key="type.value"
        :class="['chart-btn', { active: currentType === type.value }]"
        @click="changeChart(type.value)"
      >
        {{ type.label }}
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch, onUnmounted, computed } from 'vue';
import * as echarts from 'echarts';

const props = defineProps({
  data: { type: Object, required: true },
  recommendedType: { type: [Object, String], default: null }
});

const chartRef = ref(null);
let chartInstance = null;

const chartTypes = [
  { value: 'bar', label: '柱状图' },
  { value: 'line', label: '折线图' },
  { value: 'pie', label: '饼图' },
  { value: 'scatter', label: '散点图' }
];

const recommended = computed(() => {
  if (!props.recommendedType) return { type: 'table', x_column: null, y_columns: [], reason: '' };
  if (typeof props.recommendedType === 'string') {
    return { type: props.recommendedType, x_column: null, y_columns: [], reason: '' };
  }
  return {
    type: props.recommendedType.type || 'table',
    x_column: props.recommendedType.x_column || null,
    y_columns: Array.isArray(props.recommendedType.y_columns) ? props.recommendedType.y_columns : [],
    reason: props.recommendedType.reason || ''
  };
});

const currentType = ref('bar');
const reasonText = computed(() => recommended.value.reason || '');

const chartPlan = computed(() => {
  const columns = (props.data?.columns || []).map(c => String(c));
  const plan = recommended.value;

  let xCol = plan.x_column;
  let yCols = [...plan.y_columns];

  if (!xCol && columns.length > 0) {
    if (yCols.length > 0 && columns.includes(yCols[0])) {
      xCol = columns.find(c => !yCols.includes(c)) || columns[0];
    } else {
      xCol = columns[0];
    }
  }

  if (yCols.length === 0 && columns.length >= 2) {
    yCols = columns.filter(c => c !== xCol).slice(0, 5);
  }

  const xIdx = xCol ? columns.indexOf(xCol) : -1;
  const yIdxs = yCols.map(c => columns.indexOf(c)).filter(i => i >= 0);

  return { xCol, yCols, xIdx, yIdxs };
});

const getAvailableTypes = () => {
  const plan = chartPlan.value;
  const types = [];
  if (recommended.value.type === 'table') return [{ value: 'bar', label: '柱状图' }];

  if (plan.yIdxs.length >= 1) {
    types.push({ value: 'bar', label: '柱状图' });
    types.push({ value: 'line', label: '折线图' });
  }
  if (plan.yIdxs.length >= 2) {
    types.push({ value: 'scatter', label: '散点图' });
  }
  if (plan.yIdxs.length === 1 && (props.data?.rows?.length || 0) <= 20) {
    types.push({ value: 'pie', label: '饼图' });
  }
  return types.length > 0 ? types : [{ value: 'bar', label: '柱状图' }];
};

const chartTypesAvailable = computed(() => getAvailableTypes());

watch(recommended, (v) => {
  const avail = getAvailableTypes();
  const types = avail.map(t => t.value);
  if (v.type && types.includes(v.type)) {
    currentType.value = v.type;
  } else if (!types.includes(currentType.value)) {
    currentType.value = types[0] || 'bar';
  }
}, { immediate: true });

const initChart = () => {
  if (!chartRef.value) return;
  if (chartInstance) chartInstance.dispose();
  chartInstance = echarts.init(chartRef.value);
  updateChart();
};

const updateChart = () => {
  if (!chartInstance || !props.data) return;
  const columns = props.data.columns || [];
  const rows = props.data.rows || [];
  if (rows.length === 0) return;
  const plan = chartPlan.value;
  const option = generateChartOption(currentType.value, columns, rows, plan);
  if (option) {
    chartInstance.setOption(option, true);
  } else {
    chartInstance.clear();
  }
};

// Yuanli chart color palette
const chartColors = ['#387BFF', '#7CCD94', '#FF706D', '#F0A50F', '#86909C', '#A0C0FF', '#F5B433'];

const getColor = (index) => {
  return chartColors[index % chartColors.length];
};

const generateChartOption = (type, columns, rows, plan) => {
  const { xIdx, yIdxs, xCol, yCols } = plan;
  if (xIdx < 0 || yIdxs.length === 0) return null;

  const xData = rows.map(row => String(row[xIdx] ?? ''));

  const option = {
    backgroundColor: 'transparent',
    tooltip: {
      trigger: type === 'pie' ? 'item' : 'axis',
      backgroundColor: 'rgba(255, 255, 255, 0.98)',
      borderColor: '#E5E6EB',
      borderWidth: 1,
      padding: [12, 16],
      textStyle: {
        color: '#1D2129',
        fontSize: 12,
        fontFamily: 'Inter, PingFang SC, sans-serif'
      },
      extraCssText: 'border-radius: 8px; box-shadow: 0 8px 24px rgba(0,0,0,0.12);'
    },
    legend: {
      type: 'scroll',
      textStyle: {
        color: '#4E5969',
        fontSize: 12,
        fontFamily: 'Inter, PingFang SC, sans-serif'
      },
      itemWidth: 12,
      itemHeight: 8,
      itemGap: 16,
      icon: 'roundRect',
      pageTextStyle: { color: '#86909C' },
      pageIconColor: '#0055FF',
      pageIconInactiveColor: '#86909C'
    },
    grid: {
      left: 60,
      right: 30,
      top: 50,
      bottom: xData.length > 6 ? 80 : 50,
      containLabel: true
    },
    animationDuration: 600,
    animationEasing: 'cubicOut'
  };

  if (type === 'bar' || type === 'line') {
    const series = yIdxs.map((yi, idx) => {
      const data = rows.map(row => {
        const v = row[yi];
        return typeof v === 'number' ? v : parseFloat(v) || 0;
      });
      return {
        name: columns[yi],
        type,
        data,
        smooth: type === 'line',
        barMaxWidth: 40,
        itemStyle: {
          color: getColor(idx),
          borderRadius: type === 'bar' ? [4, 4, 0, 0] : 0
        },
        emphasis: {
          itemStyle: {
            shadowBlur: 10,
            shadowColor: getColor(idx) + '40'
          }
        },
        lineStyle: type === 'line' ? { width: 2.5 } : undefined,
        areaStyle: type === 'line' ? {
          color: {
            type: 'linear',
            x: 0, y: 0, x2: 0, y2: 1,
            colorStops: [
              { offset: 0, color: getColor(idx) + '30' },
              { offset: 1, color: getColor(idx) + '05' }
            ]
          }
        } : undefined
      };
    });
    option.xAxis = {
      type: 'category',
      data: xData,
      name: xCol || '',
      nameTextStyle: { color: '#86909C', fontSize: 11 },
      axisLabel: {
        color: '#86909C',
        fontSize: 11,
        rotate: xData.length > 6 ? 45 : 0,
        interval: xData.length > 30 ? Math.floor(xData.length / 30) : 0
      },
      axisLine: { lineStyle: { color: '#E5E6EB' } },
      axisTick: { show: false },
      splitLine: { show: false }
    };
    option.yAxis = {
      type: 'value',
      axisLabel: { color: '#86909C', fontSize: 11 },
      axisLine: { show: false },
      axisTick: { show: false },
      splitLine: {
        lineStyle: {
          color: '#F2F3F5',
          type: 'dashed'
        }
      }
    };
    option.series = series;
  } else if (type === 'pie') {
    const yi = yIdxs[0];
    const pieData = rows.map((row, index) => ({
      name: String(row[xIdx] ?? `项${index + 1}`),
      value: typeof row[yi] === 'number' ? row[yi] : parseFloat(row[yi]) || 0
    })).filter(d => d.value !== 0);
    option.series = [{
      name: columns[yi],
      type: 'pie',
      radius: ['42%', '72%'],
      center: ['50%', '50%'],
      avoidLabelOverlap: true,
      itemStyle: {
        borderRadius: 6,
        borderColor: '#FFFFFF',
        borderWidth: 3
      },
      label: {
        color: '#1D2129',
        fontSize: 12,
        fontFamily: 'Inter, PingFang SC, sans-serif',
        formatter: '{b}: {c} ({d}%)'
      },
      labelLine: {
        lineStyle: {
          color: '#C9CDD4',
          width: 1.5
        }
      },
      emphasis: {
        itemStyle: {
          shadowBlur: 20,
          shadowColor: 'rgba(0, 0, 0, 0.15)'
        }
      },
      data: pieData.map((item, index) => ({
        ...item,
        itemStyle: { color: getColor(index) }
      }))
    }];
  } else if (type === 'scatter') {
    const yi1 = yIdxs[0];
    const yi2 = yIdxs[1] ?? yIdxs[0];
    option.xAxis = {
      type: 'value',
      name: columns[yi1],
      nameTextStyle: { color: '#86909C', fontSize: 11 },
      axisLabel: { color: '#86909C', fontSize: 11 },
      axisLine: { lineStyle: { color: '#E5E6EB' } },
      axisTick: { show: false },
      splitLine: {
        lineStyle: {
          color: '#F2F3F5',
          type: 'dashed'
        }
      }
    };
    option.yAxis = {
      type: 'value',
      name: columns[yi2],
      nameTextStyle: { color: '#86909C', fontSize: 11 },
      axisLabel: { color: '#86909C', fontSize: 11 },
      axisLine: { show: false },
      axisTick: { show: false },
      splitLine: {
        lineStyle: {
          color: '#F2F3F5',
          type: 'dashed'
        }
      }
    };
    option.series = [{
      type: 'scatter',
      data: rows.map(row => [
        typeof row[yi1] === 'number' ? row[yi1] : parseFloat(row[yi1]) || 0,
        typeof row[yi2] === 'number' ? row[yi2] : parseFloat(row[yi2]) || 0
      ]),
      itemStyle: {
        color: '#387BFF',
        borderColor: 'rgba(56, 123, 255, 0.3)',
        borderWidth: 2
      },
      symbolSize: 10,
      emphasis: {
        itemStyle: {
          shadowBlur: 10,
          shadowColor: 'rgba(56, 123, 255, 0.4)',
          borderWidth: 3
        }
      }
    }];
  }
  return option;
};

const changeChart = (type) => {
  currentType.value = type;
  updateChart();
};

const handleResize = () => chartInstance?.resize();

watch(() => props.data, () => updateChart(), { deep: true });
watch(currentType, () => updateChart());
watch(chartPlan, () => updateChart());

onMounted(() => {
  initChart();
  window.addEventListener('resize', handleResize);
});

onUnmounted(() => {
  window.removeEventListener('resize', handleResize);
  chartInstance?.dispose();
});
</script>

<style scoped>
.chart-container {
  position: relative;
  width: 100%;
}

.chart {
  width: 100%;
  height: 400px;
}

.chart-reason {
  margin: 10px 0 4px;
  padding: 8px 14px;
  font-size: 12px;
  color: #4E5969;
  background: #F7F8FA;
  border-left: 3px solid #387BFF;
  border-radius: 4px;
  line-height: 1.6;
}

.chart-type-selector {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 12px;
  padding: 8px 12px;
  background: #F7F8FA;
  border-radius: 8px;
  border: 1px solid #E5E6EB;
}

.label {
  font-size: 12px;
  color: #4E5969;
  font-weight: 500;
}

.chart-btn {
  padding: 5px 14px;
  border-radius: 6px;
  border: 1px solid #E5E6EB;
  background: transparent;
  color: #4E5969;
  font-size: 12px;
  font-family: 'Inter', 'PingFang SC', sans-serif;
  font-weight: 500;
  cursor: pointer;
  transition: all 150ms cubic-bezier(0.4, 0, 0.2, 1);
}

.chart-btn:hover {
  border-color: rgba(56, 123, 255, 0.3);
  color: #0055FF;
  background: rgba(0, 85, 255, 0.05);
}

.chart-btn.active {
  background: #0055FF;
  border-color: #0055FF;
  color: white;
  box-shadow: 0 2px 6px rgba(0, 85, 255, 0.3);
}
</style>
