import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whdgkr/core/network/api_client.dart';
import 'package:whdgkr/data/models/trip.dart';
import 'package:whdgkr/data/models/settlement.dart';
import 'package:whdgkr/data/models/statistics.dart';
import 'package:whdgkr/data/repositories/trip_repository.dart';

final apiClientProvider = Provider((ref) => ApiClient());

final tripRepositoryProvider = Provider((ref) {
  return TripRepository(ref.watch(apiClientProvider));
});

final tripsProvider = FutureProvider<List<Trip>>((ref) async {
  // Room 기반 시스템 - 인증 체크 불필요
  final repository = ref.watch(tripRepositoryProvider);
  return repository.getAllTrips();
});

final matchedTripsProvider = FutureProvider<List<Trip>>((ref) async {
  // Room 기반 시스템 - 인증 체크 불필요
  final repository = ref.watch(tripRepositoryProvider);
  return repository.getMatchedTrips();
});

final tripDetailProvider =
    FutureProvider.family<Trip, int>((ref, tripId) async {
  // Room 기반 시스템 - 인증 체크 불필요
  final repository = ref.watch(tripRepositoryProvider);
  return repository.getTripById(tripId);
});

/// 정산 데이터 Provider - 모든 화면에서 공통으로 사용
final settlementProvider =
    FutureProvider.family<Settlement, int>((ref, tripId) async {
  // Room 기반 시스템 - 인증 체크 불필요
  final repository = ref.watch(tripRepositoryProvider);
  return repository.getSettlement(tripId);
});

/// 통계 데이터 Provider
final statisticsProvider =
    FutureProvider.family<Statistics, int>((ref, tripId) async {
  // Room 기반 시스템 - 인증 체크 불필요
  final repository = ref.watch(tripRepositoryProvider);
  return repository.getStatistics(tripId);
});
