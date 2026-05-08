package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduCreditRule;

/** 学分规则Service接口 */
public interface IEduCreditRuleService
{
    public List<EduCreditRule> selectEduCreditRuleList(EduCreditRule creditRule);

    public EduCreditRule selectEduCreditRuleById(Long ruleId);

    public int insertEduCreditRule(EduCreditRule creditRule);

    public int updateEduCreditRule(EduCreditRule creditRule);

    public int deleteEduCreditRuleByIds(Long[] ruleIds);

    public int deleteEduCreditRuleById(Long ruleId);

}
