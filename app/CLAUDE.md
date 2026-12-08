# whdgkr-app

TripSplite 앱의 Flutter 프론트엔드

## Codex 인수인계 메모

이 저장소는 Claude로 진행하던 TripSplite 프론트엔드 작업을 Codex가 이어받기 위한 기준 문서다.
기존 작업 프로세스와 Changelog는 유지하며, 새 작업 전에는 이 문서와 현재 Git 상태를 먼저 확인한다.

### 저장소 분리 상태
- 기존 `whdgkr-front`는 Flutter 앱 저장소인 `whdgkr-app`으로 변경됐다.
- 웹 버전은 별도 저장소 `whdgkr-web`에서 관리한다.
- API는 별도 저장소 `whdgkr-api`에서 관리한다.
- 로컬에 `whdgkr-front` 경로는 유지하지 않는다. 예전 도구 세션이나 IDE lock이 해당 경로를 참조하면 `whdgkr-app` 기준으로 다시 열어야 한다.

### 현재 개발 방향
- 기존 회원가입/로그인 중심 앱에서 Room 기반 공유 정산 앱으로 전환 중
- 앱 시작 화면은 여행 목록이 아니라 `RoomHomeScreen`
- Room 생성/입장 후 `tripId`를 통해 기존 여행 상세, 지출, 정산 화면으로 연결
- 기존 Member/Auth 관련 화면과 코드가 일부 남아 있으므로 새 기능은 Room 흐름을 우선 기준으로 판단

### 현재 주요 라우팅
| Path | 화면 | 용도 |
|------|------|------|
| `/` | `RoomHomeScreen` | 홈, 방 만들기/입장 진입 |
| `/create-room` | `CreateRoomScreen` | 새 방 생성 |
| `/join-room` | `JoinRoomScreen` | 기존 방 입장 |
| `/room/:roomCode` | `RoomDetailScreen` | 방 상세, 지출/정산 진입 |
| `/trip/:id` | `TripDetailScreen` | 방에 연결된 여행 상세/지출 관리 |
| `/trip/:id/settlement` | `SettlementScreen` | 정산 결과 |
| `/trip/:id/statistics` | `StatisticsScreen` | 통계 |
| `/admin` | `AdminScreen` | 마스터 코드 기반 관리자 화면 |
| `/friends` | `FriendListScreen` | 전역 친구 목록 |

### 작업 전 주의사항
- Room 전환 작업은 로컬 미커밋 변경분에 포함되어 있을 수 있다.
- `git reset`, `git checkout --`, 강제 되돌리기 금지.
- 변경 전 `git status`로 현재 변경분을 확인하고, 기존 미커밋 변경은 보존한다.
- 문서는 별도 README/CHANGELOG를 만들지 않고 이 `CLAUDE.md`에 누적한다.

## 기술 스택
- Flutter
- Riverpod (상태 관리)
- go_router (라우팅)

## 실행 방법
```bash
flutter pub get
flutter run
```

### macOS 실행 시 포그라운드 문제 해결
macOS에서 `flutter run -d macos` 실행 시 "Failed to foreground app; open returned 1" 에러가 발생하는 경우:

```bash
# 자동 진단 및 복구 스크립트 실행
./tools/macos_launch_fix.sh
```

이 스크립트는:
1. 앱이 실행 중인지 확인
2. 실행 중이면 포그라운드로 activate 시도
3. activate 실패 시 프로세스 종료 후 재실행 안내
4. 실행되지 않은 경우 원인 진단 (crash, LaunchServices 캐시 등)

## 책임 범위
- 화면(UI)
- 사용자 입력 처리
- API 호출
- 상태 관리
- UI/UX 로직

## 프로젝트 구조
```
whdgkr-app/
├── lib/
│   ├── core/           # 테마, 상수
│   ├── data/           # 모델, 레포지토리
│   └── presentation/   # 화면, 위젯, 프로바이더
├── android/
├── ios/
├── macos/
└── web/
```

## 도메인/UX 규칙

### 용어 통일
- '참가자' → '동행자'로 전면 통일

