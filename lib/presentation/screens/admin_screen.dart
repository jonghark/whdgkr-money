import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:whdgkr/core/theme/app_theme.dart';
import 'package:whdgkr/data/models/room.dart';
import 'package:whdgkr/presentation/providers/room_provider.dart';

extension AdminRoomDisplay on AdminRoom {
  String get statusLabel {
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

  Color get statusColor {
    switch (status) {
      case 'ACTIVE':
        return AppTheme.positiveGreen;
      case 'CLOSED':
        return Colors.orange;
      case 'EXPIRED':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final _masterCodeController =
      TextEditingController(text: 'TRIPSPLITE_ADMIN_2026');
  List<AdminRoom>? _rooms;
  bool _isLoading = false;
  String? _error;

  final _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  @override
  void dispose() {
    _masterCodeController.dispose();
    super.dispose();
  }

  Future<void> _fetchRooms() async {
    final code = _masterCodeController.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repository = ref.read(roomRepositoryProvider);
      final rooms = await repository.getAdminRooms(code);
      setState(() {
        _rooms = rooms;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('시스템 관리자',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _masterCodeController,
                      decoration: const InputDecoration(
                        labelText: '마스터 코드',
                        hintText: 'TRIPSPLITE_ADMIN_2026',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      obscureText: true,
                      onSubmitted: (_) => _fetchRooms(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _fetchRooms,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('조회'),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: const TextStyle(color: Colors.red, fontSize: 12)),
              ],
              if (_rooms != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '전체 방 ${_rooms!.length}개',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const Spacer(),
                    Text(
                      '활성: ${_rooms!.where((r) => r.status == 'ACTIVE').length}  '
                      '종료: ${_rooms!.where((r) => r.status == 'CLOSED').length}  '
                      '만료: ${_rooms!.where((r) => r.status == 'EXPIRED').length}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: _rooms!.length,
                    itemBuilder: (context, index) {
                      final room = _rooms![index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push('/room/${room.roomCode}'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            room.title,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: room.statusColor
                                                  .withOpacity(0.15),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              room.statusLabel,
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  color: room.statusColor,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '코드: ${room.roomCode}  |  동행자: ${room.participantCount}명',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600]),
                                      ),
                                      if (room.createdAt != null)
                                        Text(
                                          '생성: ${_dateFormat.format(room.createdAt!.toLocal())}',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey[500]),
                                        ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '#${room.roomId}',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[400]),
                                    ),
                                    Text(
                                      '${room.expiryDays}일',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[500]),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              if (_rooms == null && !_isLoading && _error == null)
                const Expanded(
                  child: Center(
                    child: Text(
                      '마스터 코드를 입력하고 조회하세요',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
