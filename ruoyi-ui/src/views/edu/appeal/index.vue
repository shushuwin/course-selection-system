<template>
  <div class="app-container">
    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="openApply" v-hasPermi="['edu:appeal:apply']">申请调课</el-button>
      </el-col>
    </el-row>
    <el-table v-loading="loading" :data="rows">
      <el-table-column label="课程" prop="courseName" align="center" />
      <el-table-column label="教师" prop="teacherName" align="center" />
      <el-table-column label="原时间" prop="timeSlot" align="center" />
      <el-table-column label="申请时间" prop="requestedTime" align="center" />
      <el-table-column label="原因" prop="reason" align="center" />
      <el-table-column label="状态" prop="auditStatus" align="center" />
      <el-table-column label="批注" prop="adminComment" align="center" />
      <el-table-column label="操作" align="center" width="160">
        <template slot-scope="scope">
          <el-button type="text" size="mini" @click="openAudit(scope.row)" v-hasPermi="['edu:appeal:audit']">审核</el-button>
        </template>
      </el-table-column>
    </el-table>
    <pagination v-show="total>0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" :visible.sync="open" width="520px" append-to-body>
      <el-form :model="form" label-width="100px">
        <el-form-item label="开课ID"><el-input v-model="form.openCourseId" /></el-form-item>
        <el-form-item label="申请时间"><el-input v-model="form.requestedTime" placeholder="如 星期五1-4" /></el-form-item>
        <el-form-item label="原因"><el-input v-model="form.reason" type="textarea" /></el-form-item>
        <el-form-item v-if="auditMode" label="审核状态">
          <el-select v-model="form.auditStatus">
            <el-option label="批准" value="APPROVED" />
            <el-option label="驳回" value="REJECTED" />
          </el-select>
        </el-form-item>
        <el-form-item v-if="auditMode" label="审核意见"><el-input v-model="form.adminComment" type="textarea" /></el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="open=false">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import { listScheduleAppeal, applyAppeal, auditAppeal } from '@/api/edu/appeal'

export default {
  name: 'EduAppeal',
  data() {
    return { loading: false, rows: [], total: 0, queryParams: { pageNum: 1, pageSize: 10 }, open: false, auditMode: false, title: '', form: {} }
  },
  created() { this.getList() },
  methods: {
    getList() {
      this.loading = true
      listScheduleAppeal(this.queryParams).then(res => { this.rows = res.rows; this.total = res.total; this.loading = false })
    },
    openApply() { this.form = {}; this.auditMode = false; this.title = '申请调课'; this.open = true },
    openAudit(row) { this.form = { ...row, auditStatus: 'APPROVED' }; this.auditMode = true; this.title = '审核调课申诉'; this.open = true },
    submitForm() {
      const req = this.auditMode ? auditAppeal(this.form) : applyAppeal(this.form)
      req.then(() => { this.$modal.msgSuccess('保存成功'); this.open = false; this.getList() })
    }
  }
}
</script>
