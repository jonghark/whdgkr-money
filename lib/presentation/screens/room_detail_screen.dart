import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:whdgkr/core/theme/app_theme.dart';
import 'package:whdgkr/core/storage/secure_storage.dart';
import 'package:whdgkr/presentation/providers/room_provider.dart';

class RoomDetailScreen extends ConsumerWidget {
  final String roomCode;

  const RoomDetailScreen({super.key, required this.roomCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomAsync = ref.watch(roomProvider(roomCode));

    return Scaffold(
      appBar: AppBar(
        title:
            Text(roomCode, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'logout') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('방 나가기'),
                    content: const Text(
                        '현재 방에서 나가시겠습니까?\n다시 입장하려면 방 코드와 PIN이 필요합니다.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('취소'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                            foregroundColor: AppTheme.negativeRed),
                        child: const Text('나가기'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await SecureStorage.clearTokens();
                  if (context.mounted) {
                    context.go('/');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('방에서 나왔습니다'),
                          backgroundColor: AppTheme.positiveGreen),
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(children: [
                  Icon(Icons.logout, size: 20),
                  SizedBox(width: 8),
                  Text('방 나가기')
                ]),
              ),
            ],
          ),
        ],
      ),
      body: roomAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  '방 정보를 불러올 수 없습니다',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                SelectableText(
                  error.toString(),
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home),
                  label: const Text('홈으로 돌아가기'),
                ),
              ],
            ),
          ),
        ),
        data: (room) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Room Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.meeting_room,
                                color: AppTheme.primaryGreen),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                room.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _buildInfoRow('방 코드', room.roomCode, copyable: true),
                        const SizedBox(height: 8),
                        _buildInfoRow('상태', room.statusDisplayName),
                        const SizedBox(height: 8),
                        _buildInfoRow('남은 기간', room.daysRemainingText),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          '만료 예정',
                          '${room.expiresAt.year}-${room.expiresAt.month.toString().padLeft(2, '0')}-${room.expiresAt.day.toString().padLeft(2, '0')}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Actions
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '빠른 작업',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          leading: const Icon(Icons.receipt_long,
                              color: AppTheme.primaryGreen),
                          title: const Text('지출 관리'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            if (room.tripId != null) {
                              context.push('/trip/${room.tripId}');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Trip 정보를 찾을 수 없습니다')),
                              );
                            }
                          },
                        ),
                        const Divider(height: 8),
                        ListTile(
                          leading: const Icon(Icons.calculate,
                              color: AppTheme.primaryGreen),
                          title: const Text('정산하기'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            if (room.tripId != null) {
                              context.push('/trip/${room.tripId}/settlement');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Trip 정보를 찾을 수 없습니다')),
                              );
                            }
                          },
                        ),
                        const Divider(height: 8),
                        ListTile(
                          leading: const Icon(Icons.bar_chart,
                              color: AppTheme.primaryGreen),
                          title: const Text('통계 보기'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            if (room.tripId != null) {
                              context.push('/trip/${room.tripId}/statistics');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Trip 정보를 찾을 수 없습니다')),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Share Button
                ElevatedButton.icon(
                  onPressed: () {
                    _showShareDialog(context, room.roomCode);
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('방 공유하기'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 96),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool copyable = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
        Row(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (copyable) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: value));
                },
                child: const Icon(Icons.copy, size: 16, color: Colors.grey),
              ),
            ],
          ],
        ),
      ],
    );
  }

  void _showShareDialog(BuildContext context, String roomCode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('방 공유하기'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('친구들에게 아래 방 코드를 공유하세요:'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SelectableText(
                    roomCode,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: roomCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('방 코드가 복사되었습니다')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }
}
