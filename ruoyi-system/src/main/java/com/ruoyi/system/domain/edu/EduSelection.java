package com.ruoyi.system.domain.edu;

import java.math.BigDecimal;
import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 选课记录对象 */
public class EduSelection extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long selectionId;

    @Excel(name = "学生ID")
    private Long studentId;

    @Excel(name = "开课ID")
    private Long openCourseId;

    @Excel(name = "课程ID")
    private Long courseId;

    @Excel(name = "学期ID")
    private Long termId;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "选课时间")
    private Date selectTime;

    @Excel(name = "状态")
    private String status;

    @Excel(name = "学号")
    private String studentNo;

    @Excel(name = "学生")
    private String studentName;

    @Excel(name = "学期")
    private String termName;

    @Excel(name = "课程")
    private String courseName;

    @Excel(name = "教师")
    private String teacherName;

    @Excel(name = "教室")
    private String classroom;

    @Excel(name = "上课时间")
    private String timeSlot;

    @Excel(name = "学分")
    private BigDecimal credit;

    @Excel(name = "成绩提交")
    private String isSubmitted;

    public Long getSelectionId()
    {
        return selectionId;
    }

    public void setSelectionId(Long selectionId)
    {
        this.selectionId = selectionId;
    }

    public Long getStudentId()
    {
        return studentId;
    }

    public void setStudentId(Long studentId)
    {
        this.studentId = studentId;
    }

    public Long getOpenCourseId()
    {
        return openCourseId;
    }

    public void setOpenCourseId(Long openCourseId)
    {
        this.openCourseId = openCourseId;
    }

    public Long getCourseId()
    {
        return courseId;
    }

    public void setCourseId(Long courseId)
    {
        this.courseId = courseId;
    }

    public Long getTermId()
    {
        return termId;
    }

    public void setTermId(Long termId)
    {
        this.termId = termId;
    }

    public Date getSelectTime()
    {
        return selectTime;
    }

    public void setSelectTime(Date selectTime)
    {
        this.selectTime = selectTime;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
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

    public String getTermName()
    {
        return termName;
    }

    public void setTermName(String termName)
    {
        this.termName = termName;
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

    public String getClassroom()
    {
        return classroom;
    }

    public void setClassroom(String classroom)
    {
        this.classroom = classroom;
    }

    public String getTimeSlot()
    {
        return timeSlot;
    }

    public void setTimeSlot(String timeSlot)
    {
        this.timeSlot = timeSlot;
    }

    public BigDecimal getCredit()
    {
        return credit;
    }

    public void setCredit(BigDecimal credit)
    {
        this.credit = credit;
    }

    public String getIsSubmitted()
    {
        return isSubmitted;
    }

    public void setIsSubmitted(String isSubmitted)
    {
        this.isSubmitted = isSubmitted;
    }

}
