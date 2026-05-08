import request from '@/utils/request'

export function listTeacher(query) {
  return request({ url: '/edu/teacher/list', method: 'get', params: query })
}

export function getTeacher(teacherId) {
  return request({ url: '/edu/teacher/' + teacherId, method: 'get' })
}

export function addTeacher(data) {
  return request({ url: '/edu/teacher', method: 'post', data })
}

export function updateTeacher(data) {
  return request({ url: '/edu/teacher', method: 'put', data })
}

export function delTeacher(teacherId) {
  return request({ url: '/edu/teacher/' + teacherId, method: 'delete' })
}
