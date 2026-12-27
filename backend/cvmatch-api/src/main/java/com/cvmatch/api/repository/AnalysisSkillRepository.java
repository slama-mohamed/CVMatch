
package com.cvmatch.api.repository;

import com.cvmatch.api.entity.AnalysisSkill;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AnalysisSkillRepository extends JpaRepository<AnalysisSkill, Long> {

    List<AnalysisSkill> findByAnalysisIdOrderByIdAsc(Long analysisId);
}
