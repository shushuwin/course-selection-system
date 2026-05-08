import request from '@/utils/request'

export function listTeachingNotice(query) {
  return request({ url: '/edu/notice/list', method: 'get', params: query })
}

export function addTeachingNotice(data) {
  return request({ url: '/edu/notice', method: 'post', data })
}

export function updateTeachingNotice(data) {
  return request({ url: '/edu/notice', method: 'put', data })
}

export function revokeNotice(noticeId) {
  return request({ url: '/edu/notice/revoke/' + noticeId, method: 'put' })
}
