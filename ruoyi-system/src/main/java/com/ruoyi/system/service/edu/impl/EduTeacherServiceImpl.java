package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.system.mapper.edu.EduTeacherMapper;
import com.ruoyi.system.mapper.edu.EduOpenCourseMapper;
import com.ruoyi.system.domain.edu.EduTeacher;
import com.ruoyi.system.service.edu.IEduTeacherService;

/** 教师Service业务层处理 */
@Service
public class EduTeacherServiceImpl implements IEduTeacherService
{
    private static final Logger log = LoggerFactory.getLogger(EduTeacherServiceImpl.class);

    @Autowired
    protected EduTeacherMapper teacherMapper;

    @Autowired
    private EduOpenCourseMapper openCourseMapper;

    @Override
    public List<EduTeacher> selectEduTeacherList(EduTeacher teacher)
    {
        return teacherMapper.selectEduTeacherList(teacher);
    }

    @Override
    public EduTeacher selectEduTeacherById(Long teacherId)
    {
        return teacherMapper.selectEduTeacherById(teacherId);
    }

    @Override
    public int insertEduTeacher(EduTeacher teacher)
    {
        log.info("新增教师：{}", teacher.getTeacherName());
        return teacherMapper.insertEduTeacher(teacher);
    }

    @Override
    public int updateEduTeacher(EduTeacher teacher)
    {
        log.info("更新教师信息：{}", teacher.getTeacherId());
        return teacherMapper.updateEduTeacher(teacher);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduTeacherByIds(Long[] teacherIds)
    {
        // 检查是否有关联的开课记录
        int openCourseCount = openCourseMapper.countByTeacherIds(teacherIds);
        if (openCourseCount > 0)
        {
            log.warn("尝试删除有开课记录的教师，教师ID：{}", (Object) teacherIds);
            throw new ServiceException("教师有开课记录，不能删除");
        }
        log.info("批量删除教师，数量：{}", teacherIds.length);
        return teacherMapper.deleteEduTeacherByIds(teacherIds);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduTeacherById(Long teacherId)
    {
        return deleteEduTeacherByIds(new Long[]{teacherId});
    }
}
