package com.whdgkr.tripsplite.controller;

import com.whdgkr.tripsplite.entity.Room;
import com.whdgkr.tripsplite.service.RoomService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
public class AdminController {

    private final RoomService roomService;

    @Value("${admin.master-code}")
    private String masterCode;

    @GetMapping("/rooms")
    public List<Map<String, Object>> getAllRooms(
            @RequestHeader("X-Master-Code") String code) {
        if (!masterCode.equals(code)) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid master code");
        }

        List<Room> rooms = roomService.getAllRooms();
        return rooms.stream().map(room -> {
            Map<String, Object> map = new java.util.LinkedHashMap<>();
            map.put("roomId", room.getId());
            map.put("title", room.getTitle());
            map.put("roomCode", room.getRoomCode());
            map.put("status", room.getStatus().name());
            map.put("expiryDays", room.getExpiryDays());
            map.put("createdAt", room.getCreatedAt() != null ? room.getCreatedAt().toString() : null);
            map.put("expiresAt", room.getExpiresAt() != null ? room.getExpiresAt().toString() : null);
            map.put("closedAt", room.getClosedAt() != null ? room.getClosedAt().toString() : null);
            map.put("participantCount", room.getParticipants() != null ?
                    room.getParticipants().stream().filter(p -> "N".equals(p.getDeleteYn())).count() : 0);
            return map;
        }).collect(Collectors.toList());
    }
}
