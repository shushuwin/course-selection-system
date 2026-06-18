import request from '@/utils/request'

export function transcript(query) {
  return request({ url: '/edu/grade/transcript', method: 'get', params: query })
}

export function creditSummary(query) {
  return request({ url: '/edu/grade/creditSummary', method: 'get', params: query })
}