### 반응형 레이아웃
- Desktop(macOS) 포함 전체 화면 폭 대응
- 가로 폭 제한 제거 (Center/ConstrainedBox 미사용)
- 화면 가로 확장 시 이너 화면도 함께 확장
- 모바일/데스크탑 동일 로직, 레이아웃만 반응형 처리

### Overflow 방지 처리
- SafeArea + SingleChildScrollView 적용
- FloatingActionButton 하단 여백 확보 (bottom padding: 96)
- Bottom overflow 미발생 보장

### 동행자 표시 기준
- `activeParticipants` (deleteYn='N') 기준으로 카운트
- owner 포함 여부 통일

### 대표 결제자 표시
- 1명: 이름 표시
- 2명 이상: "대표이름 외 N명" (가장 많이 낸 사람, 동률 시 이름순)

## Git 관리 정책
- `build/` 디렉토리 Git ignore 처리
- `**/*.class.uniqueId*` 파일 Git ignore 처리
- 불필요한 빌드 결과물 커밋 금지

## 항상 적용 작업 규칙
- 코드를 수정한 경우 작업 종료 전 반드시 빌드 또는 테스트를 실행한다.
- 코드 수정 후 반드시 `git status`를 확인하고, 관련 변경분을 `git add`한다.
- 커밋 메시지는 반드시 한글로 작성한다.
- 코드 수정 후 작업 완료 전 반드시 `git commit`과 `git push`를 수행한다.
- 사용자가 "커밋하지마", "푸시하지마", "임시 작업"이라고 명시한 경우에만 커밋/푸시를 생략한다.
- 커밋과 푸시 없이 코드 수정 작업을 완료했다고 보고하지 않는다.
- 파일 수정, 파일 생성, 파일 이동, 포맷팅, 테스트 실행, Spring Boot 재시작, 개발 서버 종료/재실행은 가능한 범위에서 승인 요청을 최소화하고 always allow 또는 don't ask again 성격의 승인을 우선 사용한다.
- `git push`, `gh` 명령, `rm`/`rm -rf`, `sudo`, 패키지 설치, 시스템 설정 변경은 계속 승인받는다.
- 작업 완료 보고에는 다음 항목을 포함한다: 수정 내용, 테스트 결과, 커밋 해시, 커밋 메시지, 푸시 결과.
- app/web 중 한쪽의 텍스트, 화면, 공통 기능을 수정할 때 다른 한쪽에도 같은 기능이 있으면 함께 동기화한다. 한쪽에만 가능한 기능은 제외하고 이유를 보고한다.

## 문서 관리 정책
- 모든 문서는 CLAUDE.md 하나로 관리
- README.md, CHANGELOG.md 별도 생성 금지
- 변경 이력은 아래 Changelog 섹션에 날짜별 누적

---

## Changelog

### 2026-01-07

#### UI / UX
- 여행 상세 화면 상하 여백 축소로 정보 밀도 개선
- 동행자 관리 버튼을 동행자 요약 영역 옆으로 이동
- 정산 요약 가시성 강화 (총 지출 하단 요약 영역 추가)
- 일정 수정 다이얼로그 UI 자연스럽게 개선
- 동행자 관리 모달 스크롤 불가 문제 수정

#### 기능 개선
- 지출 목록에 대표 결제자 표시
- 지출 수정 저장 시 404 오류 수정 (API 경로/메서드 정합성)
- 여행 상세에서 일정(시작일/종료일) 수정 가능

#### 동행자 / 친구 관리
- '참가자' 용어를 '동행자'로 전면 통일
- 동행자 입력 시 전화번호/이메일 유효성 검사 추가
- 전화번호 저장 시 숫자만 저장하도록 정규화
- 동행자 추가/삭제 후 '내 여행' 탭 즉시 반영
- 친구 관리 수정/삭제 버튼 UI 개선
- 친구 목록에서 동행자 추가 기능 제공
- 이미 등록된 동행자는 추가 불가 처리 및 "이미 등록됨" 표시

---

### 2026-01-08

#### 버그 수정
- '내 여행'과 여행 상세 간 동행자 수 불일치 오류 수정
  - delete_yn='N' 기준으로 집계 통일
  - owner 포함 기준 통일
  - Front 캐시 invalidate 보강

