package com.ruoyi.web.controller.edu;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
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
import com.ruoyi.system.domain.edu.EduTeachingNotice;
import com.ruoyi.system.service.edu.IEduTeachingNoticeService;

/** 教学通知Controller */
@RestController
@RequestMapping("/edu/notice")
public class EduTeachingNoticeController extends BaseController
{
    @Autowired
    private IEduTeachingNoticeService noticeService;

    @PreAuthorize("@ss.hasPermi('edu:notice:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduTeachingNotice notice)
    {
        startPage();
        List<EduTeachingNotice> list = noticeService.selectEduTeachingNoticeList(notice);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:notice:add')")
    @Log(title = "教学通知", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody EduTeachingNotice notice)
    {
        return toAjax(noticeService.publishNotice(notice));
    }

    @PreAuthorize("@ss.hasPermi('edu:notice:edit')")
    @Log(title = "教学通知", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody EduTeachingNotice notice)
    {
        notice.setUpdateBy(getUsername());
        return toAjax(noticeService.updateEduTeachingNotice(notice));
    }

    @PreAuthorize("@ss.hasPermi('edu:notice:remove')")
    @Log(title = "教学通知撤回", businessType = BusinessType.UPDATE)
    @PutMapping("/revoke/{noticeId}")
    public AjaxResult revoke(@PathVariable Long noticeId)
    {
        return toAjax(noticeService.revokeNotice(noticeId));
    }
}
