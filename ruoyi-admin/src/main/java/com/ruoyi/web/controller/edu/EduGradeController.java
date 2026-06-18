package com.ruoyi.web.controller.edu;

import java.util.List;
import java.util.Map;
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
import com.ruoyi.system.domain.edu.EduGrade;
import com.ruoyi.system.service.edu.IEduGradeService;

/** 成绩Controller */
@RestController
@RequestMapping("/edu/grade")
public class EduGradeController extends BaseController
{
    @Autowired
    private IEduGradeService gradeService;

    @PreAuthorize("@ss.hasPermi('edu:grade:list')")
    @GetMapping("/list")
    public TableDataInfo list(EduGrade grade)
    {
        startPage();
        List<EduGrade> list = gradeService.selectEduGradeList(grade);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('edu:grade:input')")
    @Log(title = "成绩录入", businessType = BusinessType.UPDATE)
    @PostMapping("/input")
    public AjaxResult input(@RequestBody EduGrade grade)
    {
        return toAjax(gradeService.inputGrade(grade));
    }

    @PreAuthorize("@ss.hasPermi('edu:grade:submit')")
    @Log(title = "成绩提交", businessType = BusinessType.UPDATE)
    @PutMapping("/submit/{openCourseId}")
    public AjaxResult submit(@PathVariable Long openCourseId)
    {
        return toAjax(gradeService.submitByOpenCourseId(openCourseId));
    }

    @PreAuthorize("@ss.hasPermi('edu:grade:revoke')")
    @Log(title = "成绩撤回", businessType = BusinessType.UPDATE)
    @PutMapping("/revoke/{gradeId}")
    public AjaxResult revoke(@PathVariable Long gradeId)
    {
        return toAjax(gradeService.revokeGrade(gradeId));
    }

    @PreAuthorize("@ss.hasPermi('edu:credit:query')")
    @GetMapping("/transcript")
    public AjaxResult transcript(Long studentId, Long termId)
    {
        List<Map<String, Object>> data = gradeService.studentTranscript(studentId, termId);
        return success(data);
    }

    @PreAuthorize("@ss.hasPermi('edu:credit:query')")
    @GetMapping("/creditSummary")
    public AjaxResult creditSummary(Long studentId, Long termId)
    {
        return success(gradeService.studentCreditSummary(studentId, termId));
    }
}
