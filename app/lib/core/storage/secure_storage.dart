import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _participantIdKey = 'participant_id';
  static const _personalPinKey = 'personal_pin';

  // DEV 모드 폴백용 in-memory 저장소 (macOS -34018 대응)
  static final Map<String, String> _memoryFallback = {};
  static bool _useFallback = false;

  static bool _isKeychainError(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    return errorStr.contains('-34018') || errorStr.contains('keychain');
  }

  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    if (_useFallback) {
      _memoryFallback[_accessTokenKey] = accessToken;
      _memoryFallback[_refreshTokenKey] = refreshToken;
      return;
    }

    try {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    } catch (e) {
      if (_isKeychainError(e)) {
        if (kDebugMode) {
          // DEV: in-memory 폴백
          debugPrint('[SecureStorage] fallback_to_memory due to -34018');
          _useFallback = true;
          _memoryFallback[_accessTokenKey] = accessToken;
          _memoryFallback[_refreshTokenKey] = refreshToken;
        } else {
          // 릴리즈: 에러 throw
          throw Exception('macOS 키체인 권한 문제로 로그인 정보를 저장할 수 없습니다.');
        }
      } else {
        debugPrint('[SecureStorage] saveTokens failed: $e');
        rethrow;
      }
    }
  }

  static Future<void> saveParticipantInfo({
    required int participantId,
    required String personalPin,
  }) async {
    if (_useFallback) {
      _memoryFallback[_participantIdKey] = participantId.toString();
      _memoryFallback[_personalPinKey] = personalPin;
      return;
    }

    try {
      await _storage.write(
          key: _participantIdKey, value: participantId.toString());
      await _storage.write(key: _personalPinKey, value: personalPin);
    } catch (e) {
      if (_isKeychainError(e) && kDebugMode) {
        debugPrint('[SecureStorage] fallback_to_memory due to -34018');
        _useFallback = true;
        _memoryFallback[_participantIdKey] = participantId.toString();
        _memoryFallback[_personalPinKey] = personalPin;
      } else {
        debugPrint('[SecureStorage] saveParticipantInfo failed: $e');
      }
    }
  }

  static Future<int?> getParticipantId() async {
    final value = await _readKey(_participantIdKey);
    return value != null ? int.tryParse(value) : null;
  }

  static Future<String?> getPersonalPin() async {
    return _readKey(_personalPinKey);
  }

  static Future<String?> getAccessToken() async {
    if (_useFallback) {
      return _memoryFallback[_accessTokenKey];
    }

    try {
      return await _storage.read(key: _accessTokenKey);
    } catch (e) {
      if (_isKeychainError(e) && kDebugMode) {
        debugPrint('[SecureStorage] fallback_to_memory due to -34018');
        _useFallback = true;
        return _memoryFallback[_accessTokenKey];
      }
      debugPrint('[SecureStorage] getAccessToken failed: $e');
      return null;
    }
  }

  static Future<String?> getRefreshToken() async {
    if (_useFallback) {
      return _memoryFallback[_refreshTokenKey];
    }

    try {
      return await _storage.read(key: _refreshTokenKey);
    } catch (e) {
      if (_isKeychainError(e) && kDebugMode) {
        debugPrint('[SecureStorage] fallback_to_memory due to -34018');
        _useFallback = true;
        return _memoryFallback[_refreshTokenKey];
      }
      debugPrint('[SecureStorage] getRefreshToken failed: $e');
      return null;
    }
  }

  static Future<void> clearTokens() async {
    if (_useFallback) {
      _memoryFallback.clear();
      return;
    }

    try {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _participantIdKey);
      await _storage.delete(key: _personalPinKey);
    } catch (e) {
      if (_isKeychainError(e) && kDebugMode) {
        debugPrint('[SecureStorage] fallback_to_memory due to -34018');
        _useFallback = true;
        _memoryFallback.clear();
      } else {
        debugPrint('[SecureStorage] clearTokens failed: $e');
      }
    }
  }

  static Future<bool> hasTokens() async {
    try {
      final accessToken = await getAccessToken();
      return accessToken != null && accessToken.isNotEmpty;
    } catch (e) {
      debugPrint('[SecureStorage] hasTokens failed: $e');
      return false;
    }
  }

  static Future<String?> _readKey(String key) async {
    if (_useFallback) {
      return _memoryFallback[key];
    }
    try {
      return await _storage.read(key: key);
    } catch (e) {
      if (_isKeychainError(e) && kDebugMode) {
        _useFallback = true;
        return _memoryFallback[key];
      }
      return null;
    }
  }
}
