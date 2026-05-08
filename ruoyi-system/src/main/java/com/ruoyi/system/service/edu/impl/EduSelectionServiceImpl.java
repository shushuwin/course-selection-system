package com.ruoyi.system.service.edu.impl;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.constant.EduConstants;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.PageUtils;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.system.domain.edu.EduGrade;
import com.ruoyi.system.domain.edu.EduOpenCourse;
import com.ruoyi.system.domain.edu.EduSelection;
import com.ruoyi.system.domain.edu.EduStudent;
import com.ruoyi.system.domain.edu.EduTeacher;
import com.ruoyi.system.domain.edu.EduTerm;
import com.ruoyi.system.mapper.edu.EduGradeMapper;
import com.ruoyi.system.mapper.edu.EduOpenCourseMapper;
import com.ruoyi.system.mapper.edu.EduSelectionMapper;
import com.ruoyi.system.mapper.edu.EduStudentMapper;
import com.ruoyi.system.mapper.edu.EduTeacherMapper;
import com.ruoyi.system.mapper.edu.EduTermMapper;
import com.ruoyi.system.service.edu.IEduSelectionService;

/** 选课记录Service业务层处理 */
@Service
public class EduSelectionServiceImpl implements IEduSelectionService
{
    private static final Logger log = LoggerFactory.getLogger(EduSelectionServiceImpl.class);

    @Autowired
    protected EduSelectionMapper selectionMapper;
    @Autowired
    private EduStudentMapper studentMapper;
    @Autowired
    private EduTermMapper termMapper;
    @Autowired
    private EduOpenCourseMapper openCourseMapper;
    @Autowired
    private EduGradeMapper gradeMapper;
    @Autowired
    private EduTeacherMapper teacherMapper;

