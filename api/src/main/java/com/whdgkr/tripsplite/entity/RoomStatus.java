package com.whdgkr.tripsplite.entity;

public enum RoomStatus {
    ACTIVE("활성"),
    CLOSED("종료"),
    EXPIRED("만료");

    private final String displayName;

    RoomStatus(String displayName) {
        this.displayName = displayName;
    }

    public String getDisplayName() {
        return displayName;
    }
}
