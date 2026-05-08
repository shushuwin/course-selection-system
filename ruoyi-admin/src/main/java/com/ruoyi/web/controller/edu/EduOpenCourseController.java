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
import com.ruoyi.system.domain.edu.EduOpenCourse;
import com.ruoyi.system.service.edu.IEduOpenCourseService;

/** 开课计划Controller */
@RestController
@RequestMapping("/edu/openCourse")
public class EduOpenCourseController extends BaseController
{
    @Autowired
    private IEduOpenCourseService openCourseService;

    @PreAuthorize("@ss.hasPermi('edu:openCourse:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduOpenCourse openCourse)
    {
        startPage();
        List<EduOpenCourse> list = openCourseService.selectEduOpenCourseList(openCourse);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:openCourse:list')")
    @GetMapping(value = "/{openCourseId}")
    public AjaxResult getInfo(@PathVariable Long openCourseId)
    {
        return success(openCourseService.selectEduOpenCourseById(openCourseId));
    }

    @PreAuthorize("@ss.hasPermi('edu:openCourse:add')")
    @Log(title = "开课计划", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody EduOpenCourse openCourse)
    {
        openCourse.setCreateBy(getUsername());
        return toAjax(openCourseService.insertEduOpenCourse(openCourse));
    }

    @PreAuthorize("@ss.hasPermi('edu:openCourse:edit')")
    @Log(title = "开课计划", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody EduOpenCourse openCourse)
    {
        openCourse.setUpdateBy(getUsername());
        return toAjax(openCourseService.updateEduOpenCourse(openCourse));
    }

    @PreAuthorize("@ss.hasPermi('edu:openCourse:remove')")
    @Log(title = "开课计划", businessType = BusinessType.DELETE)
    @DeleteMapping("/{openCourseIds}")
    public AjaxResult remove(@PathVariable Long[] openCourseIds)
    {
        return toAjax(openCourseService.deleteEduOpenCourseByIds(openCourseIds));
    }
}
