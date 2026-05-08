package com.ruoyi.system.domain.edu;

import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/** 教学通知对象 */
public class EduTeachingNotice extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @Excel(name = "主键")
    private Long noticeId;

    @Excel(name = "开课ID")
    private Long openCourseId;

    @Excel(name = "教师ID")
    private Long teacherId;

    @Excel(name = "标题")
    private String title;

    @Excel(name = "内容")
    private String content;

    @Excel(name = "状态")
    private String status;

    @Excel(name = "课程")
    private String courseName;

    @Excel(name = "教师")
    private String teacherName;

    public Long getNoticeId()
    {
        return noticeId;
    }

    public void setNoticeId(Long noticeId)
    {
        this.noticeId = noticeId;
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

    public String getTitle()
    {
        return title;
    }

    public void setTitle(String title)
    {
        this.title = title;
    }

    public String getContent()
    {
        return content;
    }

    public void setContent(String content)
    {
        this.content = content;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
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

}
