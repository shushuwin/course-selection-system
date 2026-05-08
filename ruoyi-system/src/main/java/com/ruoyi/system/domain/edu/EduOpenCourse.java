package com.ruoyi.system.domain.edu;

import java.math.BigDecimal;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 开课计划对象 */
public class EduOpenCourse extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long openCourseId;

    @Excel(name = "学期ID")
    private Long termId;

    @Excel(name = "课程ID")
    private Long courseId;

    @Excel(name = "教师ID")
    private Long teacherId;

    @Excel(name = "教室")
    private String classroom;

    @Excel(name = "上课时间")
    private String timeSlot;

    @Excel(name = "容量")
    private Integer capacity;

    @Excel(name = "已选人数")
    private Integer selectedCount;

    @Excel(name = "状态")
    private String status;

    @Excel(name = "学期")
    private String termName;

    @Excel(name = "课程")
    private String courseName;

    @Excel(name = "课程号")
    private String courseCode;

    @Excel(name = "教师")
    private String teacherName;

    @Excel(name = "教师工号")
    private String teacherNo;

    @Excel(name = "学分")
    private BigDecimal credit;

    @Excel(name = "计分制")
    private String scoreType;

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

    public Long getCourseId()
    {
        return courseId;
    }

    public void setCourseId(Long courseId)
    {
        this.courseId = courseId;
    }

    public Long getTeacherId()
    {
        return teacherId;
    }

    public void setTeacherId(Long teacherId)
    {
        this.teacherId = teacherId;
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

    public Integer getCapacity()
    {
        return capacity;
    }

    public void setCapacity(Integer capacity)
    {
        this.capacity = capacity;
    }

    public Integer getSelectedCount()
    {
        return selectedCount;
    }

    public void setSelectedCount(Integer selectedCount)
    {
        this.selectedCount = selectedCount;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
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

    public String getCourseCode()
    {
        return courseCode;
    }

    public void setCourseCode(String courseCode)
    {
        this.courseCode = courseCode;
    }

    public String getTeacherName()
    {
        return teacherName;
    }

    public void setTeacherName(String teacherName)
    {
        this.teacherName = teacherName;
    }

    public String getTeacherNo()
    {
        return teacherNo;
    }

    public void setTeacherNo(String teacherNo)
    {
        this.teacherNo = teacherNo;
    }

    public BigDecimal getCredit()
    {
        return credit;
    }

    public void setCredit(BigDecimal credit)
    {
        this.credit = credit;
    }

    public String getScoreType()
    {
        return scoreType;
    }

    public void setScoreType(String scoreType)
    {
        this.scoreType = scoreType;
    }

}
