import request from '@/utils/request'

export function listCreditRule(query) {
  return request({ url: '/edu/creditRule/list', method: 'get', params: query })
}

export function getCreditRule(ruleId) {
  return request({ url: '/edu/creditRule/' + ruleId, method: 'get' })
}

export function addCreditRule(data) {
  return request({ url: '/edu/creditRule', method: 'post', data })
}

export function updateCreditRule(data) {
  return request({ url: '/edu/creditRule', method: 'put', data })
}

export function delCreditRule(ruleId) {
  return request({ url: '/edu/creditRule/' + ruleId, method: 'delete' })
}
