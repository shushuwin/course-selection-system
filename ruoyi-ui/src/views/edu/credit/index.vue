<template>
  <div class="app-container">
    <el-form :model="queryParams" size="small" :inline="true">
      <el-form-item label="学生ID"><el-input v-model="queryParams.studentId" clearable placeholder="学生本人可留空" /></el-form-item>
      <el-form-item label="学期ID"><el-input v-model="queryParams.termId" clearable /></el-form-item>
      <el-form-item><el-button type="primary" icon="el-icon-search" size="mini" @click="getTranscript">查询</el-button></el-form-item>
    </el-form>
    <el-table v-loading="loading" :data="rows">
      <el-table-column v-for="col in columns" :key="col" :label="col" :prop="col" align="center" />
    </el-table>
  </div>
</template>

<script>
import { transcript } from '@/api/edu/credit'

export default {
  name: 'EduCredit',
  data() {
    return { loading: false, rows: [], columns: [], queryParams: {} }
  },
  methods: {
    getTranscript() {
      this.loading = true
      transcript(this.queryParams).then(res => {
        this.rows = res.data || []
        this.columns = this.rows.length ? Object.keys(this.rows[0]) : []
        this.loading = false
      })
    }
  }
}
</script>
