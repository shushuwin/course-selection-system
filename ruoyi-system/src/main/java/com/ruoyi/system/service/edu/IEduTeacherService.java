package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduTeacher;

/** 教师Service接口 */
public interface IEduTeacherService
{
    public List<EduTeacher> selectEduTeacherList(EduTeacher teacher);

    public EduTeacher selectEduTeacherById(Long teacherId);

    public int insertEduTeacher(EduTeacher teacher);

    public int updateEduTeacher(EduTeacher teacher);

    public int deleteEduTeacherByIds(Long[] teacherIds);

    public int deleteEduTeacherById(Long teacherId);

}
