package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduOpenCourse;

/** 开课计划Mapper接口 */
public interface EduOpenCourseMapper
{
    public List<EduOpenCourse> selectEduOpenCourseList(EduOpenCourse openCourse);

    public EduOpenCourse selectEduOpenCourseById(Long openCourseId);

    public EduOpenCourse selectEduOpenCourseByIdForUpdate(Long openCourseId);

    public int insertEduOpenCourse(EduOpenCourse openCourse);

    public int updateEduOpenCourse(EduOpenCourse openCourse);

    public int deleteEduOpenCourseById(Long openCourseId);

    public int deleteEduOpenCourseByIds(Long[] openCourseIds);

    public int countReferencedByOpenCourseIds(Long[] openCourseIds);

    public List<EduOpenCourse> selectAvailableOpenCourseList(EduOpenCourse openCourse);

    public int countConflict(@Param("termId") Long termId, @Param("classroom") String classroom, @Param("teacherId") Long teacherId, @Param("timeSlot") String timeSlot, @Param("excludeId") Long excludeId);

    public int countByTeacherIds(Long[] teacherIds);

    public int countByCourseIds(Long[] courseIds);

    public EduOpenCourse selectConflict(@Param("termId") Long termId, @Param("timeSlot") String timeSlot, @Param("classroom") String classroom, @Param("teacherId") Long teacherId, @Param("excludeId") Long excludeId);

}
