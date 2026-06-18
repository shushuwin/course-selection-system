package com.ruoyi.system.service.edu;

import java.util.List;
import java.util.Map;
import com.ruoyi.system.domain.edu.EduGrade;

/** 成绩Service接口 */
public interface IEduGradeService
{
    public List<EduGrade> selectEduGradeList(EduGrade grade);

    public EduGrade selectEduGradeById(Long gradeId);

    public int insertEduGrade(EduGrade grade);

    public int updateEduGrade(EduGrade grade);

    public int deleteEduGradeByIds(Long[] gradeIds);

    public int deleteEduGradeById(Long gradeId);

    public int inputGrade(EduGrade grade);

    public int submitByOpenCourseId(Long openCourseId);

    public int revokeGrade(Long gradeId);

    public List<Map<String, Object>> studentTranscript(Long studentId, Long termId);

    public Map<String, Object> studentCreditSummary(Long studentId, Long termId);

    public List<Map<String, Object>> courseGradeDistribution(Long openCourseId);

    public Map<String, Object> statisticsSummary();
}
