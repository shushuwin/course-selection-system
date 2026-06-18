<template>
  <div v-loading="loading" class="stats-page">
    <el-row :gutter="12">
      <el-col :xs="12" :sm="6" v-for="item in cards" :key="item.label">
        <el-card shadow="never" class="stat-card">
          <div class="stat-label">{{ item.label }}</div>
          <div class="stat-value">{{ item.value }}</div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="12">
      <el-col :xs="24" :lg="12">
        <el-card shadow="never" class="table-card">
          <div slot="header" class="card-title">学期运行统计</div>
          <el-table :data="termStats" empty-text="暂无学期统计数据">
            <el-table-column prop="termName" label="学期" min-width="130" />
            <el-table-column prop="openCourseCount" label="开课数" align="center" />
            <el-table-column prop="selectionCount" label="选课数" align="center" />
            <el-table-column prop="submittedGradeCount" label="成绩数" align="center" />
            <el-table-column prop="avgScore" label="平均分" align="center" />
          </el-table>
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="12">
        <el-card shadow="never" class="table-card">
          <div slot="header" class="card-title">课程类别统计</div>
          <el-table :data="courseTypeStats" empty-text="暂无课程类别数据">
            <el-table-column prop="courseType" label="类别" min-width="90" />
            <el-table-column prop="courseCount" label="课程数" align="center" />
            <el-table-column prop="selectionCount" label="选课数" align="center" />
            <el-table-column prop="submittedGradeCount" label="成绩数" align="center" />
            <el-table-column prop="avgScore" label="平均分" align="center" />
          </el-table>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="12">
      <el-col :xs="24" :lg="16">
        <el-card shadow="never" class="table-card">
          <div slot="header" class="card-title">热门开课计划</div>
          <el-table :data="topOpenCourses" empty-text="暂无开课数据">
            <el-table-column prop="termName" label="学期" min-width="130" />
            <el-table-column prop="courseName" label="课程" min-width="150" show-overflow-tooltip />
            <el-table-column prop="teacherName" label="教师" align="center" width="100" />
            <el-table-column prop="selectedCount" label="已选" align="center" width="80" />
            <el-table-column prop="capacity" label="容量" align="center" width="80" />
            <el-table-column label="容量占用" min-width="130">
              <template slot-scope="scope">
                <el-progress :percentage="toPercent(scope.row.capacityRate)" />
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="8">
        <el-card shadow="never" class="table-card">
          <div slot="header" class="card-title">调课申诉状态</div>
          <el-table :data="appealStats" empty-text="暂无申诉数据">
            <el-table-column prop="auditStatus" label="状态" />
            <el-table-column prop="total" label="数量" align="center" width="90" />
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script>
import { summary } from '@/api/edu/statistics'

export default {
  name: 'AdminStats',
  data() {
    return {
      loading: false,
      rawCards: {},
      termStats: [],
      courseTypeStats: [],
      topOpenCourses: [],
      appealStats: []
    }
  },
  computed: {
    cards() {
      return [
        { label: '学生数', value: this.rawCards.studentCount || 0 },
        { label: '教师数', value: this.rawCards.teacherCount || 0 },
        { label: '开课计划', value: this.rawCards.openCourseCount || 0 },
        { label: '已提交成绩', value: this.rawCards.submittedGradeCount || 0 },
        { label: '累计选课', value: this.rawCards.selectionCount || 0 },
        { label: '平均分', value: this.formatNumber(this.rawCards.avgScore) },
        { label: '平均绩点', value: this.formatNumber(this.rawCards.avgGradePoint) },
        { label: '通过学分', value: this.formatNumber(this.rawCards.earnedCredit) }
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
        this.rawCards = data.cards || {}
        this.termStats = data.termStats || []
        this.courseTypeStats = data.courseTypeStats || []
        this.topOpenCourses = data.topOpenCourses || []
        this.appealStats = data.appealStats || []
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
.stat-card,
.table-card {
  margin-bottom: 12px;
}
.stat-label {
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
