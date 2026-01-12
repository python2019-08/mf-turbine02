<template>
  <LayoutPanel>
    <div class="container">

      <div class="input-row">
        <input type="file" accept=".csv" @change="onFileChange" />
        <button @click="onReadData">读取数据</button>
      </div>


      <span class="unit">风电机组调节能力评估结果 </span>
      <div class="grid-container"> 
        <div
          class="item"
          v-for="(item, index) in turbineRegulationCapacity_evalResults"
          :key="index"
          :class="{ error: item.status }"
        >
          <div class="label">{{ item.label }}</div>
          <div class="key">
            <input class="value" v-model="item.value" v-on:change="onItemValueChanged()"/>
            <!-- <span class="unit">{{ item.unit }}</span> -->
          </div>
          <i class="alert fa-solid fa-triangle-exclamation"></i>
        </div>
      </div>
  
      <div class="separator"></div>
      <div class="grid-container">
        <div
          class="item"
          v-for="(item, index) in turbineRegulationCapacity_finalEvalResult"
          :key="index"
          >
          <div class="label">{{ item.label }}</div>
          <div class="key">
            <!-- <input class="value01" v-model="item.value"  />  -->
             <span class="value01">{{ item.value }}</span>
          </div>
          <!-- <i class="alert fa-solid fa-triangle-exclamation"></i> -->
        </div>
      </div>
      
      <!-- wind_turbine_comprehensive_evaluation -->
      <button class="eval-button" @click="onEvalButtonClicked">开始调节能力评估</button>
      
    </div>
  </LayoutPanel>
</template>
<script setup lang="ts">
import { LayoutPanel } from '@/layout'
import { Random } from 'mockjs'
import { ref } from 'vue'
import { wind_turbine_comprehensive_evaluation } from '@/untils/turbine_regulating_capacity_eval'

// ------------------------

const selectedFile = ref<File | null>(null)
const fileContent = ref<string | null>(null)

function onFileChange(event: Event) 
{
  const target = event.target as HTMLInputElement
  if (target.files && target.files.length > 0) 
  {
    selectedFile.value = target.files[0]
    fileContent.value = null
  } else {
    selectedFile.value = null
    fileContent.value = null
  }
}

function onReadData() 
{
  if (selectedFile.value) 
  {
    const reader = new FileReader()

    reader.onload = (e) => {
      fileContent.value = e.target?.result as string
      alert('文件读取成功！'+fileContent.value)
    }
    
    reader.onerror = () => {
      alert('文件读取失败！')
    }
    
    reader.readAsText(selectedFile.value)
  } else {
    alert('请先选择一个文件')
  }
}

function onEvalButtonClicked() 
{
  if (fileContent.value) 
  {
    const result = wind_turbine_comprehensive_evaluation(fileContent.value)
    
    const indicators = result.nine_indicators
    turbineRegulationCapacity_evalResults.value[0].value = indicators.up_capacity.toFixed(3)
    turbineRegulationCapacity_evalResults.value[1].value = indicators.down_capacity.toFixed(3)
    turbineRegulationCapacity_evalResults.value[2].value = indicators.up_rate.toFixed(3)
    turbineRegulationCapacity_evalResults.value[3].value = indicators.down_rate.toFixed(3)
    turbineRegulationCapacity_evalResults.value[4].value = indicators.accuracy.toFixed(3)
    turbineRegulationCapacity_evalResults.value[5].value = indicators.hysteresis_time.toFixed(1)
    turbineRegulationCapacity_evalResults.value[6].value = indicators.response_time.toFixed(1)
    turbineRegulationCapacity_evalResults.value[7].value = indicators.settling_time.toFixed(1)
    turbineRegulationCapacity_evalResults.value[8].value = indicators.oscillation_count.toString()

    turbineRegulationCapacity_finalEvalResult.value[0].value = result.combined_score.toFixed(2)
    turbineRegulationCapacity_finalEvalResult.value[1].value = result.performance_level
  } else {
    alert('请先读取数据文件')
  }
}

