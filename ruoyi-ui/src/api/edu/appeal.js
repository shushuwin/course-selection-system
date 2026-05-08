import request from '@/utils/request'

export function listScheduleAppeal(query) {
  return request({ url: '/edu/appeal/list', method: 'get', params: query })
}

export function applyAppeal(data) {
  return request({ url: '/edu/appeal/apply', method: 'post', data })
}

export function auditAppeal(data) {
  return request({ url: '/edu/appeal/audit', method: 'put', data })
}