#### UI 개선
- 동행자 관리 바텀시트/모달 스크롤 정상화
- 키보드 노출 시 하단 영역 가림 현상 수정

#### 문서 정책
- 모든 md 파일을 CLAUDE.md로 통합

#### 기능 개선
- 여행 일정 변경 시 지출 이력 존재 구간 변경 금지
  - 지출 날짜가 새 기간 밖으로 밀려나는 변경 차단
  - "일정 변경 불가" 얼럿 다이얼로그 표시
  - Front/Backend 이중 검증으로 데이터 무결성 보장
- 동행자 추가 시 친구 목록에서 선택 기능
  - "친구에서 추가" 버튼 추가
  - 친구 검색 (이름/전화번호/이메일)
  - 이미 등록된 동행자는 "이미 등록됨" 표시 및 선택 불가
  - 선택 즉시 동행자로 추가
- 지출 목록 삭제/수정 UX 개선
  - Swipe 액션: 좌측 수정(파란색), 우측 삭제(빨간색)
  - 삭제 시 확인 다이얼로그 표시
  - 섹션 헤더에 "지출 추가" 버튼 추가
  - Empty state에 "첫 지출 추가하기" 버튼 추가

---

### 2026-01-10

#### 버그 수정
- 정산 대상 0원 동행자 표시 불일치 수정
  - "정산 방법" 섹션에 "정산 완료 동행자" 영역 추가
  - 0원 동행자도 정산 대상에 명시적으로 표시
  - 여행상세/정산/정산방법 간 동행자 기준 일관성 보장
- 여행 0건일 때 '새 여행' 버튼 중복 노출 수정
  - 여행 0건: Empty State 버튼만 노출, FAB 숨김
  - 여행 1건 이상: FAB만 노출, Empty State 숨김

#### 개발자 도구
- 데이터 초기화 기능 추가 (앱 최초 설치 상태 복원)
  - 개발/테스트 전용 디버그 메뉴 추가 (kDebugMode에서만 노출)
  - 2단계 확인 다이얼로그 (데이터 삭제 경고 → 최종 확인)
  - DELETE 방식 사용 (TRUNCATE/DROP 절대 금지)
  - 현재 데이터 통계 조회 기능
  - DevRepository, DevProvider 추가

---

### 2026-01-17

#### 인증 / 보안
- 로그인 전 보호 API 호출 차단
  - TripProvider에서 미인증 시 빈 리스트 반환 (API 호출 안 함)
  - tripDetailProvider, settlementProvider: 미인증 시 "로그인 필요" 에러
  - 401 에러 스팸 방지: 토큰 없으면 조용히 넘어감

- macOS SecureStorage Keychain -34018 에러 대응
  - DEV 모드: in-memory 폴백 (앱 재실행 시 토큰 소실)
  - 릴리즈 모드: 명확한 에러 메시지 throw
  - `[SecureStorage] fallback_to_memory due to -34018` 로그

- 회원가입/로그인 API 호출 추적 로그 강화
  - `### SIGNUP_BTN_CLICK ###`, `### SIGNUP_CALL_START/DONE/FAIL ###`
  - `### HTTP_REQ/RES/ERR ###` (Dio 인터셉터)
  - 백엔드: `### SIGNUP_HIT ### uri=/api/auth/signup id=xxx email=xxx`
  - JwtAuthenticationFilter: /auth 경로 이중 안전장치

#### macOS 실행 문제 해결
- macOS "Failed to foreground app; open returned 1" 자동 진단 및 복구
  - `tools/macos_launch_fix.sh` 스크립트 추가
  - 앱 실행 여부 확인 → AppleScript activate 시도 → 실패 시 프로세스 종료
  - 원인 진단: already_running, crash_exit, launchservices_cache, focus_permission
  - `[LAUNCH_DIAG] running=true/false pid=xxx` 형식 로그

---

### 2026-02-07

#### 🔄 주요 아키텍처 변경: Room 기반 시스템으로 전환

**Member 기반 인증 시스템 → Room 기반 시스템 (회원가입/로그인 제거)**

##### Backend 변경사항

