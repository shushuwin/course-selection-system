import request from '@/utils/request'

export function listSelection(query) {
  return request({ url: '/edu/selection/list', method: 'get', params: query })
}

export function listAvailableCourse(query) {
  return request({ url: '/edu/selection/available', method: 'get', params: query })
}

export function selectCourse(openCourseId) {
  return request({ url: '/edu/selection/select/' + openCourseId, method: 'post' })
}

export function dropCourse(selectionId) {
  return request({ url: '/edu/selection/drop/' + selectionId, method: 'put' })
}
