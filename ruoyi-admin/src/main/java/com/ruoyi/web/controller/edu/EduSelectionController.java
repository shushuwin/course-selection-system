package com.ruoyi.web.controller.edu;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.system.domain.edu.EduOpenCourse;
import com.ruoyi.system.domain.edu.EduSelection;
import com.ruoyi.system.service.edu.IEduSelectionService;

/** 选课Controller */
@RestController
@RequestMapping("/edu/selection")
public class EduSelectionController extends BaseController
{
    @Autowired
    private IEduSelectionService selectionService;

    @PreAuthorize("@ss.hasPermi('edu:selection:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduSelection selection)
    {
        startPage();
        List<EduSelection> list = selectionService.selectEduSelectionList(selection);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:selection:select')")
    @GetMapping("/available")
    public TableDataInfo available(EduOpenCourse openCourse)
    {
        startPage();
        List<EduOpenCourse> list = selectionService.selectAvailableOpenCourseList(openCourse);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:selection:select')")
    @Log(title = "学生选课", businessType = BusinessType.INSERT)
    @PostMapping("/select/{openCourseId}")
    public AjaxResult select(@PathVariable Long openCourseId)
    {
        return toAjax(selectionService.selectCourse(openCourseId));
    }

    @PreAuthorize("@ss.hasPermi('edu:selection:drop')")
    @Log(title = "学生退课", businessType = BusinessType.UPDATE)
    @PutMapping("/drop/{selectionId}")
    public AjaxResult drop(@PathVariable Long selectionId)
    {
        return toAjax(selectionService.dropSelection(selectionId));
    }
}
