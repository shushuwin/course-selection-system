package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduScheduleAppeal;

/** 课程时间申诉Mapper接口 */
public interface EduScheduleAppealMapper
{
    public List<EduScheduleAppeal> selectEduScheduleAppealList(EduScheduleAppeal appeal);

    public EduScheduleAppeal selectEduScheduleAppealById(Long appealId);

    public int insertEduScheduleAppeal(EduScheduleAppeal appeal);

    public int updateEduScheduleAppeal(EduScheduleAppeal appeal);

    public int deleteEduScheduleAppealById(Long appealId);

    public int deleteEduScheduleAppealByIds(Long[] appealIds);

}
