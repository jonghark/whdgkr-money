class Room {
  final int roomId;
  final int? tripId;
  final String title;
  final String roomCode;
  final int expiryDays;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? closedAt;
  final String status;
  final int daysRemaining;
  final bool isActive;
  final bool isExpired;
  final bool isClosed;

  Room({
    required this.roomId,
    this.tripId,
    required this.title,
    required this.roomCode,
    required this.expiryDays,
    required this.createdAt,
    required this.expiresAt,
    this.closedAt,
    required this.status,
    required this.daysRemaining,
    required this.isActive,
    required this.isExpired,
    required this.isClosed,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      roomId: json['roomId'] as int,
      tripId: json['tripId'] as int?,
      title: json['title'] as String,
      roomCode: json['roomCode'] as String,
      expiryDays: json['expiryDays'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'] as String)
          : null,
      status: json['status'] as String,
      daysRemaining: json['daysRemaining'] as int,
      isActive: json['isActive'] as bool,
      isExpired: json['isExpired'] as bool,
      isClosed: json['isClosed'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomId': roomId,
      'title': title,
      'roomCode': roomCode,
      'expiryDays': expiryDays,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
      'status': status,
      'daysRemaining': daysRemaining,
      'isActive': isActive,
      'isExpired': isExpired,
      'isClosed': isClosed,
    };
  }

  String get statusDisplayName {
    switch (status) {
      case 'ACTIVE':
        return '활성';
      case 'CLOSED':
        return '종료';
      case 'EXPIRED':
        return '만료';
      default:
        return status;
    }
  }

  String get daysRemainingText {
    if (isClosed) return '종료됨';
    if (isExpired) return '만료됨';
    if (daysRemaining == 0) return '오늘 만료';
    if (daysRemaining == 1) return '내일 만료';
    return 'D-$daysRemaining';
  }
}

class AdminRoom {
  final int roomId;
  final String title;
  final String roomCode;
  final String status;
  final int expiryDays;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? closedAt;
  final int participantCount;

  AdminRoom({
    required this.roomId,
    required this.title,
    required this.roomCode,
    required this.status,
    required this.expiryDays,
    this.createdAt,
    this.expiresAt,
    this.closedAt,
    required this.participantCount,
  });

  factory AdminRoom.fromJson(Map<String, dynamic> json) {
    return AdminRoom(
      roomId: json['roomId'] as int,
      title: json['title'] as String,
      roomCode: json['roomCode'] as String,
      status: json['status'] as String,
      expiryDays: json['expiryDays'] as int,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'] as String)
          : null,
      participantCount: (json['participantCount'] as num).toInt(),
    );
  }
}

class RoomCreateRequest {
  final String title;
  final String entryPin;
  final String closePin;
  final int expiryDays;
  final String? creatorNickname;

  RoomCreateRequest({
    required this.title,
    required this.entryPin,
    required this.closePin,
    required this.expiryDays,
    this.creatorNickname,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'entryPin': entryPin,
      'closePin': closePin,
      'expiryDays': expiryDays,
      if (creatorNickname != null) 'creatorNickname': creatorNickname,
    };
  }
}

class RoomCreateResponse {
  final int roomId;
  final int tripId;
  final String title;
  final String roomCode;
  final int expiryDays;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String entryInfo;
  final String closePin;

  RoomCreateResponse({
    required this.roomId,
    required this.tripId,
    required this.title,
    required this.roomCode,
    required this.expiryDays,
    required this.createdAt,
    required this.expiresAt,
    required this.entryInfo,
    required this.closePin,
  });

  factory RoomCreateResponse.fromJson(Map<String, dynamic> json) {
    return RoomCreateResponse(
      roomId: json['roomId'] as int,
      tripId: json['tripId'] as int,
      title: json['title'] as String,
      roomCode: json['roomCode'] as String,
      expiryDays: json['expiryDays'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      entryInfo: json['entryInfo'] as String,
      closePin: json['closePin'] as String,
    );
  }
}

class RoomAuthRequest {
  final String roomCode;
  final String pin;
  final String? nickname;
  final String personalPin;

  RoomAuthRequest({
    required this.roomCode,
    required this.pin,
    this.nickname,
    required this.personalPin,
  });

  Map<String, dynamic> toJson() {
    return {
      'roomCode': roomCode,
      'pin': pin,
      if (nickname != null) 'nickname': nickname,
      'personalPin': personalPin,
    };
  }
}

class RoomAuthResponse {
  final String token;
  final Room room;
  final int? participantId;

  RoomAuthResponse({
    required this.token,
    required this.room,
    this.participantId,
  });

  factory RoomAuthResponse.fromJson(Map<String, dynamic> json) {
    return RoomAuthResponse(
      token: json['token'] as String,
      room: Room.fromJson(json['room'] as Map<String, dynamic>),
      participantId: json['participantId'] as int?,
    );
  }
}
