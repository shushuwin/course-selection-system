<template>
  <div class="app-container">
    <component :is="currentComponent" />
  </div>
</template>

<script>
import AdminStats from './components/AdminStats'
import TeacherStats from './components/TeacherStats'
import StudentStats from './components/StudentStats'

export default {
  name: 'EduStatistics',
  components: { AdminStats, TeacherStats, StudentStats },
  computed: {
    currentComponent() {
      const roles = this.$store.getters.roles || []
      if (roles.includes('admin')) return 'AdminStats'
      if (roles.includes('teacher')) return 'TeacherStats'
      return 'StudentStats'
    }
  }
}
</script>
