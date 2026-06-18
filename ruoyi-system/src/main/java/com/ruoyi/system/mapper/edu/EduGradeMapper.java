package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduGrade;

/** 成绩Mapper接口 */
public interface EduGradeMapper
{
    public List<EduGrade> selectEduGradeList(EduGrade grade);

    public EduGrade selectEduGradeById(Long gradeId);

    public int insertEduGrade(EduGrade grade);

    public int updateEduGrade(EduGrade grade);

    public int deleteEduGradeById(Long gradeId);

    public int deleteEduGradeByIds(Long[] gradeIds);

    public EduGrade selectEduGradeBySelectionId(Long selectionId);

    public int updateSubmitByOpenCourseId(@Param("openCourseId") Long openCourseId, @Param("isSubmitted") String isSubmitted, @Param("updateBy") String updateBy);

    public List<Map<String, Object>> callStudentTranscript(@Param("pStudentId") Long studentId, @Param("pTermId") Long termId);

    public List<Map<String, Object>> callCourseGradeDistribution(@Param("pOpenCourseId") Long openCourseId);

    public Map<String, Object> selectStudentInfo(@Param("studentId") Long studentId);

    public List<Map<String, Object>> selectStudentTranscriptDetail(@Param("studentId") Long studentId, @Param("termId") Long termId);

    public List<Map<String, Object>> selectCreditCompletion(@Param("studentId") Long studentId, @Param("termId") Long termId);

    public List<Map<String, Object>> selectStudentTermStats(@Param("studentId") Long studentId);

    public Map<String, Object> selectStudentStats(@Param("studentId") Long studentId);

    public Map<String, Object> selectAdminStats();

    public List<Map<String, Object>> selectAdminTermStats();

    public List<Map<String, Object>> selectAdminCourseTypeStats();

    public List<Map<String, Object>> selectTopOpenCourses();

    public List<Map<String, Object>> selectAppealStatusStats();

    public Map<String, Object> selectTeacherStats(@Param("teacherId") Long teacherId);

    public List<Map<String, Object>> selectTeacherCourseStats(@Param("teacherId") Long teacherId);

    public List<Map<String, Object>> selectTeacherAppealStats(@Param("teacherId") Long teacherId);

}
