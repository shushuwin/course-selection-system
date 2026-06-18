import request from '@/utils/request'

export function summary() {
  return request({ url: '/edu/statistics/summary', method: 'get' })
}

export function courseDistribution(query) {
  return request({ url: '/edu/statistics/distribution', method: 'get', params: query })
}
