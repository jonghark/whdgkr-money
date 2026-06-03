-- Create rooms table
CREATE TABLE IF NOT EXISTS rooms (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    trip_id BIGINT NULL,
    title VARCHAR(100) NOT NULL,
    room_code VARCHAR(6) NOT NULL UNIQUE,
    entry_pin_hash VARCHAR(255) NOT NULL,
    close_pin_hash VARCHAR(255) NOT NULL,
    expiry_days INT NOT NULL,
    created_at DATETIME NOT NULL,
    expires_at DATETIME NOT NULL,
    closed_at DATETIME NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    failed_attempts INT NOT NULL DEFAULT 0,
    locked_until DATETIME NULL,
    CONSTRAINT fk_rooms_trip
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE SET NULL,
    INDEX idx_room_code (room_code),
    INDEX idx_trip_id (trip_id),
    INDEX idx_status (status),
    INDEX idx_expires_at (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add room_id to participants table
ALTER TABLE participants
ADD COLUMN room_id BIGINT NULL AFTER trip_id,
ADD CONSTRAINT fk_participants_room
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE;

-- Add room_id to expenses table
ALTER TABLE expenses
ADD COLUMN room_id BIGINT NULL AFTER trip_id,
ADD CONSTRAINT fk_expenses_room
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE;

-- Add indexes for better performance
CREATE INDEX idx_participants_room ON participants(room_id);
CREATE INDEX idx_expenses_room ON expenses(room_id);
