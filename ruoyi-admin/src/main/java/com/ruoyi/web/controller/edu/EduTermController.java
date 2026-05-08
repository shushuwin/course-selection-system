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
import com.ruoyi.system.domain.edu.EduTerm;
import com.ruoyi.system.service.edu.IEduTermService;

/** 学期Controller */
@RestController
@RequestMapping("/edu/term")
public class EduTermController extends BaseController
{
    @Autowired
    private IEduTermService termService;

    @PreAuthorize("@ss.hasPermi('edu:term:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduTerm term)
    {
        startPage();
        List<EduTerm> list = termService.selectEduTermList(term);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:term:list')")
    @GetMapping(value = "/{termId}")
    public AjaxResult getInfo(@PathVariable Long termId)
    {
        return success(termService.selectEduTermById(termId));
    }

    @PreAuthorize("@ss.hasPermi('edu:term:add')")
    @Log(title = "学期", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody EduTerm term)
    {
        term.setCreateBy(getUsername());
        return toAjax(termService.insertEduTerm(term));
    }

    @PreAuthorize("@ss.hasPermi('edu:term:edit')")
    @Log(title = "学期", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody EduTerm term)
    {
        term.setUpdateBy(getUsername());
        return toAjax(termService.updateEduTerm(term));
    }

    @PreAuthorize("@ss.hasPermi('edu:term:remove')")
    @Log(title = "学期", businessType = BusinessType.DELETE)
    @DeleteMapping("/{termIds}")
    public AjaxResult remove(@PathVariable Long[] termIds)
    {
        return toAjax(termService.deleteEduTermByIds(termIds));
    }
}
