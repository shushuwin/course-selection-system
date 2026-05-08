package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduStudent;

/** 学生Service接口 */
public interface IEduStudentService
{
    public List<EduStudent> selectEduStudentList(EduStudent student);

    public EduStudent selectEduStudentById(Long studentId);

    public int insertEduStudent(EduStudent student);

    public int updateEduStudent(EduStudent student);

    public int deleteEduStudentByIds(Long[] studentIds);

    public int deleteEduStudentById(Long studentId);

}