**새로운 Entity 및 핵심 로직**
- `Room` 엔티티 추가
  - roomCode: 6자리 영숫자 (O/0, I/l/1 제외, 대소문자 구분 없음)
  - entryPin: 6자리 숫자 (친구들과 공유)
  - closePin: 6자리 숫자 (방장 전용, 조기 종료용)
  - expiryDays: 1/3/7/14/30일 (생성 시 선택, 연장만 가능)
  - status: ACTIVE, CLOSED, EXPIRED
  - failedAttempts, lockedUntil: PIN 보안 (5회 실패 시 30분 잠금)

**Room 관리 기능**
- RoomCodeGenerator: 충돌 방지 코드 생성 유틸
- RoomService: 방 생성/인증/연장/종료 로직
- RoomController: `/api/rooms` REST API
  - POST `/rooms`: 방 생성 (title, entryPin, closePin, expiryDays)
  - POST `/rooms/auth`: 방 입장 인증 (roomCode, pin, nickname?)
  - GET `/rooms/{roomCode}`: 방 정보 조회
  - PATCH `/rooms/{roomCode}/extend`: 만료일 연장 (단축 불가)
  - POST `/rooms/{roomCode}/close`: 방 조기 종료 (closePin 필요)

**JWT 토큰 시스템 수정**
- room 타입 토큰 추가: `{type: "room", roomId, roomCode, nickname?, exp}`
- 방 만료일에 맞춰 토큰 만료 설정
- JwtAuthenticationFilter: room 타입 토큰 처리 추가

**자동 만료 스케줄러**
- RoomCleanupScheduler: 매일 자정 실행
- ACTIVE 상태 중 expiresAt 지난 방 자동 EXPIRED 처리

**Entity 관계 변경**
- Participant: user/friend 필드 제거 → room 필드 추가
- 방 생성 시 creator Participant 자동 생성

##### Frontend 변경사항

**새로운 화면 및 플로우**
- `RoomHomeScreen`: 앱 시작 화면
  - "새 방 만들기" / "방 입장하기" 선택
  - 사용 방법 안내
- `CreateRoomScreen`: 방 생성 화면
  - 방 제목, 입장 PIN, 종료 PIN, 닉네임(선택), 만료 기간 입력
  - 생성 성공 시 entryInfo(친구 공유용) 및 closePin(방장 보관용) 표시
  - ⚠️ 종료 PIN 분실 경고
- `JoinRoomScreen`: 방 입장 화면
  - 방 코드(6자리), PIN(6자리), 닉네임(선택) 입력
  - 인증 실패/방 잠김 에러 처리

**데이터 모델 및 Repository**
- `Room` 모델: roomId, title, roomCode, status, daysRemaining, isActive, isExpired, isClosed
  - `daysRemainingText`: "D-N", "오늘 만료", "종료됨" 등 표시
- `RoomCreateRequest/Response`, `RoomAuthRequest/Response`
- `RoomRepository`: createRoom, authenticateRoom, getRoomByCode, extendExpiresAt, closeRoom
- `RoomProvider`: roomRepositoryProvider, currentRoomProvider, currentRoomCodeProvider

**라우팅 변경**
- `/create-room`: 방 생성 화면
- `/join-room`: 방 입장 화면
- `/room/:roomCode`: 방 상세 화면 (TODO: 구현 예정)
- 인증 리다이렉트 로직 제거
- 홈 화면: TripListScreen → RoomHomeScreen
- 하단 네비게이션: "트립" → "홈"

**UI/UX 변경**
- 로그아웃 메뉴 제거
- 회원 정보 표시 제거
- 앱 시작 시 인증 체크 제거

##### 마이그레이션 상태
- ⚠️ Flyway V14 마이그레이션 임시 비활성화 (스키마 변경 작업 필요)
- Backend API 테스트 완료 (방 생성/인증 정상 동작)
- Frontend 기본 플로우 구현 완료
- 기존 Trip 관련 화면들 Room 컨텍스트로 전환 작업 예정

---

### 2026-02-07 (추가 업데이트)

#### Room-Trip 통합 완료

**Backend 변경사항**
- Room 엔티티에 Trip 참조 추가 (`@ManyToOne` 관계)
  - Room 생성 시 자동으로 Trip 생성
  - Trip 생성 → Room 생성 → Participant 추가 (Room, Trip 모두 연결)
  - RoomCreateResponse, RoomResponse에 tripId 필드 추가
