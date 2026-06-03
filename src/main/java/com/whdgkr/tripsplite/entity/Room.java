package com.whdgkr.tripsplite.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "rooms")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Room {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String title;

    @Column(name = "room_code", nullable = false, unique = true, length = 6)
    private String roomCode;

    @Column(name = "entry_pin_hash", nullable = false)
    private String entryPinHash;

    @Column(name = "close_pin_hash", nullable = false)
    private String closePinHash;

    @Column(name = "expiry_days", nullable = false)
    private Integer expiryDays;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "expires_at", nullable = false)
    private LocalDateTime expiresAt;

    @Column(name = "closed_at")
    private LocalDateTime closedAt;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20, columnDefinition = "VARCHAR(20) DEFAULT 'ACTIVE'")
    @Builder.Default
    private RoomStatus status = RoomStatus.ACTIVE;

    @Column(name = "failed_attempts", nullable = false)
    @Builder.Default
    private Integer failedAttempts = 0;

    @Column(name = "locked_until")
    private LocalDateTime lockedUntil;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "trip_id")
    private Trip trip;

    @OneToMany(mappedBy = "room", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Participant> participants = new ArrayList<>();

    @OneToMany(mappedBy = "room", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Expense> expenses = new ArrayList<>();

    // 편의 메서드
    public int getDaysRemaining() {
        if (isExpired()) return 0;
        return (int) ChronoUnit.DAYS.between(LocalDateTime.now(), expiresAt);
    }

    public boolean isExpired() {
        return LocalDateTime.now().isAfter(expiresAt) || status == RoomStatus.EXPIRED;
    }

    public boolean isClosed() {
        return status == RoomStatus.CLOSED;
    }

    public boolean isActive() {
        return status == RoomStatus.ACTIVE && !isExpired();
    }

    public boolean isLocked() {
        return lockedUntil != null && lockedUntil.isAfter(LocalDateTime.now());
    }

    public void incrementFailedAttempts() {
        this.failedAttempts++;
        if (this.failedAttempts >= 5) {
            this.lockedUntil = LocalDateTime.now().plusMinutes(30);
        }
    }

    public void resetFailedAttempts() {
        this.failedAttempts = 0;
        this.lockedUntil = null;
    }

    public void close() {
        this.status = RoomStatus.CLOSED;
        this.closedAt = LocalDateTime.now();
    }

    public void expire() {
        this.status = RoomStatus.EXPIRED;
    }

    public void extendExpiresAt(LocalDateTime newExpiresAt) {
        if (newExpiresAt.isBefore(this.expiresAt)) {
            throw new IllegalArgumentException("새 만료일은 현재 만료일보다 미래여야 합니다");
        }
        this.expiresAt = newExpiresAt;
    }

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
        if (expiresAt == null && expiryDays != null) {
            expiresAt = createdAt.plusDays(expiryDays);
        }
    }
}
