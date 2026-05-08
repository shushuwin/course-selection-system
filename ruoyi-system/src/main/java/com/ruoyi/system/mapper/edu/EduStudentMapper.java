package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduStudent;

/** 学生Mapper接口 */
public interface EduStudentMapper
{
    public List<EduStudent> selectEduStudentList(EduStudent student);

    public EduStudent selectEduStudentById(Long studentId);

    public int insertEduStudent(EduStudent student);

    public int updateEduStudent(EduStudent student);

    public int deleteEduStudentById(Long studentId);

    public int deleteEduStudentByIds(Long[] studentIds);

    public EduStudent selectEduStudentByUserId(Long userId);

}
