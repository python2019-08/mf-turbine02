<template>
  <LayoutPanel>
    <div class="container">

      <div class="item">
        <div class="label">指令总功率(kW)</div>
        <div class="key">
          <input class="value" v-model="command_totalPower" v-on:change="onItemValueChanged()" />
        </div>
      </div>

      <span class="unit">风电机组调节能力评估结果 </span>
      <div class="grid-container">
        <div
          class="item"
          v-for="(item, index) in unitHealth"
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
  
      <span class="unit">调节效能指标 </span>
      <div class="grid-container">
        <div
          class="item"
          v-for="(item, index) in regulationEfficiencyIndex"
          :key="index"
          >
          <div class="label">{{ item.label }}</div>
          <div class="key">
            <input class="value" v-model="item.value" v-on:change="onItemValueChanged()"/> 
          </div>
          <!-- <i class="alert fa-solid fa-triangle-exclamation"></i> -->
        </div>
      </div>
      
      <button class="eval-button" @click="onAgcOptimizeButtonClicked">AGC优化分配</button>
      
    </div>

    <AllocationResultModal
      v-if="showResultModal"
      :result="allocationResult"
      @close="showResultModal = false"
    />

  </LayoutPanel>
</template>
<script setup lang="ts">
import { LayoutPanel } from '@/layout'
import { Random } from 'mockjs'
import { ref } from 'vue'
import { power_allocation, type AllocationResult  } from '@/untils/power_allocation'
import AllocationResultModal from './AllocationResultModal.vue';


const command_totalPower = ref('1000.0000')



const unitHealth = ref([
  {
    label: '机组1',
    value: '43.1800', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组2',
    value: '0.2039', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组3',
    value: '0.2057', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组4',
    value: '0.2285', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组5',
    value: '0.1991', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组6',
    value: '0.2047', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组7',
    value: '0.2091', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组8',
    value: '0.1798', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组9',
    value: '0.1751', 
    status: Random.pick([true, false]),
  },
  {
    label: '机组10',
    value: '0.2035', 
    status: Random.pick([true, false]),
  }, 
  
])


function onItemValueChanged() {
  console.log('unitHealth Item value changed:', unitHealth.value)
}
  

var regulationEfficiencyIndex =ref([
  {
    label: '机组1',
    value: '82.1786',
  },
  {
    label: '机组2',
    value: '0.1120',
  },
  {
    label: '机组3',
    value: '0.1060',
  },
  {
    label: '机组4',
    value: '0.1340',
  },
  {
    label: '机组5',
    value: '0.1410',
  },
  {
    label: '机组6',
    value: '0.1260',
  },
  {
    label: '机组7',
    value: '0.1000',
  },
  {
    label: '机组8',
    value: '0.1140',
  },
  {
    label: '机组9',
    value: '0.1110',
  },
  {
    label: '机组10',
    value: '0.1280',
  },
])
 

const showResultModal = ref(false);
const allocationResult = ref<AllocationResult | null>(null);
function onAgcOptimizeButtonClicked() 
{
    
  // Call power_allocation function
  const result = power_allocation(
    command_totalPower.value,
    unitHealth.value,
    regulationEfficiencyIndex.value
  );
  
  // show results
  if (result) {
    console.log('power_allocation  Result:', result);
    // Here you can update the UI with the results
    allocationResult.value = result;
    showResultModal.value = true;    
  }
}
</script>

<style lang="scss" scoped>
$emphasize-color: #74f7fd;
.container {
  box-sizing: border-box;
  display: grid;
  grid-template-columns: repeat(1, 1fr);
  align-content: start;
  height: 100%;
  padding-top: 1px;
  .unit {
    margin-top: 1px;
    color: #ba5c0a;
  }
  .separator {
    height: 1px;
    margin: 1px 0;
    background: linear-gradient(to right, transparent, rgba(93, 101, 122, 50%), transparent);
  }
  .grid-container {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    grid-gap: 1px;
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
    padding: 2px 3px;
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
        width: 5em;
        margin-right: 6px;
        font-size: 18px;
        font-weight: bold;
        color: #fff;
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