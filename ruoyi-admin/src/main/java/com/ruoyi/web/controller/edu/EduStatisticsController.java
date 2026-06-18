package com.ruoyi.web.controller.edu;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.system.service.edu.IEduGradeService;

/** 统计分析Controller */
@RestController
@RequestMapping("/edu/statistics")
public class EduStatisticsController extends BaseController
{
    @Autowired
    private IEduGradeService gradeService;

    @PreAuthorize("@ss.hasPermi('edu:statistics:view')")
    @GetMapping("/distribution")
    public AjaxResult distribution(Long openCourseId)
    {
        return success(gradeService.courseGradeDistribution(openCourseId));
    }

    @PreAuthorize("@ss.hasPermi('edu:statistics:view')")
    @GetMapping("/summary")
    public AjaxResult summary()
    {
        return success(gradeService.statisticsSummary());
    }
}
