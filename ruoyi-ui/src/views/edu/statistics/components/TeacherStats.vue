<template>
  <div>
    <el-form :inline="true" size="small">
      <el-form-item label="开课ID"><el-input v-model="query.openCourseId" /></el-form-item>
      <el-form-item><el-button type="primary" @click="load">查看分布</el-button></el-form-item>
    </el-form>
    <el-table :data="rows"><el-table-column v-for="col in columns" :key="col" :label="col" :prop="col" align="center" /></el-table>
  </div>
</template>
<script>
import { courseDistribution } from '@/api/edu/statistics'
export default { data() { return { query: {}, rows: [], columns: [] } }, methods: { load() { courseDistribution(this.query).then(res => { this.rows = res.data || []; this.columns = this.rows.length ? Object.keys(this.rows[0]) : [] }) } } }
</script>
