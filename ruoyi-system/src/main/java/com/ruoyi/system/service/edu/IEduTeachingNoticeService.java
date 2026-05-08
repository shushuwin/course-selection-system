package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduTeachingNotice;

/** 教学通知Service接口 */
public interface IEduTeachingNoticeService
{
    public List<EduTeachingNotice> selectEduTeachingNoticeList(EduTeachingNotice notice);

    public EduTeachingNotice selectEduTeachingNoticeById(Long noticeId);

    public int insertEduTeachingNotice(EduTeachingNotice notice);

    public int updateEduTeachingNotice(EduTeachingNotice notice);

    public int deleteEduTeachingNoticeByIds(Long[] noticeIds);

    public int deleteEduTeachingNoticeById(Long noticeId);

    public int publishNotice(EduTeachingNotice notice);

    public int revokeNotice(Long noticeId);

}
