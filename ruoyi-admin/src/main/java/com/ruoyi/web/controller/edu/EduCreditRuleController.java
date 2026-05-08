package com.ruoyi.web.controller.edu;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.system.domain.edu.EduCreditRule;
import com.ruoyi.system.service.edu.IEduCreditRuleService;

/** 学分规则Controller */
@RestController
@RequestMapping("/edu/creditRule")
public class EduCreditRuleController extends BaseController
{
    @Autowired
    private IEduCreditRuleService creditRuleService;

    @PreAuthorize("@ss.hasPermi('edu:credit:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduCreditRule creditRule)
    {
        startPage();
        List<EduCreditRule> list = creditRuleService.selectEduCreditRuleList(creditRule);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:credit:list')")
    @GetMapping(value = "/{ruleId}")
    public AjaxResult getInfo(@PathVariable Long ruleId)
    {
        return success(creditRuleService.selectEduCreditRuleById(ruleId));
    }

    @PreAuthorize("@ss.hasPermi('edu:credit:add')")
    @Log(title = "学分规则", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody EduCreditRule creditRule)
    {
        creditRule.setCreateBy(getUsername());
        return toAjax(creditRuleService.insertEduCreditRule(creditRule));
    }

    @PreAuthorize("@ss.hasPermi('edu:credit:edit')")
    @Log(title = "学分规则", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody EduCreditRule creditRule)
    {
        creditRule.setUpdateBy(getUsername());
        return toAjax(creditRuleService.updateEduCreditRule(creditRule));
    }

    @PreAuthorize("@ss.hasPermi('edu:credit:remove')")
    @Log(title = "学分规则", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ruleIds}")
    public AjaxResult remove(@PathVariable Long[] ruleIds)
    {
        return toAjax(creditRuleService.deleteEduCreditRuleByIds(ruleIds));
    }
}
