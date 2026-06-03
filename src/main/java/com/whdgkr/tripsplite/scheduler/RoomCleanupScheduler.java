package com.whdgkr.tripsplite.scheduler;

import com.whdgkr.tripsplite.entity.Room;
import com.whdgkr.tripsplite.entity.RoomStatus;
import com.whdgkr.tripsplite.repository.RoomRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Component
@RequiredArgsConstructor
public class RoomCleanupScheduler {

    private final RoomRepository roomRepository;

    /**
     * 매일 자정에 만료된 방 정리
     */
    @Scheduled(cron = "0 0 0 * * *")
    @Transactional
    public void cleanupExpiredRooms() {
        log.info("[RoomCleanup] Starting cleanup of expired rooms");

        LocalDateTime now = LocalDateTime.now();

        // ACTIVE 상태인데 만료 시각이 지난 방들 조회
        List<Room> expiredRooms = roomRepository.findByExpiresAtBeforeAndStatus(now, RoomStatus.ACTIVE);

        if (expiredRooms.isEmpty()) {
            log.info("[RoomCleanup] No expired rooms found");
            return;
        }

        log.info("[RoomCleanup] Found {} expired rooms", expiredRooms.size());

        // 방 상태를 EXPIRED로 변경
        for (Room room : expiredRooms) {
            room.expire();
            log.info("[RoomCleanup] Room expired - roomCode: {}, title: {}, expiresAt: {}",
                    room.getRoomCode(), room.getTitle(), room.getExpiresAt());
        }

        roomRepository.saveAll(expiredRooms);

        // 옵션: EXPIRED/CLOSED 상태인 방을 30일 후 완전 삭제 (선택사항)
        // LocalDateTime deleteThreshold = now.minusDays(30);
        // List<Room> roomsToDelete = roomRepository.findByClosedAtBeforeOrStatus...
        // roomRepository.deleteAll(roomsToDelete);

        log.info("[RoomCleanup] Cleanup completed - {} rooms expired", expiredRooms.size());
    }
}
