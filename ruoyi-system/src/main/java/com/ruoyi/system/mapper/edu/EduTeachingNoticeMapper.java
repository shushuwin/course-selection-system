package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduTeachingNotice;

/** 教学通知Mapper接口 */
public interface EduTeachingNoticeMapper
{
    public List<EduTeachingNotice> selectEduTeachingNoticeList(EduTeachingNotice notice);

    public EduTeachingNotice selectEduTeachingNoticeById(Long noticeId);

    public int insertEduTeachingNotice(EduTeachingNotice notice);

    public int updateEduTeachingNotice(EduTeachingNotice notice);

    public int deleteEduTeachingNoticeById(Long noticeId);

    public int deleteEduTeachingNoticeByIds(Long[] noticeIds);

}
