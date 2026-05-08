import request from '@/utils/request'

export function courseDistribution(query) {
  return request({ url: '/edu/statistics/distribution', method: 'get', params: query })
}
