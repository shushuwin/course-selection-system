<template>
  <div v-loading="loading" class="stats-page">
    <el-card v-if="student.studentId" shadow="never" class="student-card">
      <div class="student-name">{{ student.studentName }}（{{ student.studentNo }}）</div>
      <div class="student-meta">
        {{ student.deptName || '未设置学院' }} / {{ student.major || '未设置专业' }} / {{ student.gradeYear || '-' }}级
      </div>
    </el-card>

    <el-row :gutter="12">
      <el-col :xs="12" :sm="6" v-for="item in cards" :key="item.label">
        <el-card shadow="never" class="stat-card">
          <div class="stat-label">{{ item.label }}</div>
          <div class="stat-value">{{ item.value }}</div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="12">
      <el-col :xs="24" :lg="10">
        <el-card shadow="never" class="table-card">
          <div slot="header" class="card-title">学分完成情况</div>
          <el-table :data="completion" empty-text="暂无学分规则或成绩数据">
            <el-table-column prop="courseType" label="类别" min-width="90" />
            <el-table-column prop="requiredCredit" label="要求" align="center" width="80" />
            <el-table-column prop="earnedCredit" label="已得" align="center" width="80" />
            <el-table-column prop="gapCredit" label="缺口" align="center" width="80" />
            <el-table-column label="完成度" min-width="130">
              <template slot-scope="scope">
                <el-progress :percentage="toPercent(scope.row.progress)" />
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="14">
        <el-card shadow="never" class="table-card">
          <div slot="header" class="card-title">过往学期统计</div>
          <el-table :data="termStats" empty-text="暂无学期统计数据">
            <el-table-column prop="termName" label="学期" min-width="130" />
            <el-table-column prop="selectedCourseCount" label="选课数" align="center" />
            <el-table-column prop="submittedGradeCount" label="成绩数" align="center" />
            <el-table-column prop="earnedCredit" label="获得学分" align="center" />
            <el-table-column prop="avgScore" label="平均分" align="center" />
            <el-table-column prop="avgGradePoint" label="平均绩点" align="center" />
          </el-table>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="table-card">
      <div slot="header" class="card-title">成绩明细</div>
      <el-table :data="transcript" empty-text="暂无已提交成绩">
        <el-table-column prop="termName" label="学期" min-width="130" />
        <el-table-column prop="courseName" label="课程" min-width="150" show-overflow-tooltip />
        <el-table-column prop="courseType" label="类别" align="center" width="80" />
        <el-table-column prop="credit" label="学分" align="center" width="70" />
        <el-table-column prop="resultValue" label="成绩" align="center" width="90" />
        <el-table-column prop="gradePoint" label="绩点" align="center" width="80" />
        <el-table-column label="状态" align="center" width="90">
          <template slot-scope="scope">
            <el-tag :type="scope.row.isPassed === '1' ? 'success' : 'danger'" size="mini">
              {{ scope.row.isPassed === '1' ? '通过' : '未通过' }}
            </el-tag>
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<script>
import { summary } from '@/api/edu/statistics'

export default {
  name: 'StudentStats',
  data() {
    return {
      loading: false,
      student: {},
      rawCards: {},
      totals: {},
      completion: [],
      termStats: [],
      transcript: []
    }
  },
  computed: {
    cards() {
      return [
        { label: '当前选课', value: this.rawCards.selectedCourseCount || 0 },
        { label: '已出成绩', value: this.rawCards.submittedGradeCount || 0 },
        { label: '已完成学分', value: this.formatNumber(this.totals.earnedCredit || this.rawCards.earnedCredit) },
        { label: '学分进度', value: this.formatNumber(this.totals.progress) + '%' },
        { label: '平均分', value: this.formatNumber(this.rawCards.avgScore) },
        { label: '平均绩点', value: this.formatNumber(this.rawCards.avgGradePoint) }
      ]
    }
  },
  created() {
    this.load()
  },
  methods: {
    load() {
      this.loading = true
      summary().then(res => {
        const data = res.data || {}
        this.student = data.student || {}
        this.rawCards = data.cards || {}
        this.totals = data.totals || {}
        this.completion = data.completion || []
        this.termStats = data.termStats || []
        this.transcript = data.transcript || []
      }).finally(() => {
        this.loading = false
      })
    },
    toPercent(value) {
      const number = Number(value || 0)
      if (number < 0) return 0
      if (number > 100) return 100
      return Number(number.toFixed(2))
    },
    formatNumber(value) {
      const number = Number(value || 0)
      return Number.isInteger(number) ? String(number) : number.toFixed(2)
    }
  }
}
</script>

<style scoped>
.student-card,
.stat-card,
.table-card {
  margin-bottom: 12px;
}
.student-name {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}
.student-meta,
.stat-label {
  margin-top: 6px;
  color: #606266;
}
.stat-value {
  margin-top: 8px;
  font-size: 24px;
  font-weight: 600;
  color: #303133;
}
.card-title {
  font-weight: 600;
  color: #303133;
}
</style>