    @Override
    public List<EduSelection> selectEduSelectionList(EduSelection selection)
    {
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("student"))
        {
            selection.setStudentId(currentStudent().getStudentId());
        }
        if (!SecurityUtils.isAdmin() && SecurityUtils.hasRole("teacher"))
        {
            EduTeacher teacher = teacherMapper.selectEduTeacherByUserId(SecurityUtils.getUserId());
            if (teacher == null)
            {
                throw new ServiceException("当前用户未绑定教师档案");
            }
            selection.getParams().put("teacherId", teacher.getTeacherId());
        }
        return selectionMapper.selectEduSelectionList(selection);
    }

    @Override
    public EduSelection selectEduSelectionById(Long selectionId)
    {
        return selectionMapper.selectEduSelectionById(selectionId);
    }

    @Override
    public int insertEduSelection(EduSelection selection)
    {
        return selectionMapper.insertEduSelection(selection);
    }

    @Override
    public int updateEduSelection(EduSelection selection)
    {
        return selectionMapper.updateEduSelection(selection);
    }

    @Override
    public int deleteEduSelectionByIds(Long[] selectionIds)
    {
        return selectionMapper.deleteEduSelectionByIds(selectionIds);
    }

    @Override
    public int deleteEduSelectionById(Long selectionId)
    {
        return selectionMapper.deleteEduSelectionById(selectionId);
    }

    @Override
    public List<EduOpenCourse> selectAvailableOpenCourseList(EduOpenCourse openCourse)
    {
        // 如果没有指定学期，使用当前学期（不要求选课窗口开放）
        if (openCourse.getTermId() == null)
        {
            PageUtils.clearPage();
            EduTerm term = termMapper.selectCurrentTerm();
            if (term != null)
            {
                openCourse.setTermId(term.getTermId());
            }
            PageUtils.startPage();
        }
        return openCourseMapper.selectAvailableOpenCourseList(openCourse);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int selectCourse(Long openCourseId)
    {
        EduStudent student = currentStudent();
        log.info("学生 {} 开始选课，课程ID：{}", student.getStudentName(), openCourseId);

        try
        {
            EduTerm term = currentOpenTerm();
            EduOpenCourse openCourse = openCourseMapper.selectEduOpenCourseById(openCourseId);
            if (openCourse == null || !EduConstants.STATUS_NORMAL.equals(openCourse.getStatus()))
            {
                throw new ServiceException("开课计划不存在或未开放");
            }
            if (!term.getTermId().equals(openCourse.getTermId()))
            {
                throw new ServiceException("只能选择当前开放学期课程");
            }
            // 检查容量信息完整性
            if (openCourse.getSelectedCount() == null || openCourse.getCapacity() == null)
            {
                throw new ServiceException("课程容量信息不完整");
            }
            if (openCourse.getSelectedCount() >= openCourse.getCapacity())
            {
                throw new ServiceException("课程容量已满");
            }
            if (selectionMapper.selectActiveSelectionByStudentCourseTerm(student.getStudentId(), openCourse.getCourseId(), term.getTermId()) != null)
            {
                throw new ServiceException("同一学期不能重复选择同一门课程");
            }

            // 检查是否存在已退课记录，如果存在则复用
            EduSelection existingSelection = selectionMapper.selectSelectionByStudentCourseTerm(
                student.getStudentId(), openCourse.getCourseId(), term.getTermId());

            if (existingSelection != null && EduConstants.SELECTION_STATUS_DROPPED.equals(existingSelection.getStatus()))
            {
                // 复用已退课记录
                existingSelection.setOpenCourseId(openCourse.getOpenCourseId());
                existingSelection.setSelectTime(new Date());
                existingSelection.setStatus(EduConstants.SELECTION_STATUS_ACTIVE);
                existingSelection.setUpdateBy(SecurityUtils.getUsername());
                int result = selectionMapper.updateEduSelection(existingSelection);
                log.info("学生 {} 重新选课成功（复用记录），选课记录ID：{}", student.getStudentName(), existingSelection.getSelectionId());
                return result;
            }

            List<String> selectedTimeSlots = selectionMapper.selectSelectedTimeSlots(student.getStudentId(), term.getTermId());
            if (selectedTimeSlots.contains(openCourse.getTimeSlot()))
            {
                throw new ServiceException("课程时间段冲突");
            }
            BigDecimal selectedCredits = selectionMapper.selectSelectedCredits(student.getStudentId(), term.getTermId());
            // 修复空指针问题
            if (selectedCredits == null)
            {
                selectedCredits = BigDecimal.ZERO;
            }
            BigDecimal courseCredit = openCourse.getCredit() == null ? BigDecimal.ZERO : openCourse.getCredit();
            BigDecimal maxCredit = student.getMaxCredit() == null ? new BigDecimal("30") : student.getMaxCredit();
            if (selectedCredits.add(courseCredit).compareTo(maxCredit) > 0)
            {
                throw new ServiceException("超过本学期最大学分上限");
            }
            EduSelection selection = new EduSelection();
            selection.setStudentId(student.getStudentId());
            selection.setOpenCourseId(openCourse.getOpenCourseId());
            selection.setCourseId(openCourse.getCourseId());
            selection.setTermId(term.getTermId());
            selection.setSelectTime(new Date());
            selection.setStatus(EduConstants.SELECTION_STATUS_ACTIVE);
            selection.setCreateBy(SecurityUtils.getUsername());
            int result = selectionMapper.insertEduSelection(selection);
            log.info("学生 {} 选课成功，选课记录ID：{}", student.getStudentName(), selection.getSelectionId());
            return result;
        }
        catch (ServiceException e)
        {
            log.warn("学生 {} 选课失败：{}", student.getStudentName(), e.getMessage());
            throw e;
        }
        catch (Exception e)
        {
            log.error("学生 {} 选课异常", student.getStudentName(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int dropSelection(Long selectionId)
    {
        EduStudent student = currentStudent();
        log.info("学生 {} 开始退课，选课记录ID：{}", student.getStudentName(), selectionId);

        try
        {
            EduTerm term = currentOpenTerm();
            EduSelection selection = selectionMapper.selectEduSelectionById(selectionId);
            if (selection == null || !EduConstants.SELECTION_STATUS_ACTIVE.equals(selection.getStatus()))
            {
                throw new ServiceException("选课记录不存在或已退课");
            }
            if (!student.getStudentId().equals(selection.getStudentId()))
            {
                throw new ServiceException("只能退选自己的课程");
            }
            if (!term.getTermId().equals(selection.getTermId()))
            {
                throw new ServiceException("只能在当前选课窗口退课");
            }
            EduGrade grade = gradeMapper.selectEduGradeBySelectionId(selectionId);
            if (grade != null && EduConstants.GRADE_SUBMITTED.equals(grade.getIsSubmitted()))
            {
                throw new ServiceException("成绩已提交，不能退课");
            }
            selection.setUpdateBy(SecurityUtils.getUsername());
            int result = selectionMapper.dropSelection(selection);
            log.info("学生 {} 退课成功", student.getStudentName());
            return result;
        }
        catch (ServiceException e)
        {
            log.warn("学生 {} 退课失败：{}", student.getStudentName(), e.getMessage());
            throw e;
        }
        catch (Exception e)
        {
            log.error("学生 {} 退课异常", student.getStudentName(), e);
            throw e;
        }
    }

    private EduStudent currentStudent()
    {
        EduStudent student = studentMapper.selectEduStudentByUserId(SecurityUtils.getUserId());
        if (student == null)
        {
            throw new ServiceException("当前用户未绑定学生档案");
        }
        return student;
    }

    private EduTerm currentOpenTerm()
    {
        EduTerm term = termMapper.selectCurrentTerm();
        if (term == null || !EduConstants.SELECTION_OPEN.equals(term.getSelectionOpen()))
        {
            throw new ServiceException("当前没有开放的选课学期");
        }
        return term;
    }
}
