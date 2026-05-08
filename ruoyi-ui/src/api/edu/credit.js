import request from '@/utils/request'

export function transcript(query) {
  return request({ url: '/edu/grade/transcript', method: 'get', params: query })
}
