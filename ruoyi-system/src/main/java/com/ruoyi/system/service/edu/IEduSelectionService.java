package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduSelection;

/** 选课记录Service接口 */
public interface IEduSelectionService
{
    public List<EduSelection> selectEduSelectionList(EduSelection selection);

    public EduSelection selectEduSelectionById(Long selectionId);

    public int insertEduSelection(EduSelection selection);

    public int updateEduSelection(EduSelection selection);

    public int deleteEduSelectionByIds(Long[] selectionIds);

    public int deleteEduSelectionById(Long selectionId);

    public List<com.ruoyi.system.domain.edu.EduOpenCourse> selectAvailableOpenCourseList(com.ruoyi.system.domain.edu.EduOpenCourse openCourse);

    public int selectCourse(Long openCourseId);

    public int dropSelection(Long selectionId);

}
