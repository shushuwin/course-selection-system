package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduOpenCourse;

/** 开课计划Service接口 */
public interface IEduOpenCourseService
{
    public List<EduOpenCourse> selectEduOpenCourseList(EduOpenCourse openCourse);

    public EduOpenCourse selectEduOpenCourseById(Long openCourseId);

    public int insertEduOpenCourse(EduOpenCourse openCourse);

    public int updateEduOpenCourse(EduOpenCourse openCourse);

    public int deleteEduOpenCourseByIds(Long[] openCourseIds);

    public int deleteEduOpenCourseById(Long openCourseId);

}
