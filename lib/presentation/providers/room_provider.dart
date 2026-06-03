import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whdgkr/data/models/room.dart';
import 'package:whdgkr/data/repositories/room_repository.dart';
import 'package:whdgkr/presentation/providers/trip_provider.dart';

final roomRepositoryProvider = Provider((ref) {
  return RoomRepository(ref.watch(apiClientProvider));
});

// 현재 입장한 방 정보를 저장하는 Provider
final currentRoomProvider = StateProvider<Room?>((ref) => null);

// 현재 방 코드를 저장하는 Provider
final currentRoomCodeProvider = StateProvider<String?>((ref) => null);

// Room 조회 Provider
final roomProvider = FutureProvider.family<Room, String>((ref, roomCode) async {
  final repository = ref.watch(roomRepositoryProvider);
  return repository.getRoomByCode(roomCode);
});
