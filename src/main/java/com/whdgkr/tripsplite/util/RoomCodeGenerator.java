package com.whdgkr.tripsplite.util;

import java.security.SecureRandom;

public class RoomCodeGenerator {

    // O/0, I/l/1 제외한 문자 (혼동 방지)
    private static final String CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int CODE_LENGTH = 6;
    private static final SecureRandom random = new SecureRandom();

    public static String generate() {
        StringBuilder code = new StringBuilder(CODE_LENGTH);
        for (int i = 0; i < CODE_LENGTH; i++) {
            int index = random.nextInt(CHARS.length());
            code.append(CHARS.charAt(index));
        }
        return code.toString();
    }

    public static String normalize(String roomCode) {
        if (roomCode == null) {
            return null;
        }
        return roomCode.trim().toUpperCase();
    }
}
