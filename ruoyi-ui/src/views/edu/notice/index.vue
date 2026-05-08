<template>
  <div class="app-container">
    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd" v-hasPermi="['edu:notice:add']">发布通知</el-button>
      </el-col>
    </el-row>
    <el-table v-loading="loading" :data="rows">
      <el-table-column label="标题" prop="title" align="center" />
      <el-table-column label="范围" align="center">
        <template slot-scope="scope">{{ scope.row.courseName || '全局通知' }}</template>
      </el-table-column>
      <el-table-column label="发布人" align="center">
        <template slot-scope="scope">{{ scope.row.teacherName || scope.row.createBy }}</template>
      </el-table-column>
      <el-table-column label="内容" prop="content" align="center" show-overflow-tooltip />
      <el-table-column label="状态" prop="status" align="center" width="90">
        <template slot-scope="scope">
          <el-tag :type="scope.row.status === '0' ? 'success' : 'info'">{{ scope.row.status === '0' ? '正常' : '已撤回' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="发布时间" prop="createTime" align="center" width="180" />
      <el-table-column label="操作" align="center" width="120">
        <template slot-scope="scope">
          <el-button v-if="scope.row.status === '0'" type="text" size="mini" @click="handleRevoke(scope.row)" v-hasPermi="['edu:notice:remove']">撤回</el-button>
        </template>
      </el-table-column>
    </el-table>
    <pagination v-show="total>0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog title="发布教学通知" :visible.sync="open" width="560px" append-to-body>
      <el-form ref="form" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="通知范围" prop="openCourseId">
          <el-select v-model="form.openCourseId" placeholder="不选课程则发布全局通知" clearable filterable style="width: 100%">
            <el-option
              v-for="item in openCourseOptions"
              :key="item.openCourseId"
              :label="formatOpenCourse(item)"
              :value="item.openCourseId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="标题" prop="title"><el-input v-model="form.title" /></el-form-item>
        <el-form-item label="内容" prop="content"><el-input v-model="form.content" type="textarea" :rows="5" /></el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="open=false">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import { listTeachingNotice, addTeachingNotice, revokeNotice } from '@/api/edu/notice'
import { listOpenCourse } from '@/api/edu/openCourse'

export default {
  name: 'EduNotice',
  data() {
    return {
      loading: false,
      rows: [],
      total: 0,
      queryParams: { pageNum: 1, pageSize: 10 },
      open: false,
      form: {},
      openCourseOptions: [],
      rules: {
        title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
        content: [{ required: true, message: '请输入内容', trigger: 'blur' }]
      }
    }
  },
  created() { this.getList() },
  methods: {
    getList() {
      this.loading = true
      listTeachingNotice(this.queryParams).then(res => {
        this.rows = res.rows
        this.total = res.total
        this.loading = false
      })
    },
    loadOpenCourses() {
      return listOpenCourse({ pageNum: 1, pageSize: 1000, status: '0' }).then(res => {
        this.openCourseOptions = res.rows || []
      })
    },
    formatOpenCourse(item) {
      return `${item.courseName || '未命名课程'} - ${item.teacherName || ''} - ${item.timeSlot || ''}`
    },
    handleAdd() {
      this.form = {}
      this.loadOpenCourses().then(() => { this.open = true })
    },
    submitForm() {
      this.$refs.form.validate(valid => {
        if (!valid) return
        addTeachingNotice(this.form).then(() => {
          this.$modal.msgSuccess('发布成功')
          this.open = false
          this.getList()
        })
      })
    },
    handleRevoke(row) {
      revokeNotice(row.noticeId).then(() => {
        this.$modal.msgSuccess('撤回成功')
        this.getList()
      })
    }
  }
}
</script>
