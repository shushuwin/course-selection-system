package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduCourse;

/** 课程Mapper接口 */
public interface EduCourseMapper
{
    public List<EduCourse> selectEduCourseList(EduCourse course);

    public EduCourse selectEduCourseById(Long courseId);

    public int insertEduCourse(EduCourse course);

    public int updateEduCourse(EduCourse course);

    public int deleteEduCourseById(Long courseId);

    public int deleteEduCourseByIds(Long[] courseIds);

}
