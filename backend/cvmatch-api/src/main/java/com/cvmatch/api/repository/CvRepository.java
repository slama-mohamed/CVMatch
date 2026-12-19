
package com.cvmatch.api.repository;

import com.cvmatch.api.entity.Cv;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CvRepository extends JpaRepository<Cv, Long> {

    // Get only active CVs of a user
    List<Cv> findByUserIdAndDeletedAtIsNull(Long userId);

    // Find an active CV belonging to a specific user
    Optional<Cv> findByIdAndUserIdAndDeletedAtIsNull(
            Long id, Long userId);
}
