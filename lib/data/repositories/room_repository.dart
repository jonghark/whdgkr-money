import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:whdgkr/core/network/api_client.dart';
import 'package:whdgkr/data/models/room.dart';

class RoomRepository {
  final ApiClient _apiClient;

  RoomRepository(this._apiClient);

  void _logError(String method, dynamic error, [StackTrace? stackTrace]) {
    debugPrint('------------------------------------------');
    debugPrint('[RoomRepository.$method] Error');
    debugPrint('Error: $error');
    if (stackTrace != null) {
      debugPrint('StackTrace: $stackTrace');
    }
    debugPrint('------------------------------------------');
  }

  Future<RoomCreateResponse> createRoom(RoomCreateRequest request) async {
    try {
      debugPrint('[RoomRepository.createRoom] API call: ${request.toJson()}');
      final response =
          await _apiClient.dio.post('/rooms', data: request.toJson());
      debugPrint('[RoomRepository.createRoom] Success: ${response.data}');
      return RoomCreateResponse.fromJson(response.data);
    } catch (e, stackTrace) {
      _logError('createRoom', e, stackTrace);
      throw Exception('Failed to create room: $e');
    }
  }

  Future<RoomAuthResponse> authenticateRoom(RoomAuthRequest request) async {
    try {
      debugPrint(
          '[RoomRepository.authenticateRoom] API call: roomCode=${request.roomCode}');
      final response =
          await _apiClient.dio.post('/rooms/auth', data: request.toJson());
      debugPrint('[RoomRepository.authenticateRoom] Success');
      return RoomAuthResponse.fromJson(response.data);
    } catch (e, stackTrace) {
      _logError('authenticateRoom', e, stackTrace);
      throw Exception('Failed to authenticate room: $e');
    }
  }

  Future<Room> getRoomByCode(String roomCode) async {
    try {
      debugPrint('[RoomRepository.getRoomByCode] API call: roomCode=$roomCode');
      final response = await _apiClient.dio.get('/rooms/$roomCode');
      debugPrint('[RoomRepository.getRoomByCode] Success: ${response.data}');
      return Room.fromJson(response.data);
    } catch (e, stackTrace) {
      _logError('getRoomByCode', e, stackTrace);
      throw Exception('Failed to get room: $e');
    }
  }

  Future<Room> extendExpiresAt(String roomCode, DateTime newExpiresAt) async {
    try {
      debugPrint(
          '[RoomRepository.extendExpiresAt] API call: roomCode=$roomCode, newExpiresAt=$newExpiresAt');
      final response = await _apiClient.dio.patch(
        '/rooms/$roomCode/extend',
        data: {'newExpiresAt': newExpiresAt.toIso8601String()},
      );
      debugPrint('[RoomRepository.extendExpiresAt] Success: ${response.data}');
      return Room.fromJson(response.data);
    } catch (e, stackTrace) {
      _logError('extendExpiresAt', e, stackTrace);
      throw Exception('Failed to extend expires at: $e');
    }
  }

  Future<List<AdminRoom>> getAdminRooms(String masterCode) async {
    try {
      debugPrint('[RoomRepository.getAdminRooms] API call');
      final response = await _apiClient.dio.get(
        '/admin/rooms',
        options: Options(headers: {'X-Master-Code': masterCode}),
      );
      debugPrint('[RoomRepository.getAdminRooms] Success: ${response.data}');
      return (response.data as List)
          .map((r) => AdminRoom.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e, stackTrace) {
      _logError('getAdminRooms', e, stackTrace);
      throw Exception('Failed to get admin rooms: $e');
    }
  }

  Future<Room> closeRoom(String roomCode, String closePin) async {
    try {
      debugPrint('[RoomRepository.closeRoom] API call: roomCode=$roomCode');
      final response = await _apiClient.dio.post(
        '/rooms/$roomCode/close',
        data: {'closePin': closePin},
      );
      debugPrint('[RoomRepository.closeRoom] Success: ${response.data}');
      return Room.fromJson(response.data);
    } catch (e, stackTrace) {
      _logError('closeRoom', e, stackTrace);
      throw Exception('Failed to close room: $e');
    }
  }
}
