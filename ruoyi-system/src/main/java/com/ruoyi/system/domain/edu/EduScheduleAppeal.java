package com.ruoyi.system.domain.edu;

import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 课程时间申诉对象 */
public class EduScheduleAppeal extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long appealId;

    @Excel(name = "开课ID")
    private Long openCourseId;

    @Excel(name = "教师ID")
    private Long teacherId;

    @Excel(name = "申请时间")
    private String requestedTime;

    @Excel(name = "原因")
    private String reason;

    @Excel(name = "审核状态")
    private String auditStatus;

    @Excel(name = "审核意见")
    private String adminComment;

    @Excel(name = "处理人")
    private String processedBy;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "处理时间")
    private Date processedTime;

    @Excel(name = "课程")
    private String courseName;

    @Excel(name = "教师")
    private String teacherName;

    @Excel(name = "教室")
    private String classroom;

    @Excel(name = "原时间")
    private String timeSlot;

    public Long getAppealId()
    {
        return appealId;
    }

    public void setAppealId(Long appealId)
    {
        this.appealId = appealId;
    }

    public Long getOpenCourseId()
    {
        return openCourseId;
    }

    public void setOpenCourseId(Long openCourseId)
    {
        this.openCourseId = openCourseId;
    }

    public Long getTeacherId()
    {
        return teacherId;
    }

    public void setTeacherId(Long teacherId)
    {
        this.teacherId = teacherId;
    }

    public String getRequestedTime()
    {
        return requestedTime;
    }

    public void setRequestedTime(String requestedTime)
    {
        this.requestedTime = requestedTime;
    }

    public String getReason()
    {
        return reason;
    }

    public void setReason(String reason)
    {
        this.reason = reason;
    }

    public String getAuditStatus()
    {
        return auditStatus;
    }

    public void setAuditStatus(String auditStatus)
    {
        this.auditStatus = auditStatus;
    }

    public String getAdminComment()
    {
        return adminComment;
    }

    public void setAdminComment(String adminComment)
    {
        this.adminComment = adminComment;
    }

    public String getProcessedBy()
    {
        return processedBy;
    }

    public void setProcessedBy(String processedBy)
    {
        this.processedBy = processedBy;
    }

    public Date getProcessedTime()
    {
        return processedTime;
    }

    public void setProcessedTime(Date processedTime)
    {
        this.processedTime = processedTime;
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

}
