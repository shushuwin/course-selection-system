<template>
  <div class="app-container">
    <el-form :model="queryParams" size="small" :inline="true">
      <el-form-item label="开课课程">
        <el-select v-model="queryParams.openCourseId" placeholder="请选择开课课程" clearable filterable>
          <el-option
            v-for="item in openCourseOptions"
            :key="item.openCourseId"
            :label="formatOpenCourse(item)"
            :value="item.openCourseId"
          />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="getList">查询</el-button>
      </el-form-item>
    </el-form>
    <el-table v-loading="loading" :data="rows">
      <el-table-column label="学号" prop="studentNo" align="center" />
      <el-table-column label="学生" prop="studentName" align="center" />
      <el-table-column label="课程" prop="courseName" align="center" />
      <el-table-column label="平时分" prop="usualScore" align="center" />
      <el-table-column label="期末分" prop="finalScore" align="center" />
      <el-table-column label="总评" prop="totalScore" align="center" />
      <el-table-column label="等级" prop="gradeLevel" align="center" />
      <el-table-column label="绩点" prop="gradePoint" align="center" />
      <el-table-column label="提交" prop="isSubmitted" align="center">
        <template slot-scope="scope">
          <el-tag :type="scope.row.isSubmitted === '1' ? 'success' : 'warning'">{{ scope.row.isSubmitted === '1' ? '已提交' : '未提交' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="180">
        <template slot-scope="scope">
          <el-button type="text" icon="el-icon-edit" size="mini" @click="handleInput(scope.row)" v-hasPermi="['edu:grade:input']">录入</el-button>
          <el-button type="text" icon="el-icon-refresh-left" size="mini" @click="handleRevoke(scope.row)" v-hasPermi="['edu:grade:revoke']">撤回</el-button>
        </template>
      </el-table-column>
    </el-table>
    <pagination v-show="total>0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />
    <el-row class="mt20">
      <el-button type="success" icon="el-icon-upload2" size="mini" @click="handleSubmit" v-hasPermi="['edu:grade:submit']">提交当前开课成绩</el-button>
    </el-row>

    <el-dialog title="成绩录入" :visible.sync="open" width="520px" append-to-body>
      <el-form ref="form" :model="form" label-width="90px">
        <el-form-item label="选课ID"><el-input v-model="form.selectionId" /></el-form-item>
        <el-form-item label="平时分"><el-input-number v-model="form.usualScore" :min="0" :max="100" /></el-form-item>
        <el-form-item label="期末分"><el-input-number v-model="form.finalScore" :min="0" :max="100" /></el-form-item>
        <el-form-item label="补考成绩"><el-input-number v-model="form.makeupScore" :min="0" :max="100" /></el-form-item>
        <el-form-item label="成绩标记"><el-input v-model="form.gradeMark" placeholder="△ / ∗ / ^" /></el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitInput">确 定</el-button>
        <el-button @click="open=false">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import { listGrade, inputGrade, submitGrade, revokeGrade } from '@/api/edu/grade'
import { listOpenCourse } from '@/api/edu/openCourse'

export default {
  name: 'EduGrade',
  data() {
    return {
      loading: false,
      rows: [],
      total: 0,
      open: false,
      form: {},
      openCourseOptions: [],
      queryParams: { pageNum: 1, pageSize: 10 }
    }
  },
  created() {
    if (this.$auth.hasPermi('edu:openCourse:list')) {
      this.loadOpenCourses()
    }
    this.getList()
  },
  methods: {
    loadOpenCourses() {
      listOpenCourse({ pageNum: 1, pageSize: 1000, status: '0' }).then(res => {
        this.openCourseOptions = res.rows || []
      })
    },
    formatOpenCourse(item) {
      return `${item.courseName || '未命名课程'} - ${item.teacherName || ''} - ${item.timeSlot || ''}`
    },
    getList() {
      this.loading = true
      listGrade(this.queryParams).then(res => {
        this.rows = res.rows
        this.total = res.total
        this.loading = false
      })
    },
    handleInput(row) {
      this.form = { ...row }
      this.open = true
    },
    submitInput() {
      inputGrade(this.form).then(() => {
        this.$modal.msgSuccess('保存成功')
        this.open = false
        this.getList()
      })
    },
    handleSubmit() {
      if (!this.queryParams.openCourseId) return this.$modal.msgError('请输入开课ID')
      submitGrade(this.queryParams.openCourseId).then(() => {
        this.$modal.msgSuccess('提交成功')
        this.getList()
      })
    },
    handleRevoke(row) {
      revokeGrade(row.gradeId).then(() => {
        this.$modal.msgSuccess('撤回成功')
        this.getList()
      })
    }
  }
}
</script>
