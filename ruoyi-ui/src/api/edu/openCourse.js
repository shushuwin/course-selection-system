import request from '@/utils/request'

export function listOpenCourse(query) {
  return request({ url: '/edu/openCourse/list', method: 'get', params: query })
}

export function getOpenCourse(openCourseId) {
  return request({ url: '/edu/openCourse/' + openCourseId, method: 'get' })
}

export function addOpenCourse(data) {
  return request({ url: '/edu/openCourse', method: 'post', data })
}

export function updateOpenCourse(data) {
  return request({ url: '/edu/openCourse', method: 'put', data })
}

export function delOpenCourse(openCourseId) {
  return request({ url: '/edu/openCourse/' + openCourseId, method: 'delete' })
}
