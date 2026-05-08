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
import com.ruoyi.system.domain.edu.EduStudent;
import com.ruoyi.system.service.edu.IEduStudentService;

/** 学生Controller */
@RestController
@RequestMapping("/edu/student")
public class EduStudentController extends BaseController
{
    @Autowired
    private IEduStudentService studentService;

    @PreAuthorize("@ss.hasPermi('edu:student:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduStudent student)
    {
        startPage();
        List<EduStudent> list = studentService.selectEduStudentList(student);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:student:list')")
    @GetMapping(value = "/{studentId}")
    public AjaxResult getInfo(@PathVariable Long studentId)
    {
        return success(studentService.selectEduStudentById(studentId));
    }

    @PreAuthorize("@ss.hasPermi('edu:student:add')")
    @Log(title = "学生", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody EduStudent student)
    {
        student.setCreateBy(getUsername());
        return toAjax(studentService.insertEduStudent(student));
    }

    @PreAuthorize("@ss.hasPermi('edu:student:edit')")
    @Log(title = "学生", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody EduStudent student)
    {
        student.setUpdateBy(getUsername());
        return toAjax(studentService.updateEduStudent(student));
    }

    @PreAuthorize("@ss.hasPermi('edu:student:remove')")
    @Log(title = "学生", businessType = BusinessType.DELETE)
    @DeleteMapping("/{studentIds}")
    public AjaxResult remove(@PathVariable Long[] studentIds)
    {
        return toAjax(studentService.deleteEduStudentByIds(studentIds));
    }
}
