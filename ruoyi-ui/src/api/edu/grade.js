import request from '@/utils/request'

export function listGrade(query) {
  return request({ url: '/edu/grade/list', method: 'get', params: query })
}

export function inputGrade(data) {
  return request({ url: '/edu/grade/input', method: 'post', data })
}

export function submitGrade(openCourseId) {
  return request({ url: '/edu/grade/submit/' + openCourseId, method: 'put' })
}

export function revokeGrade(gradeId) {
  return request({ url: '/edu/grade/revoke/' + gradeId, method: 'put' })
}

export function transcript(query) {
  return request({ url: '/edu/grade/transcript', method: 'get', params: query })
}
