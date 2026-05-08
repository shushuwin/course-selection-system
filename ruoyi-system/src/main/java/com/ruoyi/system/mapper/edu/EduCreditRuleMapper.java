package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduCreditRule;

/** 学分规则Mapper接口 */
public interface EduCreditRuleMapper
{
    public List<EduCreditRule> selectEduCreditRuleList(EduCreditRule creditRule);

    public EduCreditRule selectEduCreditRuleById(Long ruleId);

    public int insertEduCreditRule(EduCreditRule creditRule);

    public int updateEduCreditRule(EduCreditRule creditRule);

    public int deleteEduCreditRuleById(Long ruleId);

    public int deleteEduCreditRuleByIds(Long[] ruleIds);

}
