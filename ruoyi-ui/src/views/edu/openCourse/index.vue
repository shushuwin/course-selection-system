<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="88px">
      <el-form-item label="课程名称" prop="courseName">
        <el-input v-model="queryParams.courseName" placeholder="请输入课程名称" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="教师姓名" prop="teacherName">
        <el-input v-model="queryParams.teacherName" placeholder="请输入教师姓名" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable>
          <el-option label="正常" value="0" />
          <el-option label="停用" value="1" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd" v-hasPermi="['edu:openCourse:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="el-icon-edit" size="mini" :disabled="single" @click="handleUpdate" v-hasPermi="['edu:openCourse:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="el-icon-delete" size="mini" :disabled="multiple" @click="handleDelete" v-hasPermi="['edu:openCourse:remove']">删除</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="rows" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="开课编号" align="center" prop="openCourseId" width="90" />
      <el-table-column label="学期" align="center" prop="termName" />
      <el-table-column label="课程号" align="center" prop="courseCode" width="110" />
      <el-table-column label="课程名称" align="center" prop="courseName" />
      <el-table-column label="教师工号" align="center" prop="teacherNo" width="100" />
      <el-table-column label="教师" align="center" prop="teacherName" width="100" />
      <el-table-column label="教室" align="center" prop="classroom" width="100" />
      <el-table-column label="上课时间" align="center" prop="timeSlot" />
      <el-table-column label="容量" align="center" width="90">
        <template slot-scope="scope">{{ scope.row.selectedCount || 0 }}/{{ scope.row.capacity }}</template>
      </el-table-column>
      <el-table-column label="状态" align="center" prop="status" width="90">
        <template slot-scope="scope">
          <el-tag :type="scope.row.status === '0' ? 'success' : 'info'">{{ scope.row.status === '0' ? '正常' : '停用' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width" width="140">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)" v-hasPermi="['edu:openCourse:edit']">修改</el-button>
          <el-button size="mini" type="text" icon="el-icon-delete" @click="handleDelete(scope.row)" v-hasPermi="['edu:openCourse:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total>0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" :visible.sync="open" width="620px" append-to-body>
      <el-form ref="form" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="学期" prop="termId">
          <el-select v-model="form.termId" placeholder="请选择学期" filterable clearable style="width: 100%">
            <el-option v-for="item in termOptions" :key="item.termId" :label="item.termName" :value="item.termId" />
          </el-select>
        </el-form-item>
        <el-form-item label="课程" prop="courseId">
          <div class="course-select-row">
            <el-select v-model="form.courseId" placeholder="请选择课程" filterable clearable class="course-select">
              <el-option v-for="item in courseOptions" :key="item.courseId" :label="item.courseCode + ' - ' + item.courseName" :value="item.courseId" />
            </el-select>
            <el-button type="primary" plain icon="el-icon-plus" @click="handleCreateCourse" v-hasPermi="['edu:course:add']">新增课程</el-button>
          </div>
        </el-form-item>
        <el-form-item label="任课教师" prop="teacherId">
          <el-select v-model="form.teacherId" placeholder="请选择教师，不要手工输入工号" filterable clearable style="width: 100%">
            <el-option v-for="item in teacherOptions" :key="item.teacherId" :label="item.teacherName + '（' + item.teacherNo + '）'" :value="item.teacherId" />
          </el-select>
        </el-form-item>
        <el-form-item label="教室" prop="classroom">
          <el-input v-model="form.classroom" placeholder="请输入教室" />
        </el-form-item>
        <el-form-item label="上课时间" prop="timeSlot">
          <el-input v-model="form.timeSlot" placeholder="例如：星期四1-4" />
        </el-form-item>
        <el-form-item label="容量" prop="capacity">
          <el-input-number v-model="form.capacity" :min="1" :max="500" controls-position="right" style="width: 100%" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="form.status">
            <el-radio label="0">正常</el-radio>
            <el-radio label="1">停用</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="cancel">取 消</el-button>
      </div>
    </el-dialog>

    <el-dialog title="新增课程" :visible.sync="courseOpen" width="560px" append-to-body>
      <el-form ref="courseForm" :model="courseForm" :rules="courseRules" label-width="100px">
        <el-form-item label="课程号" prop="courseCode">
          <el-input v-model="courseForm.courseCode" placeholder="请输入课程号" maxlength="32" />
        </el-form-item>
        <el-form-item label="课程名称" prop="courseName">
          <el-input v-model="courseForm.courseName" placeholder="请输入课程名称" maxlength="100" />
        </el-form-item>
        <el-form-item label="学分" prop="credit">
          <el-input v-model="courseForm.credit" placeholder="请输入学分，例如：3 或 2.5" />
        </el-form-item>
        <el-form-item label="学时" prop="creditHours">
          <el-input v-model="courseForm.creditHours" placeholder="请输入学时，例如：48" />
        </el-form-item>
        <el-form-item label="课程类型" prop="courseType">
          <el-select v-model="courseForm.courseType" placeholder="请选择课程类型" style="width: 100%">
            <el-option label="必修课" value="必修课" />
            <el-option label="选修课" value="选修课" />
            <el-option label="公共课" value="公共课" />
          </el-select>
        </el-form-item>
        <el-form-item label="计分制" prop="scoreType">
          <el-select v-model="courseForm.scoreType" placeholder="请选择计分制" style="width: 100%">
            <el-option label="百分制" value="百分制" />
            <el-option label="等级制" value="等级制" />
            <el-option label="二级制" value="二级制" />
          </el-select>
        </el-form-item>
        <el-form-item label="院系" prop="deptId">
          <el-input v-model="courseForm.deptId" placeholder="请输入院系ID，可留空" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="courseForm.status">
            <el-radio label="0">正常</el-radio>
            <el-radio label="1">停用</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="courseForm.remark" type="textarea" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitCourseForm">确 定</el-button>
        <el-button @click="cancelCourse">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import { listOpenCourse, getOpenCourse, delOpenCourse, addOpenCourse, updateOpenCourse } from '@/api/edu/openCourse'
import { listTerm } from '@/api/edu/term'
import { listCourse, addCourse } from '@/api/edu/course'
import { listTeacher } from '@/api/edu/teacher'

export default {
  name: 'OpenCourse',
  data() {
    return {
      loading: true,
      ids: [],
      single: true,
      multiple: true,
      showSearch: true,
      total: 0,
      rows: [],
      title: '',
      open: false,
      courseOpen: false,
      queryParams: { pageNum: 1, pageSize: 10 },
      form: {},
      courseForm: {},
      termOptions: [],
      courseOptions: [],
      teacherOptions: [],
      rules: {
        termId: [{ required: true, message: '请选择学期', trigger: 'change' }],
        courseId: [{ required: true, message: '请选择课程', trigger: 'change' }],
        teacherId: [{ required: true, message: '请选择教师', trigger: 'change' }],
        classroom: [{ required: true, message: '请输入教室', trigger: 'blur' }],
        timeSlot: [{ required: true, message: '请输入上课时间', trigger: 'blur' }],
        capacity: [{ required: true, message: '请输入容量', trigger: 'blur' }]
      },
      courseRules: {
        courseCode: [
          { required: true, message: '请输入课程号', trigger: 'blur' },
          { min: 1, max: 32, message: '课程号长度在1-32之间', trigger: 'blur' }
        ],
        courseName: [
          { required: true, message: '请输入课程名称', trigger: 'blur' },
          { min: 1, max: 100, message: '课程名称长度在1-100之间', trigger: 'blur' }
        ],
        credit: [
          { required: true, message: '请输入学分', trigger: 'blur' },
          { pattern: /^[0-9]+(\.[0-9])?$/, message: '学分必须是数字，最多一位小数', trigger: 'blur' }
        ],
        creditHours: [
          { required: true, message: '请输入学时', trigger: 'blur' },
          { pattern: /^[0-9]+$/, message: '学时必须是整数', trigger: 'blur' }
        ],
        courseType: [
          { required: true, message: '请选择课程类型', trigger: 'change' }
        ],
        scoreType: [
          { required: true, message: '请选择计分制', trigger: 'change' }
        ]
      }
    }
  },
  created() { this.getList() },
  methods: {
    getList() {
      this.loading = true
      listOpenCourse(this.queryParams).then(response => {
        this.rows = response.rows
        this.total = response.total
        this.loading = false
      })
    },
    loadOptions() {
      return Promise.all([
        listTerm({ pageNum: 1, pageSize: 1000 }),
        listCourse({ pageNum: 1, pageSize: 1000 }),
        listTeacher({ pageNum: 1, pageSize: 1000, status: '0' })
      ]).then(([terms, courses, teachers]) => {
        this.termOptions = terms.rows || []
        this.courseOptions = courses.rows || []
        this.teacherOptions = teachers.rows || []
      })
    },
    cancel() { this.open = false; this.reset() },
    cancelCourse() { this.courseOpen = false; this.resetCourse() },
    reset() {
      this.form = { selectedCount: 0, status: '0' }
      this.resetForm('form')
    },
    resetCourse() {
      this.courseForm = { status: '0' }
      this.resetForm('courseForm')
    },
    handleQuery() { this.queryParams.pageNum = 1; this.getList() },
    resetQuery() { this.resetForm('queryForm'); this.handleQuery() },
    handleSelectionChange(selection) {
      this.ids = selection.map(item => item.openCourseId)
      this.single = selection.length !== 1
      this.multiple = !selection.length
    },
    handleAdd() {
      this.reset()
      this.loadOptions().then(() => {
        this.open = true
        this.title = '添加开课计划'
      })
    },
    handleCreateCourse() {
      this.resetCourse()
      this.courseOpen = true
    },
    handleUpdate(row) {
      this.reset()
      const id = row.openCourseId || this.ids
      Promise.all([this.loadOptions(), getOpenCourse(id)]).then(([, response]) => {
        this.form = response.data
        if (!this.form.status) this.form.status = '0'
        this.open = true
        this.title = '修改开课计划'
      })
    },
    submitForm() {
      this.$refs.form.validate(valid => {
        if (!valid) return
        const request = this.form.openCourseId ? updateOpenCourse(this.form) : addOpenCourse(this.form)
        request.then(() => {
          this.$modal.msgSuccess(this.form.openCourseId ? '修改成功' : '新增成功')
          this.open = false
          this.getList()
        })
      })
    },
    submitCourseForm() {
      this.$refs.courseForm.validate(valid => {
        if (!valid) return
        const courseCode = this.courseForm.courseCode
        addCourse(this.courseForm).then(() => {
          this.$modal.msgSuccess('新增课程成功')
          this.courseOpen = false
          return listCourse({ pageNum: 1, pageSize: 1000 })
        }).then(response => {
          this.courseOptions = response.rows || []
          const created = this.courseOptions.find(item => item.courseCode === courseCode)
          if (created) {
            this.form.courseId = created.courseId
          }
          this.resetCourse()
        })
      })
    },
    handleDelete(row) {
      const ids = row.openCourseId || this.ids
      this.$modal.confirm('是否确认删除开课计划编号为"' + ids + '"的数据项？').then(() => delOpenCourse(ids)).then(() => {
        this.getList()
        this.$modal.msgSuccess('删除成功')
      }).catch(() => {})
    }
  }
}
</script>

<style scoped>
.course-select-row {
  display: flex;
  gap: 8px;
}

.course-select {
  flex: 1;
}
</style>
