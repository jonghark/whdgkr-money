import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:whdgkr/core/theme/app_theme.dart';
import 'package:whdgkr/core/storage/secure_storage.dart';
import 'package:whdgkr/data/models/room.dart';
import 'package:whdgkr/presentation/providers/room_provider.dart';

class JoinRoomScreen extends ConsumerStatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  ConsumerState<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends ConsumerState<JoinRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomCodeController = TextEditingController();
  final _pinController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _personalPinController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _roomCodeController.dispose();
    _pinController.dispose();
    _nicknameController.dispose();
    _personalPinController.dispose();
    super.dispose();
  }

  Future<void> _joinRoom() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(roomRepositoryProvider);
      final request = RoomAuthRequest(
        roomCode: _roomCodeController.text.trim().toUpperCase(),
        pin: _pinController.text.trim(),
        nickname: _nicknameController.text.trim().isNotEmpty
            ? _nicknameController.text.trim()
            : null,
        personalPin: _personalPinController.text.trim(),
      );

      final response = await repository.authenticateRoom(request);

      if (!mounted) return;

      // 토큰 저장
      await SecureStorage.saveTokens(
        accessToken: response.token,
        refreshToken: response.token,
      );

      // 개인 PIN 정보 저장
      if (response.participantId != null) {
        await SecureStorage.saveParticipantInfo(
          participantId: response.participantId!,
          personalPin: _personalPinController.text.trim(),
        );
      }

      // Store current room info
      ref.read(currentRoomProvider.notifier).state = response.room;
      ref.read(currentRoomCodeProvider.notifier).state = response.room.roomCode;

      if (!mounted) return;

      // 입장한 방으로 이동
      context.go('/room/${response.room.roomCode}');
    } catch (e) {
      if (!mounted) return;

      String errorMessage = 'PIN이 일치하지 않습니다';

      if (e.toString().contains('404')) {
        errorMessage = '존재하지 않는 방입니다';
      } else if (e.toString().contains('423')) {
        errorMessage = 'PIN 입력 실패 횟수 초과로 일시적으로 잠겼습니다';
      }

      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 8),
              Text(errorMessage),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '상세 오류:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  e.toString(),
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('방 입장하기', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),

                // Room Code
                TextFormField(
                  controller: _roomCodeController,
                  decoration: const InputDecoration(
                    labelText: '방 코드 (6자리)',
                    hintText: 'VE7MX7',
                    border: OutlineInputBorder(),
                    helperText: '친구에게 받은 방 코드',
                  ),
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                    LengthLimitingTextInputFormatter(6),
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      return newValue.copyWith(
                        text: newValue.text.toUpperCase(),
                      );
                    }),
                  ],
                  validator: (value) {
                    if (value == null || value.length != 6) {
                      return '6자리 코드를 입력해주세요';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Entry PIN
                TextFormField(
                  controller: _pinController,
                  decoration: const InputDecoration(
                    labelText: '입장 PIN (6자리 숫자)',
                    hintText: '123456',
                    border: OutlineInputBorder(),
                    helperText: '친구에게 받은 PIN',
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (value) {
                    if (value == null || value.length != 6) {
                      return '6자리 숫자를 입력해주세요';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Nickname
                TextFormField(
                  controller: _nicknameController,
                  decoration: const InputDecoration(
                    labelText: '닉네임',
                    hintText: '영희',
                    border: OutlineInputBorder(),
                    helperText: '지출 추가 시 표시될 이름',
                  ),
                ),
                const SizedBox(height: 16),

                // Personal PIN
                TextFormField(
                  controller: _personalPinController,
                  decoration: const InputDecoration(
                    labelText: '개인 PIN (4자리 숫자)',
                    hintText: '1234',
                    border: OutlineInputBorder(),
                    helperText: '내 지출 수정/삭제 시 사용하는 개인 비밀번호',
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  validator: (value) {
                    if (value == null || value.length != 4) {
                      return '4자리 숫자를 입력해주세요';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // Join Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _joinRoom,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('입장하기', style: TextStyle(fontSize: 16)),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '방 입장 방법',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '1. 방장에게 방 코드와 입장 PIN을 받으세요\n'
                        '2. 닉네임과 개인 PIN을 설정하세요\n'
                        '3. 개인 PIN은 내 지출을 수정/삭제할 때 사용합니다\n'
                        '4. 개인 PIN은 반드시 기억해두세요',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
