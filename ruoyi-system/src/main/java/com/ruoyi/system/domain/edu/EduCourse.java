package com.ruoyi.system.domain.edu;

import java.math.BigDecimal;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 课程对象 */
public class EduCourse extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long courseId;

    @Excel(name = "课程号")
    private String courseCode;

    @Excel(name = "课程名称")
    private String courseName;

    @Excel(name = "学分")
    private BigDecimal credit;

    @Excel(name = "学时")
    private Integer creditHours;

    @Excel(name = "课程类型")
    private String courseType;

    @Excel(name = "计分制")
    private String scoreType;

    @Excel(name = "院系")
    private Long deptId;

    @Excel(name = "状态")
    private String status;

    public Long getCourseId()
    {
        return courseId;
    }

    public void setCourseId(Long courseId)
    {
        this.courseId = courseId;
    }

    public String getCourseCode()
    {
        return courseCode;
    }

    public void setCourseCode(String courseCode)
    {
        this.courseCode = courseCode;
    }

    public String getCourseName()
    {
        return courseName;
    }

    public void setCourseName(String courseName)
    {
        this.courseName = courseName;
    }

    public BigDecimal getCredit()
    {
        return credit;
    }

    public void setCredit(BigDecimal credit)
    {
        this.credit = credit;
    }

    public Integer getCreditHours()
    {
        return creditHours;
    }

    public void setCreditHours(Integer creditHours)
    {
        this.creditHours = creditHours;
    }

    public String getCourseType()
    {
        return courseType;
    }

    public void setCourseType(String courseType)
    {
        this.courseType = courseType;
    }

    public String getScoreType()
    {
        return scoreType;
    }

    public void setScoreType(String scoreType)
    {
        this.scoreType = scoreType;
    }

    public Long getDeptId()
    {
        return deptId;
    }

    public void setDeptId(Long deptId)
    {
        this.deptId = deptId;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

}
