package com.ruoyi.system.service.edu.impl;

import java.util.List;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.constant.EduConstants;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.system.domain.edu.EduGrade;
import com.ruoyi.system.domain.edu.EduOpenCourse;
import com.ruoyi.system.domain.edu.EduSelection;
import com.ruoyi.system.domain.edu.EduStudent;
import com.ruoyi.system.domain.edu.EduTeacher;
import com.ruoyi.system.mapper.edu.EduGradeMapper;
import com.ruoyi.system.mapper.edu.EduOpenCourseMapper;
import com.ruoyi.system.mapper.edu.EduSelectionMapper;
import com.ruoyi.system.mapper.edu.EduStudentMapper;
import com.ruoyi.system.mapper.edu.EduTeacherMapper;
import com.ruoyi.system.service.edu.IEduGradeService;

/** 成绩Service业务层处理 */
@Service
public class EduGradeServiceImpl implements IEduGradeService
{
    private static final Logger log = LoggerFactory.getLogger(EduGradeServiceImpl.class);

    @Autowired
    protected EduGradeMapper gradeMapper;
    @Autowired
    private EduSelectionMapper selectionMapper;
    @Autowired
    private EduOpenCourseMapper openCourseMapper;
    @Autowired
    private EduTeacherMapper teacherMapper;
    @Autowired
    private EduStudentMapper studentMapper;

