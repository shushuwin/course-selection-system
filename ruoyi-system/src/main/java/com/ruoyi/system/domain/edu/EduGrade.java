package com.ruoyi.system.domain.edu;

import java.math.BigDecimal;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 成绩对象 */
public class EduGrade extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long gradeId;

    @Excel(name = "选课ID")
    private Long selectionId;

    @Excel(name = "平时分")
    private BigDecimal usualScore;

    @Excel(name = "期末分")
    private BigDecimal finalScore;

    @Excel(name = "总评")
    private BigDecimal totalScore;

    @Excel(name = "补考成绩")
    private BigDecimal makeupScore;

    @Excel(name = "有效成绩")
    private BigDecimal effectiveScore;

    @Excel(name = "等级")
    private String gradeLevel;

    @Excel(name = "绩点")
    private BigDecimal gradePoint;

    @Excel(name = "计分制")
    private String scoreType;

    @Excel(name = "成绩标记")
    private String gradeMark;

    @Excel(name = "提交状态")
    private String isSubmitted;

    @Excel(name = "学号")
    private String studentNo;

    @Excel(name = "学生")
    private String studentName;

    @Excel(name = "课程")
    private String courseName;

    @Excel(name = "教师")
    private String teacherName;

    @Excel(name = "开课ID")
    private Long openCourseId;

    @Excel(name = "学期ID")
    private Long termId;

    public Long getGradeId()
    {
        return gradeId;
    }

    public void setGradeId(Long gradeId)
    {
        this.gradeId = gradeId;
    }

    public Long getSelectionId()
    {
        return selectionId;
    }

    public void setSelectionId(Long selectionId)
    {
        this.selectionId = selectionId;
    }

    public BigDecimal getUsualScore()
    {
        return usualScore;
    }

    public void setUsualScore(BigDecimal usualScore)
    {
        this.usualScore = usualScore;
    }

    public BigDecimal getFinalScore()
    {
        return finalScore;
    }

    public void setFinalScore(BigDecimal finalScore)
    {
        this.finalScore = finalScore;
    }

    public BigDecimal getTotalScore()
    {
        return totalScore;
    }

    public void setTotalScore(BigDecimal totalScore)
    {
        this.totalScore = totalScore;
    }

    public BigDecimal getMakeupScore()
    {
        return makeupScore;
    }

    public void setMakeupScore(BigDecimal makeupScore)
    {
        this.makeupScore = makeupScore;
    }

    public BigDecimal getEffectiveScore()
    {
        return effectiveScore;
    }

    public void setEffectiveScore(BigDecimal effectiveScore)
    {
        this.effectiveScore = effectiveScore;
    }

    public String getGradeLevel()
    {
        return gradeLevel;
    }

    public void setGradeLevel(String gradeLevel)
    {
        this.gradeLevel = gradeLevel;
    }

    public BigDecimal getGradePoint()
    {
        return gradePoint;
    }

    public void setGradePoint(BigDecimal gradePoint)
    {
        this.gradePoint = gradePoint;
    }

    public String getScoreType()
    {
        return scoreType;
    }

    public void setScoreType(String scoreType)
    {
        this.scoreType = scoreType;
    }

    public String getGradeMark()
    {
        return gradeMark;
    }

    public void setGradeMark(String gradeMark)
    {
        this.gradeMark = gradeMark;
    }

    public String getIsSubmitted()
    {
        return isSubmitted;
    }

    public void setIsSubmitted(String isSubmitted)
    {
        this.isSubmitted = isSubmitted;
    }

    public String getStudentNo()
    {
        return studentNo;
    }

    public void setStudentNo(String studentNo)
    {
        this.studentNo = studentNo;
    }

    public String getStudentName()
    {
        return studentName;
    }

    public void setStudentName(String studentName)
    {
        this.studentName = studentName;
    }

    public String getCourseName()
    {
        return courseName;
    }

    public void setCourseName(String courseName)
    {
        this.courseName = courseName;
    }

    public String getTeacherName()
    {
        return teacherName;
    }

    public void setTeacherName(String teacherName)
    {
        this.teacherName = teacherName;
    }

    public Long getOpenCourseId()
    {
        return openCourseId;
    }

    public void setOpenCourseId(Long openCourseId)
    {
        this.openCourseId = openCourseId;
    }

    public Long getTermId()
    {
        return termId;
    }

    public void setTermId(Long termId)
    {
        this.termId = termId;
    }

}
