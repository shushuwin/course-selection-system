<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="88px">
      <el-form-item label="课程号" prop="courseCode">
        <el-input v-model="queryParams.courseCode" placeholder="请输入课程号" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="课程名称" prop="courseName">
        <el-input v-model="queryParams.courseName" placeholder="请输入课程名称" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="课程类型" prop="courseType">
        <el-input v-model="queryParams.courseType" placeholder="请输入课程类型" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd" v-hasPermi="['edu:course:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="el-icon-edit" size="mini" :disabled="single" @click="handleUpdate" v-hasPermi="['edu:course:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="el-icon-delete" size="mini" :disabled="multiple" @click="handleDelete" v-hasPermi="['edu:course:remove']">删除</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="rows" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="编号" align="center" prop="courseId" />
      <el-table-column label="课程号" align="center" prop="courseCode" />
      <el-table-column label="课程名称" align="center" prop="courseName" />
      <el-table-column label="学分" align="center" prop="credit" />
      <el-table-column label="学时" align="center" prop="creditHours" />
      <el-table-column label="课程类型" align="center" prop="courseType" />
      <el-table-column label="计分制" align="center" prop="scoreType" />
      <el-table-column label="创建时间" align="center" prop="createTime" width="180">
        <template slot-scope="scope"><span>{{ parseTime(scope.row.createTime) }}</span></template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)" v-hasPermi="['edu:course:edit']">修改</el-button>
          <el-button size="mini" type="text" icon="el-icon-delete" @click="handleDelete(scope.row)" v-hasPermi="['edu:course:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total>0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" :visible.sync="open" width="620px" append-to-body>
      <el-form ref="form" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="课程号" prop="courseCode">
          <el-input v-model="form.courseCode" placeholder="请输入课程号" maxlength="32" />
        </el-form-item>
        <el-form-item label="课程名称" prop="courseName">
          <el-input v-model="form.courseName" placeholder="请输入课程名称" maxlength="100" />
        </el-form-item>
        <el-form-item label="学分" prop="credit">
          <el-input v-model="form.credit" placeholder="请输入学分" />
        </el-form-item>
        <el-form-item label="学时" prop="creditHours">
          <el-input v-model="form.creditHours" placeholder="请输入学时" />
        </el-form-item>
        <el-form-item label="课程类型" prop="courseType">
          <el-select v-model="form.courseType" placeholder="请选择课程类型">
            <el-option label="必修课" value="必修课" />
            <el-option label="选修课" value="选修课" />
            <el-option label="公共课" value="公共课" />
          </el-select>
        </el-form-item>
        <el-form-item label="计分制" prop="scoreType">
          <el-select v-model="form.scoreType" placeholder="请选择计分制">
            <el-option label="百分制" value="百分制" />
            <el-option label="等级制" value="等级制" />
            <el-option label="二级制" value="二级制" />
          </el-select>
        </el-form-item>
        <el-form-item label="院系" prop="deptId">
          <el-input v-model="form.deptId" placeholder="请输入院系" />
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
  </div>
</template>

<script>
import { listCourse, getCourse, delCourse, addCourse, updateCourse } from '@/api/edu/course'

export default {
  name: 'Course',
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
      queryParams: { pageNum: 1, pageSize: 10 },
      form: {},
      rules: {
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
          { pattern: /^[0-9]+(\.[0-9]{1})?$/, message: '学分必须是数字，最多一位小数', trigger: 'blur' }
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
      listCourse(this.queryParams).then(response => {
        this.rows = response.rows
        this.total = response.total
      }).catch(err => {
        this.$modal.msgError('加载失败')
        console.error('Load error:', err)
      }).finally(() => {
        this.loading = false
      })
    },
    cancel() { this.open = false; this.reset() },
    reset() { this.form = {}; this.resetForm('form') },
    handleQuery() { this.queryParams.pageNum = 1; this.getList() },
    resetQuery() { this.resetForm('queryForm'); this.handleQuery() },
    handleSelectionChange(selection) {
      this.ids = selection.map(item => item.courseId)
      this.single = selection.length !== 1
      this.multiple = !selection.length
    },
    handleAdd() { this.reset(); this.open = true; this.title = '添加课程' },
    handleUpdate(row) {
      this.reset()
      const id = row.courseId || this.ids
      getCourse(id).then(response => { this.form = response.data; this.open = true; this.title = '修改课程' })
    },
    submitForm() {
      this.$refs.form.validate(valid => {
        if (!valid) return
        if (this.form.courseId) {
          updateCourse(this.form).then(() => {
            this.$modal.msgSuccess('修改成功')
            this.open = false
            this.getList()
          }).catch(err => {
            this.$modal.msgError('修改失败')
            console.error('Update error:', err)
          })
        } else {
          addCourse(this.form).then(() => {
            this.$modal.msgSuccess('新增成功')
            this.open = false
            this.getList()
          }).catch(err => {
            this.$modal.msgError('新增失败')
            console.error('Add error:', err)
          })
        }
      })
    },
    handleDelete(row) {
      const ids = row.courseId || this.ids
      this.$modal.confirm('是否确认删除课程编号为"' + ids + '"的数据项？').then(() => delCourse(ids)).then(() => {
        this.getList()
        this.$modal.msgSuccess('删除成功')
      }).catch(err => {
        if (err !== 'cancel') {
          this.$modal.msgError('删除失败')
          console.error('Delete error:', err)
        }
      })
    }
  }
}
</script>
