package com.ruoyi.system.service.edu.impl;

import java.util.Date;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.system.domain.edu.EduOpenCourse;
import com.ruoyi.system.domain.edu.EduScheduleAppeal;
import com.ruoyi.system.domain.edu.EduTeacher;
import com.ruoyi.system.domain.edu.EduTeachingNotice;
import com.ruoyi.system.mapper.edu.EduOpenCourseMapper;
import com.ruoyi.system.mapper.edu.EduScheduleAppealMapper;
import com.ruoyi.system.mapper.edu.EduTeacherMapper;
import com.ruoyi.system.mapper.edu.EduTeachingNoticeMapper;
import com.ruoyi.system.service.edu.IEduScheduleAppealService;

/** 课程时间申诉Service业务层处理 */
@Service
public class EduScheduleAppealServiceImpl implements IEduScheduleAppealService
{
    @Autowired
    protected EduScheduleAppealMapper appealMapper;
    @Autowired
    private EduTeacherMapper teacherMapper;
    @Autowired
    private EduOpenCourseMapper openCourseMapper;
    @Autowired
    private EduTeachingNoticeMapper noticeMapper;

    @Override
    public List<EduScheduleAppeal> selectEduScheduleAppealList(EduScheduleAppeal appeal)
    {
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("teacher"))
        {
            appeal.setTeacherId(currentTeacher().getTeacherId());
        }
        return appealMapper.selectEduScheduleAppealList(appeal);
    }

    @Override
    public EduScheduleAppeal selectEduScheduleAppealById(Long appealId)
    {
        return appealMapper.selectEduScheduleAppealById(appealId);
    }

    @Override
    public int insertEduScheduleAppeal(EduScheduleAppeal appeal)
    {
        return appealMapper.insertEduScheduleAppeal(appeal);
    }

    @Override
    public int updateEduScheduleAppeal(EduScheduleAppeal appeal)
    {
        return appealMapper.updateEduScheduleAppeal(appeal);
    }

    @Override
    public int deleteEduScheduleAppealByIds(Long[] appealIds)
    {
        return appealMapper.deleteEduScheduleAppealByIds(appealIds);
    }

    @Override
    public int deleteEduScheduleAppealById(Long appealId)
    {
        return appealMapper.deleteEduScheduleAppealById(appealId);
    }

    @Override
    public int applyAppeal(EduScheduleAppeal appeal)
    {
        EduTeacher teacher = currentTeacher();
        EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(appeal.getOpenCourseId());
        if (openCourse == null || !teacher.getTeacherId().equals(openCourse.getTeacherId()))
        {
            throw new ServiceException("只能为本人课程提交调课申诉");
        }
        appeal.setTeacherId(teacher.getTeacherId());
        appeal.setAuditStatus("PENDING");
        appeal.setCreateBy(SecurityUtils.getUsername());
        return appealMapper.insertEduScheduleAppeal(appeal);
    }

    @Override
    public int auditAppeal(EduScheduleAppeal appeal)
    {
        EduScheduleAppeal old = appealMapper.selectEduScheduleAppealById(appeal.getAppealId());
        if (old == null)
        {
            throw new ServiceException("申诉记录不存在");
        }
        if ("APPROVED".equals(appeal.getAuditStatus()))
        {
            EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(old.getOpenCourseId());
            int conflict = openCourseMapper.countConflict(openCourse.getTermId(), openCourse.getClassroom(), openCourse.getTeacherId(), old.getRequestedTime(), openCourse.getOpenCourseId());
            if (conflict > 0)
            {
                throw new ServiceException("目标时间段存在教师或教室冲突");
            }
            openCourse.setTimeSlot(old.getRequestedTime());
            openCourse.setUpdateBy(SecurityUtils.getUsername());
            openCourseMapper.updateEduOpenCourse(openCourse);
        }
        old.setAuditStatus(appeal.getAuditStatus());
        old.setAdminComment(appeal.getAdminComment());
        old.setProcessedBy(SecurityUtils.getUsername());
        old.setProcessedTime(new Date());
        old.setUpdateBy(SecurityUtils.getUsername());
        EduTeachingNotice notice = new EduTeachingNotice();
        notice.setOpenCourseId(old.getOpenCourseId());
        notice.setTeacherId(old.getTeacherId());
        notice.setTitle("调课申诉处理结果");
        notice.setContent("调课申诉已处理，状态：" + old.getAuditStatus() + "，意见：" + (old.getAdminComment() == null ? "" : old.getAdminComment()));
        notice.setStatus("0");
        notice.setCreateBy(SecurityUtils.getUsername());
        noticeMapper.insertEduTeachingNotice(notice);
        return appealMapper.updateEduScheduleAppeal(old);
    }

    private EduTeacher currentTeacher()
    {
        EduTeacher teacher = teacherMapper.selectEduTeacherByUserId(SecurityUtils.getUserId());
        if (teacher == null)
        {
            throw new ServiceException("当前用户未绑定教师档案");
        }
        return teacher;
    }
}
