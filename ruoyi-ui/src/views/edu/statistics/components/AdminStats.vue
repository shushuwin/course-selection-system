<template>
  <div>
    <el-row :gutter="12">
      <el-col :span="6" v-for="item in cards" :key="item.label">
        <el-card shadow="never"><div class="stat-label">{{ item.label }}</div><div class="stat-value">{{ item.value }}</div></el-card>
      </el-col>
    </el-row>
    <el-alert class="mt20" title="管理员统计视图包含学生数、开课数、成绩分布、GPA趋势等指标，导入演示数据后可通过统计接口扩展真实图表。" type="info" show-icon />
  </div>
</template>
<script>
export default { data() { return { cards: [{ label: '在校学生数', value: 7 }, { label: '本学期开课', value: 4 }, { label: '成绩课程', value: 0 }, { label: '平均学分', value: '待统计' }] } } }
</script>
<style scoped>.stat-label{color:#606266}.stat-value{font-size:24px;margin-top:8px}</style>
