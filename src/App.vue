<template>
  <Layout :loading="loading">
    <template #left>
      <WidgetPanel04 title="健康状态评估" />
      <!-- <WidgetPanel02 title="历史功率" />
      <WidgetPanel03 title="日发电量监测 " /> -->
    </template>

    <template #right>
      <WidgetPanel07 v-show="current" :title="current + '详情'" :name="current" />
      <WidgetPanel01 v-show="!current" title="调节效能评估" />
      <WidgetPanel05 title="AGC功率精细化分配" />
    </template>

    <template #middle>
      <div ref="container" style="width: 100%; height: 100%"></div>
    </template>
  </Layout>
</template>

<!--  ------------------------------------------   -->
<script setup lang="ts">
import {
  WidgetPanel01,
  WidgetPanel04,
  WidgetPanel05,
  WidgetPanel06,
  WidgetPanel07,
} from '@/components'
import { provide } from 'vue'
import { Layout } from '@/layout'
import { useTurbine } from '@/hooks'

const {
  container,
  loading,
  current,
  eqDecomposeAnimation,
  eqComposeAnimation,
  startWarning,
  stopWarning,
} = useTurbine()

provide('events', {
  eqDecomposeAnimation,
  eqComposeAnimation,
  startWarning,
  stopWarning,
})
</script>