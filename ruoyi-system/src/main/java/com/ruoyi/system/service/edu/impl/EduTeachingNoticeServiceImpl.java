package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.system.domain.edu.EduOpenCourse;
import com.ruoyi.system.domain.edu.EduStudent;
import com.ruoyi.system.domain.edu.EduTeacher;
import com.ruoyi.system.domain.edu.EduTeachingNotice;
import com.ruoyi.system.mapper.edu.EduOpenCourseMapper;
import com.ruoyi.system.mapper.edu.EduStudentMapper;
import com.ruoyi.system.mapper.edu.EduTeacherMapper;
import com.ruoyi.system.mapper.edu.EduTeachingNoticeMapper;
import com.ruoyi.system.service.edu.IEduTeachingNoticeService;

/** 教学通知Service业务层处理 */
@Service
public class EduTeachingNoticeServiceImpl implements IEduTeachingNoticeService
{
    @Autowired
    protected EduTeachingNoticeMapper noticeMapper;
    @Autowired
    private EduTeacherMapper teacherMapper;
    @Autowired
    private EduStudentMapper studentMapper;
    @Autowired
    private EduOpenCourseMapper openCourseMapper;

    @Override
    public List<EduTeachingNotice> selectEduTeachingNoticeList(EduTeachingNotice notice)
    {
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("teacher"))
        {
            EduTeacher teacher = currentTeacher();
            notice.getParams().put("currentTeacherId", teacher.getTeacherId());
        }
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("student"))
        {
            EduStudent student = studentMapper.selectEduStudentByUserId(SecurityUtils.getUserId());
            if (student == null)
            {
                throw new ServiceException("当前用户未绑定学生档案");
            }
            notice.getParams().put("studentId", student.getStudentId());
        }
        return noticeMapper.selectEduTeachingNoticeList(notice);
    }

    @Override
    public EduTeachingNotice selectEduTeachingNoticeById(Long noticeId)
    {
        return noticeMapper.selectEduTeachingNoticeById(noticeId);
    }

    @Override
    public int insertEduTeachingNotice(EduTeachingNotice notice)
    {
        return noticeMapper.insertEduTeachingNotice(notice);
    }

    @Override
    public int updateEduTeachingNotice(EduTeachingNotice notice)
    {
        return noticeMapper.updateEduTeachingNotice(notice);
    }

    @Override
    public int deleteEduTeachingNoticeByIds(Long[] noticeIds)
    {
        return noticeMapper.deleteEduTeachingNoticeByIds(noticeIds);
    }

    @Override
    public int deleteEduTeachingNoticeById(Long noticeId)
    {
        return noticeMapper.deleteEduTeachingNoticeById(noticeId);
    }

    @Override
    public int publishNotice(EduTeachingNotice notice)
    {
        if (SecurityUtils.isAdmin())
        {
            notice.setTeacherId(null);
        }
        else
        {
            EduTeacher teacher = currentTeacher();
            if (notice.getOpenCourseId() == null)
            {
                throw new ServiceException("教师发布课程通知必须选择课程");
            }
            EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(notice.getOpenCourseId());
            if (openCourse == null || !teacher.getTeacherId().equals(openCourse.getTeacherId()))
            {
                throw new ServiceException("教师只能发布本人课程通知");
            }
            notice.setTeacherId(teacher.getTeacherId());
        }
        notice.setStatus("0");
        notice.setCreateBy(SecurityUtils.getUsername());
        return noticeMapper.insertEduTeachingNotice(notice);
    }

    @Override
    public int revokeNotice(Long noticeId)
    {
        EduTeachingNotice notice = noticeMapper.selectEduTeachingNoticeById(noticeId);
        if (notice == null)
        {
            throw new ServiceException("通知不存在");
        }
        if (!SecurityUtils.isAdmin())
        {
            EduTeacher teacher = currentTeacher();
            if (notice.getTeacherId() == null || !notice.getTeacherId().equals(teacher.getTeacherId()))
            {
                throw new ServiceException("只能撤回自己发布的通知");
            }
        }
        notice.setStatus("1");
        notice.setUpdateBy(SecurityUtils.getUsername());
        return noticeMapper.updateEduTeachingNotice(notice);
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
