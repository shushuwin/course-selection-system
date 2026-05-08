import request from '@/utils/request'

export function listTerm(query) {
  return request({ url: '/edu/term/list', method: 'get', params: query })
}

export function getTerm(termId) {
  return request({ url: '/edu/term/' + termId, method: 'get' })
}

export function addTerm(data) {
  return request({ url: '/edu/term', method: 'post', data })
}

export function updateTerm(data) {
  return request({ url: '/edu/term', method: 'put', data })
}

export function delTerm(termId) {
  return request({ url: '/edu/term/' + termId, method: 'delete' })
}
