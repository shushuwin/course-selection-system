package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.constant.EduConstants;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.system.mapper.edu.EduOpenCourseMapper;
import com.ruoyi.system.domain.edu.EduOpenCourse;
import com.ruoyi.system.domain.edu.EduTeacher;
import com.ruoyi.system.mapper.edu.EduCourseMapper;
import com.ruoyi.system.mapper.edu.EduTeacherMapper;
import com.ruoyi.system.mapper.edu.EduTermMapper;
import com.ruoyi.system.service.edu.IEduOpenCourseService;

/** 开课计划Service业务层处理 */
@Service
public class EduOpenCourseServiceImpl implements IEduOpenCourseService
{
    private static final Logger log = LoggerFactory.getLogger(EduOpenCourseServiceImpl.class);

    @Autowired
    protected EduOpenCourseMapper openCourseMapper;
    @Autowired
    private EduTeacherMapper teacherMapper;
    @Autowired
    private EduTermMapper termMapper;
    @Autowired
    private EduCourseMapper courseMapper;

    @Override
    public List<EduOpenCourse> selectEduOpenCourseList(EduOpenCourse openCourse)
    {
        if (!isAdminUser() && SecurityUtils.hasRole("teacher"))
        {
            openCourse.setTeacherId(currentTeacher().getTeacherId());
        }
        return openCourseMapper.selectEduOpenCourseList(openCourse);
    }

    @Override
    public EduOpenCourse selectEduOpenCourseById(Long openCourseId)
    {
        EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(openCourseId);

        // 教师角色只能查看自己的开课详情
        if (!isAdminUser() && SecurityUtils.hasRole("teacher"))
        {
            if (openCourse != null && !currentTeacher().getTeacherId().equals(openCourse.getTeacherId()))
            {
                throw new ServiceException("无权查看其他教师的开课详情");
            }
        }

        return openCourse;
    }

    @Override
    public int insertEduOpenCourse(EduOpenCourse openCourse)
    {
        log.info("新增开课计划");
        normalizeOpenCourse(openCourse);
        return openCourseMapper.insertEduOpenCourse(openCourse);
    }

    @Override
    public int updateEduOpenCourse(EduOpenCourse openCourse)
    {
        log.info("更新开课计划：{}", openCourse.getOpenCourseId());
        normalizeOpenCourse(openCourse);
        return openCourseMapper.updateEduOpenCourse(openCourse);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduOpenCourseByIds(Long[] openCourseIds)
    {
        int referenceCount = openCourseMapper.countReferencedByOpenCourseIds(openCourseIds);
        if (referenceCount > 0)
        {
            log.warn("尝试删除有关联业务数据的开课记录，开课ID：{}", (Object) openCourseIds);
            throw new ServiceException("开课记录已有选课、成绩、通知或调课申诉数据，不能删除");
        }
        log.info("批量删除开课记录，数量：{}", openCourseIds.length);
        return openCourseMapper.deleteEduOpenCourseByIds(openCourseIds);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduOpenCourseById(Long openCourseId)
    {
        return deleteEduOpenCourseByIds(new Long[]{openCourseId});
    }

    private void normalizeOpenCourse(EduOpenCourse openCourse)
    {
        if (openCourse.getTermId() == null)
        {
            throw new ServiceException("请选择学期");
        }
        if (openCourse.getCourseId() == null)
        {
            throw new ServiceException("请选择课程");
        }
        if (openCourse.getTeacherId() == null)
        {
            throw new ServiceException("请选择教师");
        }
        if (termMapper.selectEduTermById(openCourse.getTermId()) == null)
        {
            throw new ServiceException("学期不存在，请从学期列表中选择");
        }
        if (courseMapper.selectEduCourseById(openCourse.getCourseId()) == null)
        {
            throw new ServiceException("课程不存在，请从课程列表中选择");
        }
        EduTeacher teacher = resolveTeacher(openCourse.getTeacherId());
        if (teacher == null)
        {
            throw new ServiceException("教师不存在，请从教师列表中选择教师，不要手工填写工号或用户ID");
        }
        openCourse.setTeacherId(teacher.getTeacherId());

        // 校验容量必须为正数
        if (openCourse.getCapacity() == null || openCourse.getCapacity() <= 0)
        {
            throw new ServiceException("课程容量必须为正数");
        }

        // 检查时间冲突
        EduOpenCourse conflict = openCourseMapper.selectConflict(
            openCourse.getTermId(),
            openCourse.getTimeSlot(),
            openCourse.getClassroom(),
            openCourse.getTeacherId(),
            openCourse.getOpenCourseId()
        );
        if (conflict != null)
        {
            if (conflict.getClassroom().equals(openCourse.getClassroom()))
            {
                log.warn("教室时间冲突：教室 {} 在时间段 {} 已有课程", openCourse.getClassroom(), openCourse.getTimeSlot());
                throw new ServiceException("教室 " + openCourse.getClassroom() + " 在该时间段已有课程");
            }
            else
            {
                log.warn("教师时间冲突：教师 {} 在时间段 {} 已有课程", teacher.getTeacherName(), openCourse.getTimeSlot());
                throw new ServiceException("教师在该时间段已有课程");
            }
        }

        if (openCourse.getSelectedCount() == null)
        {
            openCourse.setSelectedCount(0);
        }
        if (openCourse.getStatus() == null || openCourse.getStatus().isEmpty())
        {
            openCourse.setStatus(EduConstants.STATUS_NORMAL);
        }
    }

    private EduTeacher resolveTeacher(Long inputTeacherId)
    {
        EduTeacher teacher = teacherMapper.selectEduTeacherById(inputTeacherId);
        if (teacher != null)
        {
            return teacher;
        }
        teacher = teacherMapper.selectEduTeacherByUserId(inputTeacherId);
        if (teacher != null)
        {
            return teacher;
        }
        String teacherNo = String.valueOf(inputTeacherId);
        teacher = teacherMapper.selectEduTeacherByTeacherNo(teacherNo);
        if (teacher != null)
        {
            return teacher;
        }
        return teacherMapper.selectEduTeacherByTeacherNo(String.format("%04d", inputTeacherId));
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

    private boolean isAdminUser()
    {
        return SecurityUtils.isAdmin() || SecurityUtils.hasRole("admin") || SecurityUtils.hasRole("edu_admin");
    }
}