- Friend 시스템 Member 의존성 제거
  - `ownerMember`, `friendMember`, `friendId`, `matchedYn` 필드 제거
  - 전역 친구 목록으로 변경 (모든 방에서 공유 가능)
  - FriendRepository: Member 관련 쿼리 메서드 제거
  - FriendService: Member 파라미터 제거, 단순화
  - FriendController: 인증 불필요 (@AuthenticationPrincipal 제거)
  - Friend API 공개 (SecurityConfig에서 permitAll)

**Frontend 변경사항**
- RoomDetailScreen 구현 완료
  - 방 정보 표시 (코드, 상태, 만료일, 참여자 수)
  - 기존 Trip 기능 연결
    - 지출 관리 → `/trip/{tripId}`
    - 정산하기 → `/trip/{tripId}/settlement`
    - 통계 보기 → `/trip/{tripId}/statistics` (준비 중)
  - 방 설정 (만료일 연장, 방 종료)
- CreateRoomScreen 개선
  - 만료일 선택: 1/3/7/14/30일 + "기타" 옵션 추가
  - "기타" 선택 시 1-365일 직접 입력 가능
  - 방 생성 후 자동 인증 및 토큰 저장
  - 에러 메시지 복사 가능하도록 AlertDialog + SelectableText 사용
- JoinRoomScreen 개선
  - 방 입장 후 자동 토큰 저장
  - 에러 메시지 복사 가능

**UX 개선**
- 에러 메시지 UX 개선
  - SnackBar → AlertDialog로 변경
  - SelectableText 사용으로 에러 내용 복사 가능
  - 디버깅 및 사용자 지원 용이

**테스트 데이터**
- 더미 친구 3명 추가 (철수, 영희, 영수)
  - 친구 목록에서 동행자 추가 기능 테스트용

**기술 변경**
- Hibernate ddl-auto: update 모드 사용 (Flyway 비활성화)
- 스키마 변경 자동 적용 (개발 편의성)

---

### 2026-02-08

#### 개인 PIN 시스템 및 동행자 구조 개편

**Backend (Flyway V15 마이그레이션)**
- `participants.phone`, `participants.email` 컬럼 제거
- `participants.personal_pin_hash` VARCHAR(255) 추가
- `expenses.creator_participant_id` FK 추가 (지출 생성자 추적)

**동행자 (Participant)**
- phone/email 필드 완전 제거
- personalPinHash: BCrypt 해시, 방 입장 시 설정
- find-or-create 패턴: 동일 닉네임+PIN이면 재사용

**방 입장 (RoomAuth)**
- `personalPin`: 4자리 숫자 추가 (본인 지출 수정/삭제 시 사용)
- 방장의 personalPin = closePin (별도 PIN 불필요)
- JWT에 `participantId` claim 추가

**지출 소유권 검증**
- 지출 생성 시 creatorParticipantId 저장 (JWT에서 추출)
- 지출 수정/삭제 시 personalPin으로 소유권 확인
- 레거시 지출(creatorParticipant null)은 PIN 검증 스킵

**시스템 마스터 코드**
- GET `/api/admin/rooms` - X-Master-Code 헤더로 인증
- 모든 방 목록 조회 (roomId, title, roomCode, status, participantCount 등)
- master-code: `application.yml` `admin.master-code`에 설정

**Frontend**
- `SecureStorage`: participantId, personalPin 저장/조회 추가
- `JoinRoomScreen`: 개인 PIN(4자리) 입력 필드 추가
- `CreateRoomScreen`: closePin을 personalPin으로 자동 사용
- `EditExpenseScreen`: 수정/삭제 전 개인 PIN 확인 다이얼로그
- `trip_detail_screen.dart`: 지출 삭제 전 개인 PIN 확인
- 동행자 폼에서 phone/email 입력 필드 완전 제거
- 친구 검색을 이름 전용으로 변경
- `AdminScreen`: 마스터 코드 입력 → 전체 방 목록 조회 (`/admin` 라우트)
- `AdminRoom` 모델: room.dart에 추가
- `RoomRepository.getAdminRooms()`: X-Master-Code 헤더 포함 API 호출
