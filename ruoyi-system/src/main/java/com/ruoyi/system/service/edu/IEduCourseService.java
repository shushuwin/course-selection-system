package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduCourse;

/** 课程Service接口 */
public interface IEduCourseService
{
    public List<EduCourse> selectEduCourseList(EduCourse course);

    public EduCourse selectEduCourseById(Long courseId);

    public int insertEduCourse(EduCourse course);

    public int updateEduCourse(EduCourse course);

    public int deleteEduCourseByIds(Long[] courseIds);

    public int deleteEduCourseById(Long courseId);

}
