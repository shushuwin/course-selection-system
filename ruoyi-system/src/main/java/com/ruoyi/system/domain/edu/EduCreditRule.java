package com.ruoyi.system.domain.edu;

import java.math.BigDecimal;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 学分规则对象 */
public class EduCreditRule extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long ruleId;

    @Excel(name = "院系")
    private Long deptId;

    @Excel(name = "专业")
    private String major;

    @Excel(name = "课程类型")
    private String courseType;

    @Excel(name = "要求学分")
    private BigDecimal requiredCredit;

    public Long getRuleId()
    {
        return ruleId;
    }

    public void setRuleId(Long ruleId)
    {
        this.ruleId = ruleId;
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

    public String getCourseType()
    {
        return courseType;
    }

    public void setCourseType(String courseType)
    {
        this.courseType = courseType;
    }

    public BigDecimal getRequiredCredit()
    {
        return requiredCredit;
    }

    public void setRequiredCredit(BigDecimal requiredCredit)
    {
        this.requiredCredit = requiredCredit;
    }

}
