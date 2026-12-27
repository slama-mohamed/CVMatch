
package com.cvmatch.api.repository;

import com.cvmatch.api.entity.Analysis;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AnalysisRepository extends JpaRepository<Analysis, Long> {

    List<Analysis> findByUserIdOrderByCreatedAtDesc(Long userId);

    // Find an analysis only if it belongs to this user
    Optional<Analysis> findByIdAndUserId(Long id, Long userId);
}
