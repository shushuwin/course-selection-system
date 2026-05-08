package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.system.mapper.edu.EduCourseMapper;
import com.ruoyi.system.mapper.edu.EduOpenCourseMapper;
import com.ruoyi.system.domain.edu.EduCourse;
import com.ruoyi.system.service.edu.IEduCourseService;

/** 课程Service业务层处理 */
@Service
public class EduCourseServiceImpl implements IEduCourseService
{
    private static final Logger log = LoggerFactory.getLogger(EduCourseServiceImpl.class);

    @Autowired
    protected EduCourseMapper courseMapper;

    @Autowired
    private EduOpenCourseMapper openCourseMapper;

    @Override
    public List<EduCourse> selectEduCourseList(EduCourse course)
    {
        return courseMapper.selectEduCourseList(course);
    }

    @Override
    public EduCourse selectEduCourseById(Long courseId)
    {
        return courseMapper.selectEduCourseById(courseId);
    }

    @Override
    public int insertEduCourse(EduCourse course)
    {
        log.info("新增课程：{}", course.getCourseName());
        validateCourse(course);
        return courseMapper.insertEduCourse(course);
    }

    @Override
    public int updateEduCourse(EduCourse course)
    {
        log.info("更新课程信息：{}", course.getCourseId());
        validateCourse(course);
        return courseMapper.updateEduCourse(course);
    }

    /**
     * 校验课程信息
     */
    private void validateCourse(EduCourse course)
    {
        if (course.getCredit() != null && course.getCredit().doubleValue() <= 0)
        {
            throw new ServiceException("课程学分必须大于0");
        }
        if (course.getCreditHours() != null && course.getCreditHours() <= 0)
        {
            throw new ServiceException("课程学时必须大于0");
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduCourseByIds(Long[] courseIds)
    {
        // 检查是否有关联的开课记录
        int openCourseCount = openCourseMapper.countByCourseIds(courseIds);
        if (openCourseCount > 0)
        {
            log.warn("尝试删除有开课记录的课程，课程ID：{}", (Object) courseIds);
            throw new ServiceException("课程有开课记录，不能删除");
        }
        log.info("批量删除课程，数量：{}", courseIds.length);
        return courseMapper.deleteEduCourseByIds(courseIds);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduCourseById(Long courseId)
    {
        return deleteEduCourseByIds(new Long[]{courseId});
    }
}
