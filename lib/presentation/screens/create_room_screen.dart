import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:whdgkr/core/theme/app_theme.dart';
import 'package:whdgkr/core/storage/secure_storage.dart';
import 'package:whdgkr/data/models/room.dart';
import 'package:whdgkr/presentation/providers/room_provider.dart';

class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _entryPinController = TextEditingController();
  final _closePinController = TextEditingController();
  final _nicknameController = TextEditingController();

  int _selectedExpiryDays = 7;
  bool _isLoading = false;
  bool _isCustomExpiry = false;
  final _customDaysController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _entryPinController.dispose();
    _closePinController.dispose();
    _nicknameController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(roomRepositoryProvider);
      final expiryDays = _isCustomExpiry
          ? int.parse(_customDaysController.text.trim())
          : _selectedExpiryDays;

      final request = RoomCreateRequest(
        title: _titleController.text.trim(),
        entryPin: _entryPinController.text.trim(),
        closePin: _closePinController.text.trim(),
        expiryDays: expiryDays,
        creatorNickname: _nicknameController.text.trim().isNotEmpty
            ? _nicknameController.text.trim()
            : null,
      );

      final response = await repository.createRoom(request);

      if (!mounted) return;

      // 방 생성 후 자동으로 인증해서 토큰 받기 (closePin을 개인 PIN으로 사용)
      final authRequest = RoomAuthRequest(
        roomCode: response.roomCode,
        pin: request.entryPin,
        nickname: request.creatorNickname,
        personalPin: request.closePin,
      );
      final authResponse = await repository.authenticateRoom(authRequest);

      // 토큰 저장
      await SecureStorage.saveTokens(
        accessToken: authResponse.token,
        refreshToken: authResponse.token,
      );

      // 개인 PIN 정보 저장 (방장: closePin = 개인 PIN)
      if (authResponse.participantId != null) {
        await SecureStorage.saveParticipantInfo(
          participantId: authResponse.participantId!,
          personalPin: request.closePin,
        );
      }

      if (!mounted) return;

      // 생성 결과 다이얼로그 표시
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('방 생성 완료!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('방 제목: ${response.title}'),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                '입장 정보 (친구에게 공유하세요)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SelectableText(
                response.entryInfo,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                '종료 PIN (방장만 보관)',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 8),
              SelectableText(
                response.closePin,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '⚠️ 종료 PIN을 분실하면 방을 조기 종료할 수 없습니다!',
                style: TextStyle(fontSize: 12, color: Colors.red),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // 생성한 방으로 입장
                context.go('/room/${response.roomCode}');
              },
              child: const Text('방 입장하기'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // 에러 다이얼로그로 표시 (복사 가능)
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              SizedBox(width: 8),
              Text('방 생성 실패'),
            ],
          ),
          content: SingleChildScrollView(
            child: SelectableText(
              e.toString(),
              style: const TextStyle(fontSize: 12),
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
        title: const Text('새 방 만들기',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 방 제목
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: '방 제목',
                    hintText: '제주도 여행',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '방 제목을 입력해주세요';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 입장 PIN
                TextFormField(
                  controller: _entryPinController,
                  decoration: const InputDecoration(
                    labelText: '입장 PIN (6자리 숫자)',
                    hintText: '123456',
                    border: OutlineInputBorder(),
                    helperText: '친구들과 공유할 PIN',
                  ),
                  keyboardType: TextInputType.number,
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

                // 종료 PIN
                TextFormField(
                  controller: _closePinController,
                  decoration: const InputDecoration(
                    labelText: '종료 PIN (6자리 숫자)',
                    hintText: '654321',
                    border: OutlineInputBorder(),
                    helperText: '방장만 보관하는 종료용 PIN',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (value) {
                    if (value == null || value.length != 6) {
                      return '6자리 숫자를 입력해주세요';
                    }
                    if (value == _entryPinController.text) {
                      return '입장 PIN과 다르게 설정해주세요';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 닉네임 (옵션)
                TextFormField(
                  controller: _nicknameController,
                  decoration: const InputDecoration(
                    labelText: '닉네임 (선택)',
                    hintText: '철수',
                    border: OutlineInputBorder(),
                    helperText: '지출 추가 시 표시될 이름',
                  ),
                ),
                const SizedBox(height: 24),

                // 만료 기간 선택
                const Text(
                  '만료 기간 (생성 후 수정 불가)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('1일')),
                    ButtonSegment(value: 3, label: Text('3일')),
                    ButtonSegment(value: 7, label: Text('7일')),
                    ButtonSegment(value: 14, label: Text('14일')),
                    ButtonSegment(value: 30, label: Text('30일')),
                    ButtonSegment(value: 0, label: Text('기타')),
                  ],
                  selected: {_isCustomExpiry ? 0 : _selectedExpiryDays},
                  onSelectionChanged: (Set<int> selected) {
                    setState(() {
                      if (selected.first == 0) {
                        _isCustomExpiry = true;
                      } else {
                        _isCustomExpiry = false;
                        _selectedExpiryDays = selected.first;
                      }
                    });
                  },
                ),
                const SizedBox(height: 8),
                if (_isCustomExpiry)
                  TextFormField(
                    controller: _customDaysController,
                    decoration: const InputDecoration(
                      labelText: '만료 일수',
                      hintText: '60',
                      border: OutlineInputBorder(),
                      helperText: '1일 ~ 365일 사이로 입력',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '만료 일수를 입력해주세요';
                      }
                      final days = int.tryParse(value);
                      if (days == null || days < 1 || days > 365) {
                        return '1일 ~ 365일 사이로 입력해주세요';
                      }
                      return null;
                    },
                  )
                else
                  Text(
                    '선택: $_selectedExpiryDays일 후 자동 만료',
                    style: const TextStyle(color: Colors.grey),
                  ),
                const SizedBox(height: 32),

                // 생성 버튼
                ElevatedButton(
                  onPressed: _isLoading ? null : _createRoom,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('방 만들기', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
