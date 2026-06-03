package com.whdgkr.tripsplite.repository;

import com.whdgkr.tripsplite.entity.Participant;
import com.whdgkr.tripsplite.entity.Room;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ParticipantRepository extends JpaRepository<Participant, Long> {
    List<Participant> findByTripId(Long tripId);
    List<Participant> findByTripIdAndDeleteYn(Long tripId, String deleteYn);
    List<Participant> findByRoom(Room room);
    List<Participant> findByRoomIdAndNameAndDeleteYn(Long roomId, String name, String deleteYn);
}
