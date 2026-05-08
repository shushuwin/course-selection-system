package com.ruoyi.system.domain.edu;

import java.math.BigDecimal;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 学生对象 */
public class EduStudent extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long studentId;

    @Excel(name = "学号")
    private String studentNo;

    @Excel(name = "用户ID")
    private Long userId;

    @Excel(name = "学生姓名")
    private String studentName;

    @Excel(name = "性别")
    private String sex;

    @Excel(name = "院系")
    private Long deptId;

    @Excel(name = "专业")
    private String major;

    @Excel(name = "年级")
    private Integer gradeYear;

    @Excel(name = "最大学分")
    private BigDecimal maxCredit;

    @Excel(name = "状态")
    private String status;

    public Long getStudentId()
    {
        return studentId;
    }

    public void setStudentId(Long studentId)
    {
        this.studentId = studentId;
    }

    public String getStudentNo()
    {
        return studentNo;
    }

    public void setStudentNo(String studentNo)
    {
        this.studentNo = studentNo;
    }

    public Long getUserId()
    {
        return userId;
    }

    public void setUserId(Long userId)
    {
        this.userId = userId;
    }

    public String getStudentName()
    {
        return studentName;
    }

    public void setStudentName(String studentName)
    {
        this.studentName = studentName;
    }

    public String getSex()
    {
        return sex;
    }

    public void setSex(String sex)
    {
        this.sex = sex;
    }

    public Long getDeptId()
    {
        return deptId;
    }

    public void setDeptId(Long deptId)
    {
        this.deptId = deptId;
    }

    public String getMajor()
    {
        return major;
    }

    public void setMajor(String major)
    {
        this.major = major;
    }

    public Integer getGradeYear()
    {
        return gradeYear;
    }

    public void setGradeYear(Integer gradeYear)
    {
        this.gradeYear = gradeYear;
    }

    public BigDecimal getMaxCredit()
    {
        return maxCredit;
    }

    public void setMaxCredit(BigDecimal maxCredit)
    {
        this.maxCredit = maxCredit;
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