    @Override
    public List<EduGrade> selectEduGradeList(EduGrade grade)
    {
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("teacher"))
        {
            EduTeacher teacher = teacherMapper.selectEduTeacherByUserId(SecurityUtils.getUserId());
            if (teacher == null)
            {
                throw new ServiceException("当前用户未绑定教师档案");
            }
            grade.getParams().put("teacherId", teacher.getTeacherId());
        }
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("student"))
        {
            EduStudent student = studentMapper.selectEduStudentByUserId(SecurityUtils.getUserId());
            if (student == null)
            {
                throw new ServiceException("当前用户未绑定学生档案");
            }
            grade.getParams().put("studentId", student.getStudentId());
        }
        return gradeMapper.selectEduGradeList(grade);
    }

    @Override
    public EduGrade selectEduGradeById(Long gradeId)
    {
        return gradeMapper.selectEduGradeById(gradeId);
    }

    @Override
    public int insertEduGrade(EduGrade grade)
    {
        return gradeMapper.insertEduGrade(grade);
    }

    @Override
    public int updateEduGrade(EduGrade grade)
    {
        return gradeMapper.updateEduGrade(grade);
    }

    @Override
    public int deleteEduGradeByIds(Long[] gradeIds)
    {
        return gradeMapper.deleteEduGradeByIds(gradeIds);
    }

    @Override
    public int deleteEduGradeById(Long gradeId)
    {
        return gradeMapper.deleteEduGradeById(gradeId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int inputGrade(EduGrade grade)
    {
        log.info("开始录入成绩，选课记录ID：{}", grade.getSelectionId());

        try
        {
            EduSelection selection = selectionMapper.selectEduSelectionById(grade.getSelectionId());
            if (selection == null || !EduConstants.SELECTION_STATUS_ACTIVE.equals(selection.getStatus()))
            {
                throw new ServiceException("有效选课记录不存在");
            }
            EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(selection.getOpenCourseId());
            checkTeacherOwns(openCourse);
            EduGrade old = gradeMapper.selectEduGradeBySelectionId(grade.getSelectionId());
            if (old != null && EduConstants.GRADE_SUBMITTED.equals(old.getIsSubmitted()) && !SecurityUtils.isAdmin())
            {
                throw new ServiceException("成绩已提交，普通教师不能修改");
            }
            checkScoreRange(grade);
            grade.setScoreType(openCourse.getScoreType());
            grade.setIsSubmitted(old == null ? EduConstants.GRADE_NOT_SUBMITTED : old.getIsSubmitted());
            grade.setUpdateBy(SecurityUtils.getUsername());
            int result;
            if (old == null)
            {
                grade.setCreateBy(SecurityUtils.getUsername());
                result = gradeMapper.insertEduGrade(grade);
                log.info("成绩录入成功，成绩ID：{}", grade.getGradeId());
            }
            else
            {
                grade.setGradeId(old.getGradeId());
                result = gradeMapper.updateEduGrade(grade);
                log.info("成绩更新成功，成绩ID：{}", grade.getGradeId());
            }
            return result;
        }
        catch (ServiceException e)
        {
            log.warn("成绩录入失败：{}", e.getMessage());
            throw e;
        }
        catch (Exception e)
        {
            log.error("成绩录入异常", e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int submitByOpenCourseId(Long openCourseId)
    {
        log.info("开始提交成绩，开课计划ID：{}", openCourseId);
        EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(openCourseId);
        checkTeacherOwns(openCourse);
        int result = gradeMapper.updateSubmitByOpenCourseId(openCourseId, EduConstants.GRADE_SUBMITTED, SecurityUtils.getUsername());
        log.info("成绩提交成功，影响记录数：{}", result);
        return result;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int revokeGrade(Long gradeId)
    {
        log.info("开始撤回成绩，成绩ID：{}", gradeId);
        EduGrade grade = gradeMapper.selectEduGradeById(gradeId);
        if (grade == null)
        {
            throw new ServiceException("成绩不存在");
        }
        // 允许管理员和课程教师撤回成绩
        if (!SecurityUtils.isAdmin())
        {
            EduSelection selection = selectionMapper.selectEduSelectionById(grade.getSelectionId());
            if (selection == null)
            {
                throw new ServiceException("选课记录不存在");
            }
            EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(selection.getOpenCourseId());
            EduTeacher teacher = teacherMapper.selectEduTeacherByUserId(SecurityUtils.getUserId());
            if (teacher == null || !teacher.getTeacherId().equals(openCourse.getTeacherId()))
            {
                throw new ServiceException("只能撤回本人课程的成绩");
            }
        }
        grade.setIsSubmitted(EduConstants.GRADE_NOT_SUBMITTED);
        grade.setUpdateBy(SecurityUtils.getUsername());
        int result = gradeMapper.updateEduGrade(grade);
        log.info("成绩撤回成功");
        return result;
    }

    @Override
    public List<Map<String, Object>> studentTranscript(Long studentId, Long termId)
    {
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("student"))
        {
            EduStudent student = studentMapper.selectEduStudentByUserId(SecurityUtils.getUserId());
            if (student == null)
            {
                throw new ServiceException("当前用户未绑定学生档案");
            }
            studentId = student.getStudentId();
        }
        return gradeMapper.callStudentTranscript(studentId, termId);
    }

    @Override
    public List<Map<String, Object>> courseGradeDistribution(Long openCourseId)
    {
        EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(openCourseId);
        checkTeacherOwns(openCourse);
        return gradeMapper.callCourseGradeDistribution(openCourseId);
    }

    private void checkTeacherOwns(EduOpenCourse openCourse)
    {
        if (openCourse == null)
        {
            throw new ServiceException("开课计划不存在");
        }
        if (SecurityUtils.isAdmin())
        {
            return;
        }
        EduTeacher teacher = teacherMapper.selectEduTeacherByUserId(SecurityUtils.getUserId());
        if (teacher == null || !teacher.getTeacherId().equals(openCourse.getTeacherId()))
        {
            throw new ServiceException("只能操作本人课程");
        }
    }

    private void checkScoreRange(EduGrade grade)
    {
        if ((grade.getUsualScore() != null && (grade.getUsualScore().doubleValue() < 0 || grade.getUsualScore().doubleValue() > 100))
                || (grade.getFinalScore() != null && (grade.getFinalScore().doubleValue() < 0 || grade.getFinalScore().doubleValue() > 100))
                || (grade.getMakeupScore() != null && (grade.getMakeupScore().doubleValue() < 0 || grade.getMakeupScore().doubleValue() > 100)))
        {
            throw new ServiceException("成绩必须在 0 到 100 之间");
        }
    }
}
