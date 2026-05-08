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
import com.ruoyi.system.domain.edu.EduTeacher;
import com.ruoyi.system.service.edu.IEduTeacherService;

/** 教师Controller */
@RestController
@RequestMapping("/edu/teacher")
public class EduTeacherController extends BaseController
{
    @Autowired
    private IEduTeacherService teacherService;

    @PreAuthorize("@ss.hasPermi('edu:teacher:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduTeacher teacher)
    {
        startPage();
        List<EduTeacher> list = teacherService.selectEduTeacherList(teacher);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:teacher:list')")
    @GetMapping(value = "/{teacherId}")
    public AjaxResult getInfo(@PathVariable Long teacherId)
    {
        return success(teacherService.selectEduTeacherById(teacherId));
    }

    @PreAuthorize("@ss.hasPermi('edu:teacher:add')")
    @Log(title = "教师", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody EduTeacher teacher)
    {
        teacher.setCreateBy(getUsername());
        return toAjax(teacherService.insertEduTeacher(teacher));
    }

    @PreAuthorize("@ss.hasPermi('edu:teacher:edit')")
    @Log(title = "教师", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody EduTeacher teacher)
    {
        teacher.setUpdateBy(getUsername());
        return toAjax(teacherService.updateEduTeacher(teacher));
    }

    @PreAuthorize("@ss.hasPermi('edu:teacher:remove')")
    @Log(title = "教师", businessType = BusinessType.DELETE)
    @DeleteMapping("/{teacherIds}")
    public AjaxResult remove(@PathVariable Long[] teacherIds)
    {
        return toAjax(teacherService.deleteEduTeacherByIds(teacherIds));
    }
}
