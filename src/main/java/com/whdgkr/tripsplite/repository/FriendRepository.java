package com.whdgkr.tripsplite.repository;

import com.whdgkr.tripsplite.entity.Friend;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface FriendRepository extends JpaRepository<Friend, Long> {
    List<Friend> findAllByOrderByNameAsc();
    List<Friend> findByIdIn(List<Long> ids);

    Optional<Friend> findByPhone(String phone);
    Optional<Friend> findByEmail(String email);

    // Member 기반 메서드들은 Room 시스템에서 사용 안 함 (주석 처리)
    // List<Friend> findByOwnerMemberIdAndDeleteYnOrderByNameAsc(Long ownerMemberId, String deleteYn);
    // Optional<Friend> findByOwnerMemberIdAndPhoneAndDeleteYn(Long ownerMemberId, String phone, String deleteYn);
    // Optional<Friend> findByOwnerMemberIdAndEmailAndDeleteYn(Long ownerMemberId, String email, String deleteYn);
    // Optional<Friend> findByOwnerMemberIdAndFriendIdAndDeleteYn(Long ownerMemberId, String friendId, String deleteYn);
    // List<Friend> findByOwnerMemberIdAndDeleteYn(Long ownerMemberId, String deleteYn);
}
