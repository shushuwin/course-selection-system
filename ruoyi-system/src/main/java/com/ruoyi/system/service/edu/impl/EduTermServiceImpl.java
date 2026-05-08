package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.system.mapper.edu.EduTermMapper;
import com.ruoyi.system.domain.edu.EduTerm;
import com.ruoyi.system.service.edu.IEduTermService;

/** 学期Service业务层处理 */
@Service
public class EduTermServiceImpl implements IEduTermService
{
    private static final Logger log = LoggerFactory.getLogger(EduTermServiceImpl.class);

    @Autowired
    protected EduTermMapper termMapper;

    @Override
    public List<EduTerm> selectEduTermList(EduTerm term)
    {
        return termMapper.selectEduTermList(term);
    }

    @Override
    public EduTerm selectEduTermById(Long termId)
    {
        return termMapper.selectEduTermById(termId);
    }

    @Override
    public int insertEduTerm(EduTerm term)
    {
        log.info("新增学期：{}", term.getTermName());
        validateTerm(term, null);
        return termMapper.insertEduTerm(term);
    }

    @Override
    public int updateEduTerm(EduTerm term)
    {
        log.info("更新学期信息：{}", term.getTermId());
        validateTerm(term, term.getTermId());
        return termMapper.updateEduTerm(term);
    }

    /**
     * 校验学期信息
     */
    private void validateTerm(EduTerm term, Long excludeTermId)
    {
        // 校验日期区间
        if (term.getStartDate() != null && term.getEndDate() != null)
        {
            if (term.getEndDate().before(term.getStartDate()))
            {
                throw new ServiceException("学期结束日期不能早于开始日期");
            }
        }

        // 校验当前学期唯一性
        if ("1".equals(term.getIsCurrent()))
        {
            int currentTermCount = termMapper.countCurrentTerms(excludeTermId);
            if (currentTermCount > 0)
            {
                throw new ServiceException("已存在当前学期，不能设置多个当前学期");
            }
        }
    }

    @Override
    public int deleteEduTermByIds(Long[] termIds)
    {
        return termMapper.deleteEduTermByIds(termIds);
    }

    @Override
    public int deleteEduTermById(Long termId)
    {
        return termMapper.deleteEduTermById(termId);
    }
}
