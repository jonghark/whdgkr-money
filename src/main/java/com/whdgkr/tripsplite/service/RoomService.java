package com.whdgkr.tripsplite.service;

import com.whdgkr.tripsplite.dto.*;
import com.whdgkr.tripsplite.entity.Participant;
import com.whdgkr.tripsplite.entity.Room;
import com.whdgkr.tripsplite.entity.RoomStatus;
import com.whdgkr.tripsplite.entity.Trip;
import com.whdgkr.tripsplite.repository.ParticipantRepository;
import com.whdgkr.tripsplite.repository.RoomRepository;
import com.whdgkr.tripsplite.repository.TripRepository;
import com.whdgkr.tripsplite.util.RoomCodeGenerator;
import lombok.Getter;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.bcrypt.BCrypt;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class RoomService {

    private final RoomRepository roomRepository;
    private final ParticipantRepository participantRepository;
    private final TripRepository tripRepository;

    @Getter
    public static class RoomAuthResult {
        private final Room room;
        private final Long participantId;

        public RoomAuthResult(Room room, Long participantId) {
            this.room = room;
            this.participantId = participantId;
        }
    }

    @Transactional
    public RoomCreateResponse createRoom(RoomCreateRequest request) {
        // 1. 고유한 방 코드 생성
        String roomCode = generateUniqueRoomCode();

        // 2. PIN 해시 생성
        String entryPinHash = BCrypt.hashpw(request.getEntryPin(), BCrypt.gensalt());
        String closePinHash = BCrypt.hashpw(request.getClosePin(), BCrypt.gensalt());

        // 3. Trip 먼저 생성
        LocalDate today = LocalDate.now();
        Trip trip = Trip.builder()
                .title(request.getTitle())
                .startDate(today)
                .endDate(today.plusDays(request.getExpiryDays()))
                .deleteYn("N")
                .createdAt(LocalDateTime.now())
                .build();
        Trip savedTrip = tripRepository.save(trip);

        // 4. Room 생성 (Trip 참조 포함)
        Room room = Room.builder()
                .title(request.getTitle())
                .roomCode(roomCode)
                .entryPinHash(entryPinHash)
                .closePinHash(closePinHash)
                .expiryDays(request.getExpiryDays())
                .createdAt(LocalDateTime.now())
                .expiresAt(LocalDateTime.now().plusDays(request.getExpiryDays()))
                .status(RoomStatus.ACTIVE)
                .failedAttempts(0)
                .trip(savedTrip)
                .build();

        Room savedRoom = roomRepository.save(room);

        // 5. 방장 Participant 자동 추가 (closePin을 개인 PIN으로 사용)
        if (request.getCreatorNickname() != null && !request.getCreatorNickname().isBlank()) {
            String personalPinHash = BCrypt.hashpw(request.getClosePin(), BCrypt.gensalt());
            Participant creator = Participant.builder()
                    .room(savedRoom)
                    .trip(savedTrip)
                    .name(request.getCreatorNickname())
                    .personalPinHash(personalPinHash)
                    .isOwner(true)
                    .deleteYn("N")
                    .createdAt(LocalDateTime.now())
                    .build();
            participantRepository.save(creator);
        }

        // 6. Response 생성
        return RoomCreateResponse.builder()
                .roomId(savedRoom.getId())
                .tripId(savedTrip.getId())
                .title(savedRoom.getTitle())
                .roomCode(savedRoom.getRoomCode())
                .expiryDays(savedRoom.getExpiryDays())
                .createdAt(savedRoom.getCreatedAt())
                .expiresAt(savedRoom.getExpiresAt())
                .entryInfo(savedRoom.getRoomCode() + " / " + request.getEntryPin())
                .closePin(request.getClosePin())
                .build();
    }

    @Transactional
    public RoomAuthResult authenticateRoom(RoomAuthRequest request) {
        // 1. 방 코드 정규화 및 조회
        String normalizedCode = RoomCodeGenerator.normalize(request.getRoomCode());
        Room room = roomRepository.findByRoomCodeIgnoreCase(normalizedCode)
                .orElseThrow(() -> new IllegalArgumentException("존재하지 않는 방 코드입니다"));

        // 2. 방 상태 체크
        if (room.isExpired()) {
            room.expire();
            roomRepository.save(room);
            throw new IllegalStateException("이 방은 만료되었습니다");
        }

        if (room.isClosed()) {
            throw new IllegalStateException("이 방은 종료되었습니다");
        }

        // 3. 잠금 체크
        if (room.isLocked()) {
            throw new IllegalStateException("PIN 입력 5회 실패로 30분간 잠금되었습니다");
        }

        // 4. PIN 검증
        if (!BCrypt.checkpw(request.getPin(), room.getEntryPinHash())) {
            room.incrementFailedAttempts();
            roomRepository.save(room);
            throw new IllegalArgumentException("잘못된 PIN입니다");
        }

        // 5. 성공 시 실패 카운트 리셋
        room.resetFailedAttempts();
        roomRepository.save(room);

        // 6. 닉네임 + 개인 PIN으로 participant 찾기 또는 생성
        Long participantId = findOrCreateParticipant(room, request);

        return new RoomAuthResult(room, participantId);
    }

    private Long findOrCreateParticipant(Room room, RoomAuthRequest request) {
        String nickname = request.getNickname();
        String personalPin = request.getPersonalPin();

        if (nickname == null || nickname.isBlank()) {
            return null;
        }

        // 같은 방에서 같은 닉네임을 가진 활성 참가자 목록 조회
        List<Participant> existing = participantRepository.findByRoomIdAndNameAndDeleteYn(
                room.getId(), nickname, "N");

        // 닉네임이 같고 개인 PIN이 일치하는 참가자 찾기
        for (Participant p : existing) {
            if (p.getPersonalPinHash() != null && BCrypt.checkpw(personalPin, p.getPersonalPinHash())) {
                return p.getId();
            }
        }

        // 없으면 새로 생성
        String personalPinHash = BCrypt.hashpw(personalPin, BCrypt.gensalt());
        Trip trip = room.getTrip();
        Participant newParticipant = Participant.builder()
                .room(room)
                .trip(trip)
                .name(nickname)
                .personalPinHash(personalPinHash)
                .isOwner(false)
                .deleteYn("N")
                .createdAt(LocalDateTime.now())
                .build();
        Participant saved = participantRepository.save(newParticipant);
        return saved.getId();
    }

    @Transactional(readOnly = true)
    public RoomResponse getRoomByCode(String roomCode) {
        String normalizedCode = RoomCodeGenerator.normalize(roomCode);
        Room room = roomRepository.findByRoomCodeIgnoreCase(normalizedCode)
                .orElseThrow(() -> new IllegalArgumentException("존재하지 않는 방 코드입니다"));

        return toResponse(room);
    }

    @Transactional
    public RoomResponse extendExpiresAt(String roomCode, LocalDateTime newExpiresAt) {
        String normalizedCode = RoomCodeGenerator.normalize(roomCode);
        Room room = roomRepository.findByRoomCodeIgnoreCase(normalizedCode)
                .orElseThrow(() -> new IllegalArgumentException("존재하지 않는 방 코드입니다"));

        if (room.isClosed()) {
            throw new IllegalStateException("종료된 방은 연장할 수 없습니다");
        }

        if (room.isExpired()) {
            throw new IllegalStateException("만료된 방은 연장할 수 없습니다");
        }

        room.extendExpiresAt(newExpiresAt);
        Room savedRoom = roomRepository.save(room);

        return toResponse(savedRoom);
    }

    @Transactional
    public RoomResponse closeRoom(String roomCode, String closePin) {
        String normalizedCode = RoomCodeGenerator.normalize(roomCode);
        Room room = roomRepository.findByRoomCodeIgnoreCase(normalizedCode)
                .orElseThrow(() -> new IllegalArgumentException("존재하지 않는 방 코드입니다"));

        if (room.isClosed()) {
            throw new IllegalStateException("이미 종료된 방입니다");
        }

        // 종료 PIN 검증
        if (!BCrypt.checkpw(closePin, room.getClosePinHash())) {
            throw new IllegalArgumentException("잘못된 종료 PIN입니다");
        }

        room.close();
        Room savedRoom = roomRepository.save(room);

        return toResponse(savedRoom);
    }

    @Transactional(readOnly = true)
    public List<Room> getAllRooms() {
        return roomRepository.findAll();
    }

    private String generateUniqueRoomCode() {
        String code;
        do {
            code = RoomCodeGenerator.generate();
        } while (roomRepository.existsByRoomCode(code));
        return code;
    }

    private RoomResponse toResponse(Room room) {
        Long tripId = room.getTrip() != null ? room.getTrip().getId() : null;

        return RoomResponse.builder()
                .roomId(room.getId())
                .tripId(tripId)
                .title(room.getTitle())
                .roomCode(room.getRoomCode())
                .expiryDays(room.getExpiryDays())
                .createdAt(room.getCreatedAt())
                .expiresAt(room.getExpiresAt())
                .closedAt(room.getClosedAt())
                .status(room.getStatus())
                .daysRemaining(room.getDaysRemaining())
                .isActive(room.isActive())
                .isExpired(room.isExpired())
                .isClosed(room.isClosed())
                .build();
    }
}
