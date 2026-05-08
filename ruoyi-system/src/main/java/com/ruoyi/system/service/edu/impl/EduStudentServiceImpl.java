package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.system.mapper.edu.EduStudentMapper;
import com.ruoyi.system.mapper.edu.EduSelectionMapper;
import com.ruoyi.system.domain.edu.EduStudent;
import com.ruoyi.system.service.edu.IEduStudentService;

/** 学生Service业务层处理 */
@Service
public class EduStudentServiceImpl implements IEduStudentService
{
    private static final Logger log = LoggerFactory.getLogger(EduStudentServiceImpl.class);

    @Autowired
    protected EduStudentMapper studentMapper;

    @Autowired
    private EduSelectionMapper selectionMapper;

    @Override
    public List<EduStudent> selectEduStudentList(EduStudent student)
    {
        return studentMapper.selectEduStudentList(student);
    }

    @Override
    public EduStudent selectEduStudentById(Long studentId)
    {
        return studentMapper.selectEduStudentById(studentId);
    }

    @Override
    public int insertEduStudent(EduStudent student)
    {
        log.info("新增学生：{}", student.getStudentName());
        return studentMapper.insertEduStudent(student);
    }

    @Override
    public int updateEduStudent(EduStudent student)
    {
        log.info("更新学生信息：{}", student.getStudentId());
        return studentMapper.updateEduStudent(student);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduStudentByIds(Long[] studentIds)
    {
        // 检查是否有关联的选课记录
        int selectionCount = selectionMapper.countByStudentIds(studentIds);
        if (selectionCount > 0)
        {
            log.warn("尝试删除有选课记录的学生，学生ID：{}", (Object) studentIds);
            throw new ServiceException("学生有选课记录，不能删除");
        }
        log.info("批量删除学生，数量：{}", studentIds.length);
        return studentMapper.deleteEduStudentByIds(studentIds);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteEduStudentById(Long studentId)
    {
        return deleteEduStudentByIds(new Long[]{studentId});
    }
}
