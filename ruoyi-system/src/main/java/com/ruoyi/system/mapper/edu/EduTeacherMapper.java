package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduTeacher;

/** 教师Mapper接口 */
public interface EduTeacherMapper
{
    public List<EduTeacher> selectEduTeacherList(EduTeacher teacher);

    public EduTeacher selectEduTeacherById(Long teacherId);

    public int insertEduTeacher(EduTeacher teacher);

    public int updateEduTeacher(EduTeacher teacher);

    public int deleteEduTeacherById(Long teacherId);

    public int deleteEduTeacherByIds(Long[] teacherIds);

    public EduTeacher selectEduTeacherByUserId(Long userId);

    public EduTeacher selectEduTeacherByTeacherNo(String teacherNo);

}
