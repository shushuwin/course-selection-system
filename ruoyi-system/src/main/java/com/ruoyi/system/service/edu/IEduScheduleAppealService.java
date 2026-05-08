package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduScheduleAppeal;

/** 课程时间申诉Service接口 */
public interface IEduScheduleAppealService
{
    public List<EduScheduleAppeal> selectEduScheduleAppealList(EduScheduleAppeal appeal);

    public EduScheduleAppeal selectEduScheduleAppealById(Long appealId);

    public int insertEduScheduleAppeal(EduScheduleAppeal appeal);

    public int updateEduScheduleAppeal(EduScheduleAppeal appeal);

    public int deleteEduScheduleAppealByIds(Long[] appealIds);

    public int deleteEduScheduleAppealById(Long appealId);

    public int applyAppeal(EduScheduleAppeal appeal);

    public int auditAppeal(EduScheduleAppeal appeal);

}
