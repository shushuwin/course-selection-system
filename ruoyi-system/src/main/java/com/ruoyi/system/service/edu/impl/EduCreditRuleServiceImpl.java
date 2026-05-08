package com.ruoyi.system.service.edu.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.system.mapper.edu.EduCreditRuleMapper;
import com.ruoyi.system.domain.edu.EduCreditRule;
import com.ruoyi.system.service.edu.IEduCreditRuleService;

/** 学分规则Service业务层处理 */
@Service
public class EduCreditRuleServiceImpl implements IEduCreditRuleService
{
    @Autowired
    protected EduCreditRuleMapper creditRuleMapper;

    @Override
    public List<EduCreditRule> selectEduCreditRuleList(EduCreditRule creditRule)
    {
        return creditRuleMapper.selectEduCreditRuleList(creditRule);
    }

    @Override
    public EduCreditRule selectEduCreditRuleById(Long ruleId)
    {
        return creditRuleMapper.selectEduCreditRuleById(ruleId);
    }

    @Override
    public int insertEduCreditRule(EduCreditRule creditRule)
    {
        return creditRuleMapper.insertEduCreditRule(creditRule);
    }

    @Override
    public int updateEduCreditRule(EduCreditRule creditRule)
    {
        return creditRuleMapper.updateEduCreditRule(creditRule);
    }

    @Override
    public int deleteEduCreditRuleByIds(Long[] ruleIds)
    {
        return creditRuleMapper.deleteEduCreditRuleByIds(ruleIds);
    }

    @Override
    public int deleteEduCreditRuleById(Long ruleId)
    {
        return creditRuleMapper.deleteEduCreditRuleById(ruleId);
    }
}
