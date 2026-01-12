<template>
  <div class="modal-overlay" @click.self="close">
    <div class="modal-content">
      <div class="modal-header">
        <h3>AGC功率分配结果</h3>
        <button class="close-button" @click="close">&times;</button>
      </div>
      <div class="modal-body" v-if="result">
        <div class="summary">
          <p>{{ clusteringInfo }}</p>
          <p>{{ powerStats }}</p>
          <p>{{ allocationStats }}</p>
        </div>
        <div class="details-table">
          <h4>风电场AGC功率分配结果</h4>
          <table>
            <thead>
              <tr>
                <th>机组</th>
                <th>类别</th>
                <th>额定功率(kW)</th>
                <th>当前功率(kW)</th>
                <th>分配功率(kW)</th>
                <th>功率变化(kW)</th>
                <th>健康度(原始)</th>
                <th>健康度(归一化)</th>
                <th>调节效能(原始)</th>
                <th>调节效能(归一化)</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="(power, index) in result.p_allocated_optimized" :key="index">
                <td>机组{{ index + 1 }}</td>
                <td>{{ getCategory(index + 1) }}</td>
                <td>{{ result.p_rated[index].toFixed(2) }}</td>
                <td>{{ result.p_current[index].toFixed(2) }}</td>
                <td>{{ power.toFixed(4) }}</td>
                <td>{{ (power - result.p_current[index]).toFixed(4) }}</td>
                <td>{{ result.w_i_original[index].toFixed(4) }}</td>
                <td>{{ result.w_i_normalized[index].toFixed(4) }}</td>
                <td>{{ result.e_i_original[index].toFixed(4) }}</td>
                <td>{{ result.e_i_normalized[index].toFixed(4) }}</td>
              </tr>
            </tbody>
          </table>
        </div>
        <div class="warnings" v-if="warnings">
          <h4>警告</h4>
          <p>{{ warnings }}</p>
        </div>
      </div>
      <div v-else>
        <p>没有可显示的结果。</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { defineProps, defineEmits, computed } from 'vue';
import type { AllocationResult } from '@/untils/power_allocation';

const props = defineProps<{
  result: AllocationResult | null;
}>();

const emit = defineEmits(['close']);

const clusteringInfo = computed(() => {
  if (!props.result) return '';
  const { priority_indices, secondary_indices, restricted_indices } = props.result;
  return `聚类结果: 优先类${priority_indices.length}台 | 次级类${secondary_indices.length}台 | 限制类${restricted_indices.length}台`;
});

const powerStats = computed(() => {
  if (!props.result) return '';
  const { total_power, p_allocated_optimized, power_error } = props.result;
  const p_actual = p_allocated_optimized.reduce((a, b) => a + b, 0);
  return `指令功率: ${total_power.toFixed(2)} kW | 分配功率: ${p_actual.toFixed(2)} kW | 误差: ${power_error.toFixed(4)} kW`;
});

const allocationStats = computed(() => {
  if (!props.result) return '';
  const { p_allocated_optimized, priority_indices, secondary_indices, restricted_indices } = props.result;
  const priority_power = priority_indices.reduce((sum, i) => sum + p_allocated_optimized[i - 1], 0);
  const secondary_power = secondary_indices.reduce((sum, i) => sum + p_allocated_optimized[i - 1], 0);
  const restricted_power = restricted_indices.reduce((sum, i) => sum + p_allocated_optimized[i - 1], 0);
  return `优先类机组: ${priority_power.toFixed(2)} kW | 次级类机组: ${secondary_power.toFixed(2)} kW | 限制类机组: ${restricted_power.toFixed(2)} kW`;
});

const warnings = computed(() => {
  if (!props.result) return '';
  const { p_allocated_optimized, p_rated } = props.result;
  const over_rated = p_allocated_optimized
    .map((p, i) => ({ p, r: p_rated[i], i }))
    .filter(item => item.p > item.r);
  
  if (over_rated.length === 0) return '';

  let warning_text = '警告: 以下机组功率超过额定值: ';
  over_rated.forEach(item => {
    warning_text += `机组${item.i + 1}(${item.p.toFixed(2)} kW > ${item.r} kW) `;
  });
  return warning_text;
});


function getCategory(unitIndex: number): string {
  if (props.result?.priority_indices.includes(unitIndex)) {
    return '优先';
  }
  if (props.result?.secondary_indices.includes(unitIndex)) {
    return '次级';
  }
  if (props.result?.restricted_indices.includes(unitIndex)) {
    return '限制';
  }
  return '未知';
}

function close() {
  emit('close');
}
</script>

<style scoped>
.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  height: 100%;
  background-color: rgba(0, 0, 0, 70%);
}
.modal-content {
  width: 80%;
  max-width: 800px;
  max-height: 90vh;
  padding: 20px;
  overflow-y: auto;
  font-family: SarasaMonoSC;
  color: #fff;
  background-color: #0c1a3a;
  border: 1px solid #4a90e2;
  border-radius: 8px;
}
.modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-bottom: 10px;
  margin-bottom: 15px;
  border-bottom: 1px solid #4a90e2;
}
.modal-header h3 {
  margin: 0;
  font-family: DouyuFont;
  font-size: 20px;
}
.close-button {
  font-size: 24px;
  color: #fff;
  cursor: pointer;
  background: none;
  border: none;
}
.summary {
  padding: 10px;
  margin-bottom: 15px;
  background-color: rgba(93, 101, 122, 20%);
  border-radius: 4px;
}
.summary h4 {
    margin-top: 0;
    color: #74f7fd;
}
.warnings {
  padding: 10px;
  margin-top: 15px;
  color: #ffc107;
  background-color: rgba(255, 193, 7, 20%);
  border: 1px solid #ffc107;
  border-radius: 4px;
}
.details-table table {
  width: 100%;
  margin-top: 10px;
  border-collapse: collapse;
}
.details-table th, .details-table td {
  padding: 8px;
  text-align: center;
  border: 1px solid rgba(93, 101, 122, 50%);
}
.details-table th {
  color: #74f7fd;
  background-color: rgba(93, 101, 122, 30%);
}
.details-table h4 {
    color: #74f7fd;
}
</style>