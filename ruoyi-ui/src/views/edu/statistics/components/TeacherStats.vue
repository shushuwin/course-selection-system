<template>
  <div v-loading="loading" class="stats-page">
    <el-card v-if="teacher.teacherId" shadow="never" class="teacher-card">
      <div class="teacher-name">{{ teacher.teacherName }}（{{ teacher.teacherNo }}）</div>
      <div class="teacher-meta">{{ teacher.title || '未设置职称' }}</div>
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
      <el-col :xs="24" :lg="16">
        <el-card shadow="never" class="table-card">
          <div slot="header" class="card-title">本人课程统计</div>
          <el-table :data="courses" empty-text="暂无本人开课数据" @row-click="selectCourse">
            <el-table-column prop="termName" label="学期" min-width="130" />
            <el-table-column prop="courseName" label="课程" min-width="150" show-overflow-tooltip />
            <el-table-column prop="selectedCount" label="已选" align="center" width="80" />
            <el-table-column prop="submittedGradeCount" label="已出成绩" align="center" width="90" />
            <el-table-column prop="pendingGradeCount" label="待录入" align="center" width="90" />
            <el-table-column prop="avgScore" label="平均分" align="center" width="90" />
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

    <el-card shadow="never" class="table-card">
      <div slot="header" class="distribution-header">
        <span class="card-title">课程成绩分布</span>
        <el-select v-model="query.openCourseId" size="mini" placeholder="选择课程" @change="loadDistribution">
          <el-option
            v-for="course in courses"
            :key="course.openCourseId"
            :label="course.courseName + ' / ' + course.termName"
            :value="course.openCourseId"
          />
        </el-select>
      </div>
      <el-table :data="distributionRows" empty-text="暂无成绩分布数据">
        <el-table-column prop="scoreBand" label="分数段" />
        <el-table-column prop="total" label="数量/指标值" align="center" />
      </el-table>
    </el-card>
  </div>
</template>

<script>
import { summary, courseDistribution } from '@/api/edu/statistics'

export default {
  name: 'TeacherStats',
  data() {
    return {
      loading: false,
      teacher: {},
      rawCards: {},
      courses: [],
      appealStats: [],
      query: {
        openCourseId: undefined
      },
      distributionRows: []
    }
  },
  computed: {
    cards() {
      return [
        { label: '开课计划', value: this.rawCards.openCourseCount || 0 },
        { label: '选课人数', value: this.rawCards.selectionCount || 0 },
        { label: '已提交成绩', value: this.rawCards.submittedGradeCount || 0 },
        { label: '待录入成绩', value: this.rawCards.pendingGradeCount || 0 },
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
        this.teacher = data.teacher || {}
        this.rawCards = data.cards || {}
        this.courses = data.courses || []
        this.appealStats = data.appealStats || []
        if (this.courses.length) {
          this.query.openCourseId = this.courses[0].openCourseId
          this.loadDistribution()
        }
      }).finally(() => {
        this.loading = false
      })
    },
    selectCourse(row) {
      this.query.openCourseId = row.openCourseId
      this.loadDistribution()
    },
    loadDistribution() {
      if (!this.query.openCourseId) {
        this.distributionRows = []
        return
      }
      courseDistribution(this.query).then(res => {
        this.distributionRows = res.data || []
      })
    },
    formatNumber(value) {
      const number = Number(value || 0)
      return Number.isInteger(number) ? String(number) : number.toFixed(2)
    }
  }
}
</script>

<style scoped>
.teacher-card,
.stat-card,
.table-card {
  margin-bottom: 12px;
}
.teacher-name {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}
.teacher-meta,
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
.distribution-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
</style>
