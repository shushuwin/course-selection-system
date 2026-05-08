package com.ruoyi.system.mapper.edu;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.edu.EduTerm;

/** 学期Mapper接口 */
public interface EduTermMapper
{
    public List<EduTerm> selectEduTermList(EduTerm term);

    public EduTerm selectEduTermById(Long termId);

    public int insertEduTerm(EduTerm term);

    public int updateEduTerm(EduTerm term);

    public int deleteEduTermById(Long termId);

    public int deleteEduTermByIds(Long[] termIds);

    public EduTerm selectCurrentTerm();

    public int countCurrentTerms(@Param("excludeTermId") Long excludeTermId);

}
