package com.whdgkr.tripsplite.repository;

import com.whdgkr.tripsplite.entity.Room;
import com.whdgkr.tripsplite.entity.RoomStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface RoomRepository extends JpaRepository<Room, Long> {

    Optional<Room> findByRoomCode(String roomCode);

    Optional<Room> findByRoomCodeIgnoreCase(String roomCode);

    boolean existsByRoomCode(String roomCode);

    List<Room> findByExpiresAtBeforeAndStatus(LocalDateTime dateTime, RoomStatus status);

    List<Room> findByStatus(RoomStatus status);
}
