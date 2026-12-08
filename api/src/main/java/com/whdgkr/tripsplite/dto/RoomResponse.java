package com.whdgkr.tripsplite.dto;

import com.whdgkr.tripsplite.entity.RoomStatus;
import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class RoomResponse {

    private Long roomId;
    private Long tripId;  // 연결된 Trip ID
    private String title;
    private String roomCode;
    private Integer expiryDays;
    private LocalDateTime createdAt;
    private LocalDateTime expiresAt;
    private LocalDateTime closedAt;
    private RoomStatus status;
    private Integer daysRemaining;
    private Boolean isActive;
    private Boolean isExpired;
    private Boolean isClosed;
}
