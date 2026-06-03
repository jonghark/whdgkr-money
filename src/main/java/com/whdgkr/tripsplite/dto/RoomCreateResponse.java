package com.whdgkr.tripsplite.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class RoomCreateResponse {

    private Long roomId;
    private Long tripId;  // 자동 생성된 Trip ID
    private String title;
    private String roomCode;
    private Integer expiryDays;
    private LocalDateTime createdAt;
    private LocalDateTime expiresAt;
    private String entryInfo;  // "ABC123 / 123456" (공유용)
    private String closePin;   // 종료 PIN (방장만 보관)
}
