<template>
  <div class="app-container credit-page">
    <el-form :model="queryParams" size="small" :inline="true" class="query-form">
      <el-form-item v-if="!isStudent" label="学生ID">
        <el-input v-model="queryParams.studentId" clearable placeholder="请输入学生ID" />
      </el-form-item>
      <el-form-item label="学期ID">
        <el-input v-model="queryParams.termId" clearable placeholder="不填则统计全部学期" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="getSummary">查询</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-alert
      v-if="!isStudent && !queryParams.studentId && !loaded"
      title="请输入学生ID后查询；学生账号进入本页会自动统计本人学分完成情况。"
      type="info"
      show-icon
      class="mb16"
    />

    <div v-loading="loading">
      <el-card v-if="student.studentId" shadow="never" class="mb16">
        <div class="student-header">
          <div>
            <div class="student-name">{{ student.studentName }}（{{ student.studentNo }}）</div>
            <div class="student-meta">
              <span>{{ student.deptName || '未设置学院' }}</span>
              <span>{{ student.major || '未设置专业' }}</span>
              <span>{{ student.gradeYear || '-' }}级</span>
            </div>
          </div>
          <div class="progress-box">
            <div class="progress-text">{{ formatNumber(totals.progress) }}%</div>
            <el-progress :percentage="progressValue" :show-text="false" />
          </div>
        </div>
      </el-card>

      <el-row :gutter="12" class="mb16">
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
            <div slot="header" class="card-title">学分分类完成情况</div>
            <el-table :data="completion" empty-text="暂无学分规则或成绩数据">
              <el-table-column prop="courseType" label="课程类别" min-width="90" />
              <el-table-column prop="requiredCredit" label="要求学分" align="center" width="90" />
              <el-table-column prop="earnedCredit" label="已得学分" align="center" width="90" />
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
            <div slot="header" class="card-title">成绩与学分明细</div>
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
        </el-col>
      </el-row>

      <el-card shadow="never" class="table-card mt16">
        <div slot="header" class="card-title">过往学期统计</div>
        <el-table :data="termStats" empty-text="暂无学期统计数据">
          <el-table-column prop="termName" label="学期" min-width="130" />
          <el-table-column prop="selectedCourseCount" label="选课数" align="center" />
          <el-table-column prop="submittedGradeCount" label="已出成绩" align="center" />
          <el-table-column prop="earnedCredit" label="获得学分" align="center" />
          <el-table-column prop="avgScore" label="平均分" align="center" />
          <el-table-column prop="avgGradePoint" label="平均绩点" align="center" />
        </el-table>
      </el-card>
    </div>
  </div>
</template>

<script>
import { creditSummary } from '@/api/edu/credit'

export default {
  name: 'EduCredit',
  data() {
    return {
      loading: false,
      loaded: false,
      queryParams: {
        studentId: undefined,
        termId: undefined
      },
      student: {},
      totals: {},
      completion: [],
      transcript: [],
      termStats: []
    }
  },
  computed: {
    roles() {
      return this.$store.getters.roles || []
    },
    isStudent() {
      return this.roles.includes('student') && !this.roles.includes('admin')
    },
    progressValue() {
      return this.toPercent(this.totals.progress)
    },
    cards() {
      return [
        { label: '要求总学分', value: this.formatNumber(this.totals.requiredCredit) },
        { label: '已完成学分', value: this.formatNumber(this.totals.earnedCredit) },
        { label: '剩余缺口', value: this.formatNumber(this.totals.gapCredit) },
        { label: '通过课程', value: this.totals.passedCourseCount || 0 }
      ]
    }
  },
  created() {
    this.queryParams.studentId = this.$route.query.studentId
    this.queryParams.termId = this.$route.query.termId
    if (this.isStudent || this.queryParams.studentId) {
      this.getSummary()
    }
  },
  methods: {
    getSummary() {
      if (!this.isStudent && !this.queryParams.studentId) {
        this.$modal.msgWarning('请输入学生ID后查询')
        return
      }
      this.loading = true
      creditSummary(this.queryParams).then(res => {
        const data = res.data || {}
        this.student = data.student || {}
        this.totals = data.totals || {}
        this.completion = data.completion || []
        this.transcript = data.transcript || []
        this.termStats = data.termStats || []
        this.loaded = true
      }).finally(() => {
        this.loading = false
      })
    },
    resetQuery() {
      this.queryParams = { studentId: undefined, termId: undefined }
      this.student = {}
      this.totals = {}
      this.completion = []
      this.transcript = []
      this.termStats = []
      this.loaded = false
      if (this.isStudent) {
        this.getSummary()
      }
    },
    toPercent(value) {
      const number = Number(value || 0)
      if (number < 0) return 0
      if (number > 100) return 100
      return Number(number.toFixed(2))
    },
    formatNumber(value) {
      const number = Number(value || 0)
      return Number.isInteger(number) ? String(number) : number.toFixed(1)
    }
  }
}
</script>

<style scoped>
.credit-page .mb16 {
  margin-bottom: 16px;
}
.credit-page .mt16 {
  margin-top: 16px;
}
.student-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.student-name {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}
.student-meta {
  margin-top: 8px;
  color: #606266;
}
.student-meta span + span {
  margin-left: 16px;
}
.progress-box {
  width: 220px;
}
.progress-text {
  text-align: right;
  margin-bottom: 6px;
  color: #303133;
  font-weight: 600;
}
.stat-card {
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
.table-card {
  margin-bottom: 12px;
}
.card-title {
  font-weight: 600;
  color: #303133;
}
@media (max-width: 768px) {
  .student-header {
    display: block;
  }
  .progress-box {
    width: 100%;
    margin-top: 16px;
  }
}
</style>