// ------------------------
const turbineRegulationCapacity_evalResults = ref([
  {
    label: '上调容量(MW)',
    value: '0.000', 
    status: Random.pick([true, false]),
  },
  {
    label: '下调容量(MW)',
    value: '0.000', 
    status: Random.pick([true, false]),
  },
  {
    label: '上调速率（MW/h）',
    value: '0.000', 
    status: Random.pick([true, false]),
  },
  {
    label: '下调速率 (MW/h)',
    value: '0.000', 
    status: Random.pick([true, false]),
  },
  {
    label: '调节精度 (%)',
    value: '0.000', 
    status: Random.pick([true, false]),
  },
  {
    label: '响应迟滞时间 (分钟)',
    value: '0.0', 
    status: Random.pick([true, false]),
  },
  {
    label: '响应时间 (分钟)',
    value: '0.0', 
    status: Random.pick([true, false]),
  },
  {
    label: '调节时间 (分钟)',
    value: '0.0', 
    status: Random.pick([true, false]),
  }, 
  {
    label: '震荡次数 (次) ',
    value: '0', 
    status: Random.pick([true, false]),
  },   
  
])

function onItemValueChanged() {
  console.log('Item value changed:', turbineRegulationCapacity_evalResults.value)
}
  

var turbineRegulationCapacity_finalEvalResult =ref([
  {
    label: '调节能力综合评分',
    value: '82.01', 
  },
  {
    label: '性能等级',
    value: '注意', 
  },     
])


</script>

<style lang="scss" scoped>
$emphasize-color: #74f7fd;
.container {
  box-sizing: border-box;
  display: grid;
  grid-template-rows: repeat(1, auto);
  grid-template-columns: repeat(1, 1fr);
  grid-gap: 10px;
  align-content: start;
  height: 100%;
  padding-top: 10px;
  .unit {
    color: #ba5c0a;
  }
  .input-row {
    display: flex;
    gap: 2px;
    align-items: center;
    padding: 5px 4px;
    margin-bottom: 2px;
    background-color: rgba(93, 101, 122, 20%);
    input[type='file'] {
      margin-right: 8px;
      font-size: 12px;
      color: #fff;
    }
    button {
      padding: 2px 8px;
      font-size: 13px;
      color: white;
      cursor: pointer;
      background-color: #4a90e2;
      border: none;
      border-radius: 3px;
    }
  }
  .separator {
    height: 1px;
    margin: 2px 0;
    background: linear-gradient(to right, transparent, rgba(93, 101, 122, 50%), transparent);
  }
  .grid-container {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    grid-gap: 1px;
  }
  .eval-button {
    grid-column: 1 / -1; /* 让按钮横跨所有列 */
    padding: 5px;
    margin-top: 10px;
    font-size: 16px;
    color: white;
    cursor: pointer;
    background-color: #4a90e2;
    border: none;
    border-radius: 5px;
  }
  .item {
    position: relative;
    box-sizing: border-box;
    display: flex;
    align-items: center;
    justify-content: center;
    width: 100%;
    padding: 3px 4px;
    overflow: hidden;
    background-color: rgba(93, 101, 122, 20%);
    &.error {
      .alert {
        // display: block;
        color: #74fab022;
      }
      .label,
      .key {
        color: $emphasize-color;
      }
    }
    .label {
      margin-right: 8px;
      font-size: 13px;
      color: #74f7fd;
    }
    .key {
      font-size: 14px;
      color: #fff;
      .value {
        width: 4em;
        margin-right: 6px;
        font-size: 18px;
        font-weight: bold;
        color: #fff;
        text-align: center;
        background: transparent;
        border: none;
        border-bottom: 1px solid #fff;
      }
      .value01 {
        width: 4em;
        margin-right: 6px;
        font-size: 18px;
        font-weight: bold;
        color: #f90404;
        text-align: center;
        background: transparent;
        border: none;
        border-bottom: 1px solid #fff;
      }
      .unit {
        font-size: 13px;
        color: #ba5c0a;
      }
    }
    .alert {
      position: absolute;
      top: 10px;
      right: 10px;
      font-size: 70px;
      color: #ffffff09;
    }
  }
}
</style>