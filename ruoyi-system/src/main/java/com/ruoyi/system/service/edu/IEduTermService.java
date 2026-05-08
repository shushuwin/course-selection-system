package com.ruoyi.system.service.edu;

import java.util.List;
import com.ruoyi.system.domain.edu.EduTerm;

/** 学期Service接口 */
public interface IEduTermService
{
    public List<EduTerm> selectEduTermList(EduTerm term);

    public EduTerm selectEduTermById(Long termId);

    public int insertEduTerm(EduTerm term);

    public int updateEduTerm(EduTerm term);

    public int deleteEduTermByIds(Long[] termIds);

    public int deleteEduTermById(Long termId);

}
