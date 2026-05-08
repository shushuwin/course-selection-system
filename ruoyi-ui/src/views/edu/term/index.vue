<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="88px">
      <el-form-item label="学期名称" prop="termName">
        <el-input v-model="queryParams.termName" placeholder="请输入学期名称" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="当前学期" prop="isCurrent">
        <el-input v-model="queryParams.isCurrent" placeholder="请输入当前学期" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="选课开放" prop="selectionOpen">
        <el-input v-model="queryParams.selectionOpen" placeholder="请输入选课开放" clearable @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd" v-hasPermi="['edu:term:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="el-icon-edit" size="mini" :disabled="single" @click="handleUpdate" v-hasPermi="['edu:term:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="el-icon-delete" size="mini" :disabled="multiple" @click="handleDelete" v-hasPermi="['edu:term:remove']">删除</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="rows" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="编号" align="center" prop="termId" />
      <el-table-column label="学期名称" align="center" prop="termName" />
      <el-table-column label="开始日期" align="center" prop="startDate" />
      <el-table-column label="结束日期" align="center" prop="endDate" />
      <el-table-column label="当前学期" align="center" prop="isCurrent" />
      <el-table-column label="选课开放" align="center" prop="selectionOpen" />
      <el-table-column label="状态" align="center" prop="status" />
      <el-table-column label="创建时间" align="center" prop="createTime" width="180">
        <template slot-scope="scope"><span>{{ parseTime(scope.row.createTime) }}</span></template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)" v-hasPermi="['edu:term:edit']">修改</el-button>
          <el-button size="mini" type="text" icon="el-icon-delete" @click="handleDelete(scope.row)" v-hasPermi="['edu:term:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total>0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" :visible.sync="open" width="620px" append-to-body>
      <el-form ref="form" :model="form" label-width="100px">
        <el-form-item label="学期名称" prop="termName">
          <el-input v-model="form.termName" placeholder="请输入学期名称" />
        </el-form-item>
        <el-form-item label="开始日期" prop="startDate">
          <el-input v-model="form.startDate" placeholder="请输入开始日期" />
        </el-form-item>
        <el-form-item label="结束日期" prop="endDate">
          <el-input v-model="form.endDate" placeholder="请输入结束日期" />
        </el-form-item>
        <el-form-item label="当前学期" prop="isCurrent">
          <el-input v-model="form.isCurrent" placeholder="请输入当前学期" />
        </el-form-item>
        <el-form-item label="选课开放" prop="selectionOpen">
          <el-input v-model="form.selectionOpen" placeholder="请输入选课开放" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-input v-model="form.status" placeholder="请输入状态" />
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
import { listTerm, getTerm, delTerm, addTerm, updateTerm } from '@/api/edu/term'

export default {
  name: 'Term',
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
      form: {}
    }
  },
  created() { this.getList() },
  methods: {
    getList() {
      this.loading = true
      listTerm(this.queryParams).then(response => {
        this.rows = response.rows
        this.total = response.total
        this.loading = false
      })
    },
    cancel() { this.open = false; this.reset() },
    reset() { this.form = {}; this.resetForm('form') },
    handleQuery() { this.queryParams.pageNum = 1; this.getList() },
    resetQuery() { this.resetForm('queryForm'); this.handleQuery() },
    handleSelectionChange(selection) {
      this.ids = selection.map(item => item.termId)
      this.single = selection.length !== 1
      this.multiple = !selection.length
    },
    handleAdd() { this.reset(); this.open = true; this.title = '添加学期' },
    handleUpdate(row) {
      this.reset()
      const id = row.termId || this.ids
      getTerm(id).then(response => { this.form = response.data; this.open = true; this.title = '修改学期' })
    },
    submitForm() {
      if (this.form.termId) {
        updateTerm(this.form).then(() => { this.$modal.msgSuccess('修改成功'); this.open = false; this.getList() })
      } else {
        addTerm(this.form).then(() => { this.$modal.msgSuccess('新增成功'); this.open = false; this.getList() })
      }
    },
    handleDelete(row) {
      const ids = row.termId || this.ids
      this.$modal.confirm('是否确认删除学期编号为"' + ids + '"的数据项？').then(() => delTerm(ids)).then(() => {
        this.getList()
        this.$modal.msgSuccess('删除成功')
      }).catch(() => {})
    }
  }
}
</script>
