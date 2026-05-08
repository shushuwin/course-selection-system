package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduSelection;

/** 选课记录Mapper接口 */
public interface EduSelectionMapper
{
    public List<EduSelection> selectEduSelectionList(EduSelection selection);

    public EduSelection selectEduSelectionById(Long selectionId);

    public int insertEduSelection(EduSelection selection);

    public int updateEduSelection(EduSelection selection);

    public int deleteEduSelectionById(Long selectionId);

    public int deleteEduSelectionByIds(Long[] selectionIds);

    public EduSelection selectActiveSelectionByStudentCourseTerm(@Param("studentId") Long studentId, @Param("courseId") Long courseId, @Param("termId") Long termId);

    public EduSelection selectSelectionByStudentCourseTerm(@Param("studentId") Long studentId, @Param("courseId") Long courseId, @Param("termId") Long termId);

    public List<String> selectSelectedTimeSlots(@Param("studentId") Long studentId, @Param("termId") Long termId);

    public java.math.BigDecimal selectSelectedCredits(@Param("studentId") Long studentId, @Param("termId") Long termId);

    public int dropSelection(EduSelection selection);

    public int countByStudentIds(Long[] studentIds);

}
