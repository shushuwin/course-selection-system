package com.ruoyi.web.controller.edu;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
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
import com.ruoyi.system.domain.edu.EduScheduleAppeal;
import com.ruoyi.system.service.edu.IEduScheduleAppealService;

/** 课程时间申诉Controller */
@RestController
@RequestMapping("/edu/appeal")
public class EduScheduleAppealController extends BaseController
{
    @Autowired
    private IEduScheduleAppealService appealService;

    @PreAuthorize("@ss.hasPermi('edu:appeal:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduScheduleAppeal appeal)
    {
        startPage();
        List<EduScheduleAppeal> list = appealService.selectEduScheduleAppealList(appeal);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:appeal:apply')")
    @Log(title = "调课申诉", businessType = BusinessType.INSERT)
    @PostMapping("/apply")
    public AjaxResult apply(@RequestBody EduScheduleAppeal appeal)
    {
        return toAjax(appealService.applyAppeal(appeal));
    }

    @PreAuthorize("@ss.hasPermi('edu:appeal:audit')")
    @Log(title = "调课申诉审核", businessType = BusinessType.UPDATE)
    @PutMapping("/audit")
    public AjaxResult audit(@RequestBody EduScheduleAppeal appeal)
    {
        return toAjax(appealService.auditAppeal(appeal));
    }
}
