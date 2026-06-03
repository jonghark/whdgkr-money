-- V15: 동행자 phone/email 제거, 개인 PIN 추가, 지출 생성자 추가

-- participants: phone, email 컬럼 제거
ALTER TABLE participants
    DROP COLUMN IF EXISTS phone,
    DROP COLUMN IF EXISTS email;

-- participants: personal_pin_hash 추가 (개인 4자리 PIN의 BCrypt 해시)
ALTER TABLE participants
    ADD COLUMN personal_pin_hash VARCHAR(255) NULL AFTER name;

-- expenses: creator_participant_id 추가 (지출 생성자)
ALTER TABLE expenses
    ADD COLUMN creator_participant_id BIGINT NULL AFTER room_id,
    ADD CONSTRAINT fk_expenses_creator_participant
        FOREIGN KEY (creator_participant_id) REFERENCES participants(id) ON DELETE SET NULL;

-- 인덱스 추가
CREATE INDEX idx_expenses_creator ON expenses(creator_participant_id);
