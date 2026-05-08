<template>
  <div class="app-container">
    <el-tabs v-model="activeName">
      <el-tab-pane label="选课中心" name="available">
        <el-form :model="queryParams" size="small" :inline="true">
          <el-form-item label="课程名称">
            <el-input v-model="queryParams.courseName" clearable placeholder="请输入课程名称" @keyup.enter.native="getAvailable" />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" icon="el-icon-search" size="mini" @click="getAvailable">搜索</el-button>
          </el-form-item>
        </el-form>
        <el-table v-loading="loading" :data="availableList">
          <el-table-column label="课程号" prop="courseCode" align="center" />
          <el-table-column label="课程名称" prop="courseName" align="center" />
          <el-table-column label="学分" prop="credit" align="center" />
          <el-table-column label="教师" prop="teacherName" align="center" />
          <el-table-column label="教室" prop="classroom" align="center" />
          <el-table-column label="时间" prop="timeSlot" align="center" />
          <el-table-column label="容量" align="center">
            <template slot-scope="scope">{{ scope.row.selectedCount || 0 }}/{{ scope.row.capacity }}</template>
          </el-table-column>
          <el-table-column label="操作" align="center" width="120">
            <template slot-scope="scope">
              <el-button type="text" icon="el-icon-check" size="mini" @click="handleSelect(scope.row)" v-hasPermi="['edu:selection:select']">选课</el-button>
            </template>
          </el-table-column>
        </el-table>
      </el-tab-pane>
      <el-tab-pane label="我的课表" name="mine">
        <el-table v-loading="mineLoading" :data="selectionList">
          <el-table-column label="课程" prop="courseName" align="center" />
          <el-table-column label="教师" prop="teacherName" align="center" />
          <el-table-column label="教室" prop="classroom" align="center" />
          <el-table-column label="时间" prop="timeSlot" align="center" />
          <el-table-column label="学分" prop="credit" align="center" />
          <el-table-column label="状态" prop="status" align="center">
            <template slot-scope="scope">
              <el-tag :type="scope.row.status === '0' ? 'success' : 'info'">{{ scope.row.status === '0' ? '已选' : '已退' }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" align="center" width="120">
            <template slot-scope="scope">
              <el-button v-if="scope.row.status === '0'" type="text" icon="el-icon-close" size="mini" @click="handleDrop(scope.row)" v-hasPermi="['edu:selection:drop']">退课</el-button>
            </template>
          </el-table-column>
        </el-table>
      </el-tab-pane>
    </el-tabs>
  </div>
</template>

<script>
import { listSelection, listAvailableCourse, selectCourse, dropCourse } from '@/api/edu/selection'

export default {
  name: 'EduSelection',
  data() {
    return {
      activeName: 'available',
      loading: false,
      mineLoading: false,
      queryParams: {},
      availableList: [],
      selectionList: []
    }
  },
  created() {
    this.getAvailable()
    this.getMine()
  },
  methods: {
    getAvailable() {
      this.loading = true
      listAvailableCourse(this.queryParams).then(res => {
        this.availableList = res.rows
        this.loading = false
      })
    },
    getMine() {
      this.mineLoading = true
      listSelection({ status: undefined }).then(res => {
        this.selectionList = res.rows
        this.mineLoading = false
      })
    },
    handleSelect(row) {
      selectCourse(row.openCourseId).then(() => {
        this.$modal.msgSuccess('选课成功')
        this.getAvailable()
        this.getMine()
      })
    },
    handleDrop(row) {
      this.$modal.confirm('确认退选课程"' + row.courseName + '"？').then(() => dropCourse(row.selectionId)).then(() => {
        this.$modal.msgSuccess('退课成功')
        this.getAvailable()
        this.getMine()
      }).catch(() => {})
    }
  }
}
</script>
