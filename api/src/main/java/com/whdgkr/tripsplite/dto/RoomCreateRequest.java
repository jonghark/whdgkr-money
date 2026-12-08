package com.whdgkr.tripsplite.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class RoomCreateRequest {

    @NotBlank(message = "방 제목을 입력해주세요")
    @Size(max = 100, message = "방 제목은 100자 이내여야 합니다")
    private String title;

    @NotBlank(message = "입장 PIN을 입력해주세요")
    @Pattern(regexp = "^\\d{6}$", message = "입장 PIN은 6자리 숫자여야 합니다")
    private String entryPin;

    @NotBlank(message = "종료 PIN을 입력해주세요")
    @Pattern(regexp = "^\\d{6}$", message = "종료 PIN은 6자리 숫자여야 합니다")
    private String closePin;

    @NotNull(message = "만료 기간을 선택해주세요")
    @Min(value = 1, message = "최소 1일입니다")
    @Max(value = 30, message = "최대 30일입니다")
    private Integer expiryDays;

    @Size(max = 50, message = "닉네임은 50자 이내여야 합니다")
    private String creatorNickname;  // 방장 닉네임 (Participant 자동 생성용)
}
