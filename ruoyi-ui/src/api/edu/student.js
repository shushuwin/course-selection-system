import request from '@/utils/request'

export function listStudent(query) {
  return request({ url: '/edu/student/list', method: 'get', params: query })
}

export function getStudent(studentId) {
  return request({ url: '/edu/student/' + studentId, method: 'get' })
}

export function addStudent(data) {
  return request({ url: '/edu/student', method: 'post', data })
}

export function updateStudent(data) {
  return request({ url: '/edu/student', method: 'put', data })
}

export function delStudent(studentId) {
  return request({ url: '/edu/student/' + studentId, method: 'delete' })
}
