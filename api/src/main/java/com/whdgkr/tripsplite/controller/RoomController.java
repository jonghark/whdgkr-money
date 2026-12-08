package com.whdgkr.tripsplite.controller;

import com.whdgkr.tripsplite.dto.*;
import com.whdgkr.tripsplite.entity.Room;
import com.whdgkr.tripsplite.security.JwtProvider;
import com.whdgkr.tripsplite.service.RoomService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/rooms")
@RequiredArgsConstructor
public class RoomController {

    private final RoomService roomService;
    private final JwtProvider jwtProvider;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public RoomCreateResponse createRoom(@Valid @RequestBody RoomCreateRequest request) {
        return roomService.createRoom(request);
    }

    @PostMapping("/auth")
    public Map<String, Object> authenticateRoom(@Valid @RequestBody RoomAuthRequest request) {
        RoomService.RoomAuthResult result = roomService.authenticateRoom(request);
        Room room = result.getRoom();

        // JWT 생성 (participantId 포함)
        Map<String, Object> additionalClaims = new HashMap<>();
        if (request.getNickname() != null && !request.getNickname().isBlank()) {
            additionalClaims.put("nickname", request.getNickname());
        }
        if (result.getParticipantId() != null) {
            additionalClaims.put("participantId", result.getParticipantId());
        }

        String token = jwtProvider.createRoomToken(
                room.getId(),
                room.getRoomCode(),
                room.getExpiresAt(),
                additionalClaims
        );

        Map<String, Object> response = new HashMap<>();
        response.put("token", token);
        response.put("room", roomService.getRoomByCode(room.getRoomCode()));
        response.put("participantId", result.getParticipantId());

        return response;
    }

    @GetMapping("/{roomCode}")
    public RoomResponse getRoomByCode(@PathVariable String roomCode) {
        return roomService.getRoomByCode(roomCode);
    }

    @PatchMapping("/{roomCode}/extend")
    public RoomResponse extendExpiresAt(
            @PathVariable String roomCode,
            @RequestBody Map<String, String> body) {
        String newExpiresAtStr = body.get("newExpiresAt");
        LocalDateTime newExpiresAt = LocalDateTime.parse(newExpiresAtStr);
        return roomService.extendExpiresAt(roomCode, newExpiresAt);
    }

    @PostMapping("/{roomCode}/close")
    public RoomResponse closeRoom(
            @PathVariable String roomCode,
            @RequestBody Map<String, String> body) {
        String closePin = body.get("closePin");
        return roomService.closeRoom(roomCode, closePin);
    }
}
