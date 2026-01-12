<template>
  <LayoutPanel>
    <div class="container">

      <span class="unit">输入评估对象当前数据</span>
      <div
        class="item"
        v-for="(item, index) in healthStatus_Input"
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
      <div class="separator"></div>


      <span class="unit">风电机组健康状态评估结果（劣化度）</span>
      <div class="grid-container">
        <div
          class="item"
          v-for="(item, index) in healthStatus_evaluationResult"
          :key="index"
          >
          <div class="label">{{ item.label }}</div>
          <div class="key">
            <input class="value" v-model="item.value" v-on:change="onItemValueChanged()"/> 
          </div>
          <i class="alert fa-solid fa-triangle-exclamation"></i>
        </div>
      </div>


      <span class="unit">健康状态隶属度 </span>
      <div class="grid-container">
        <div
          class="item"
          v-for="(item, index) in healthStatus_membership"
          :key="index"
          >
          <div class="label">{{ item.label }}</div>
          <div class="key">
            <input class="value" v-model="item.value" v-on:change="onItemValueChanged()"/> 
          </div>
          <i class="alert fa-solid fa-triangle-exclamation"></i>
        </div>
      </div>
      
      <div class="separator"></div>
      <div class="grid-container">
        <div
          class="item"
          v-for="(item, index) in healthStatus_finalEvalResult"
          :key="index"
          >
          <div class="label">{{ item.label }}</div>
          <div class="key">
            <span class="value01">{{ item.value }}</span>
            <!-- <input class="value" v-model="item.value" />  -->
          </div>
          <i class="alert fa-solid fa-triangle-exclamation"></i>
        </div>
      </div>
      
      <button class="eval-button" @click="onEval">开始健康评估</button>
      
    </div>
  </LayoutPanel>
</template>
<!-- -----------------------script---------------------------------- -->
<script setup lang="ts">
import { LayoutPanel } from '@/layout'
import { Random } from 'mockjs'
import { ref } from 'vue'
import { performHealthAssessment, type HealthAssessmentInput } from '@/untils/health_assessment'

const healthStatus_Input = ref([
  {
    icon: 'fa-solid fa-temperature-three-quarters',
    label: '齿轮箱入口油温(正常:30.0-60.0℃)',
    value: '23',
    unit: '°C',
    status: Random.pick([true, false]),
  },
  {
    icon: 'fa-solid fa-umbrella',
    label: '齿轮箱输入轴轴温(正常：45.0-75.0°C)',
    value: '70',
    unit: '°C',
    status: Random.pick([true, false]),
  },
  {
    icon: 'fa-solid fa-fan',
    label: '齿轮箱输出轴轴温(正常：40.0-70.0°C)',
    value: '23',
    unit: '°C',
    status: Random.pick([true, false]),
  },
  {
    icon: 'fa-solid fa-wind',
    label: '发电机轴承A温度(正常：15.0-45.0°C)',
    value: '11',
    unit: '°C',
    status: Random.pick([true, false]),
  },
  {
    icon: 'fa-solid fa-temperature-arrow-up',
    label: '发电机轴承B温度(正常：25.0-55.0°C)',
    value: '15',
    unit: '度',
    status: Random.pick([true, false]),
  },
  {
    icon: 'fa-solid fa-weight-scale',
    label: '变频器IGBT温度(正常：10.0-50.0°C)',
    value: '23',
    unit: '°C',
    status: Random.pick([true, false]),
  },
  {
    icon: 'fa-solid fa-plug',
    label: '液压系统主油路压力(正常：150.0-160.0 bar)',
    value: '12',
    unit: 'bar',
    status: Random.pick([true, false]),
  },
  {
    icon: 'fa-solid fa-plug',
    label: '偏航刹车压力(正常：120.0-160.0 bar)',
    value: '12',
    unit: 'bar',
    status: Random.pick([true, false]),
  }, 
  
])

function onItemValueChanged() {
  console.log('Item value changed:', healthStatus_Input.value)
}

// ----------------------------------
var healthStatus_evaluationResult =ref([
  {
    label: '齿轮箱入口油温(°C)',
    value: '0.0000',  //'0.6667', 
  },
  {
    label: '齿轮箱输入轴轴温(°C)',
    value: '0.0000', //'0.8333', 
  },
  {
    label: '齿轮箱输出轴轴温（°C）',
    value: '0.0000', //'0.3333', 
  },
  {
    label: '发电机轴承A温度(°C)',
    value: '0.0000 ', //'0.5000 ', 
  },  {
    label: '发电机轴承B温度(°C)',
    value: '0.0000', //'0.7000', 
  },
  {
    label: '变频器IGBT温度(°C)',
    value: '0.0000', //'0.2500', 
  },
  {
    label: '液压系统主油路压力(bar)',
    value: '0.0000', //'1.0000',
  },  
  {
    label: '偏航刹车压力(bar)',
    value: '0.0000', //'1.0000',
  },    
]) 

const healthStatus_membership = ref([
  { label: '健康', value: '0.0000' },
  { label: '亚健康', value: '0.0076' },
  { label: '故障前期', value: '0.9357' },
  { label: '故障', value: '0.0567' },
])

var healthStatus_finalEvalResult =ref([
  {
    label: '最终健康状态',
    value: '故障前期', 
  },
  {
    label: '健康等级',
    value: '注意', 
  },  
  {
    label: '健康指数',
    value: '38.53', 
  },   
])

function onEval() {
  const input: HealthAssessmentInput = {
    gearboxOilTemp: parseFloat(healthStatus_Input.value[0].value),
    gearboxInputShaftTemp: parseFloat(healthStatus_Input.value[1].value),
    gearboxOutputShaftTemp: parseFloat(healthStatus_Input.value[2].value),
    generatorBearingATemp: parseFloat(healthStatus_Input.value[3].value),
    generatorBearingBTemp: parseFloat(healthStatus_Input.value[4].value),
    inverterIgbtTemp: parseFloat(healthStatus_Input.value[5].value),
    hydraulicPressure: parseFloat(healthStatus_Input.value[6].value),
    yawBrakePressure: parseFloat(healthStatus_Input.value[7].value),
  };

  const result = performHealthAssessment(input);

  healthStatus_evaluationResult.value.forEach((item, index) => {
    item.value = result.degradation_data[index].toFixed(4);
  });

  healthStatus_membership.value.forEach((item, index) => {
    item.value = result.membership_degrees[index].toFixed(4);
  });

  healthStatus_finalEvalResult.value[0].value = result.final_health_status;
  healthStatus_finalEvalResult.value[1].value = result.health_level;
  healthStatus_finalEvalResult.value[2].value = result.health_index.toFixed(2);
}
 
</script>
<!-- -----------------------style---------------------------------- -->
<style lang="scss" scoped>
$emphasize-color: #74f7fd;
.container {
  box-sizing: border-box;
  display: grid;
  grid-template-rows: repeat(9, auto);
  grid-template-columns: repeat(1, 1fr);
  grid-gap: 10px;
  align-content: start;
  height: 100%;
  padding-top: 10px;
  .unit {
    color: #ba5c0a;
  }  
  .separator {
    height: 1px;
    margin: 5px 0;
    background: linear-gradient(to right, transparent, rgba(93, 101, 122, 50%), transparent);
  }
  .grid-container {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    grid-gap: 10px;
  } 
  .eval-button {
    grid-column: 1 / -1; /* 让按钮横跨所有列 */
    padding: 10px;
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
    padding: 5px 12px;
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
        color: #d10404;
        text-align: center;
        background: transparent;
        border: none;
        border-bottom: 1px solid #fff;
      }      
      .unit {
        font-size: 13px;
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