package com.whdgkr.tripsplite.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class RoomAuthRequest {

    @NotBlank(message = "방 코드를 입력해주세요")
    @Size(min = 6, max = 6, message = "방 코드는 6자리입니다")
    private String roomCode;

    @NotBlank(message = "PIN을 입력해주세요")
    @Pattern(regexp = "^\\d{6}$", message = "PIN은 6자리 숫자여야 합니다")
    private String pin;

    @Size(max = 50, message = "닉네임은 50자 이내여야 합니다")
    private String nickname;

    @NotBlank(message = "개인 PIN을 입력해주세요")
    @Pattern(regexp = "^\\d{4}$|^\\d{6}$", message = "개인 PIN은 4자리 또는 방장 종료 PIN 6자리 숫자여야 합니다")
    private String personalPin;
}
