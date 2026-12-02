import 'package:dio/dio.dart';
import 'package:e_penting/app/configs/biom_storage/biom_storage.dart';
import 'package:e_penting/app/configs/secure_storage/secure_storage.dart';
import 'package:e_penting/app/cubits/auth/auth_cubit.dart';
import 'package:e_penting/app/models/profile.dart';
import 'package:e_penting/app/repositories/auth_repository.dart';
import 'package:e_penting/app/repositories/storage_repository.dart';
import 'package:e_penting/app/services/storage_service.dart';
import 'package:e_penting/app/utils/consts/app_strings.dart';
import 'package:e_penting/app/utils/enums/boolean.dart';
import 'package:e_penting/app/utils/helpers/dio_helper.dart';
import 'package:e_penting/app/widgets/base_formfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Map<String, dynamic>?> logout() async => {'success': true};

  @override
  Future<Profile?> fetchProfile() async => null;

  @override
  void cancelAllRequests() {}
}

class _ThrowingClearStorageRepository implements StorageRepository {
  @override
  Future<void> clearAll() async => throw Exception('kunci terkunci');

  @override
  bool isBiometricEnabled() => false;

  @override
  Future<bool> hasUserData() async => false;

  @override
  Future<bool> checkBiometricHardware() async => false;

  @override
  Future<List<BiometricType>> checkAvailableBiometrics() async => const [];

  @override
  Future<bool> setupBiometric({required bool enable}) async => false;

  @override
  Future<String?> readUserData({bool forceRefreshKey = false}) async => null;

  @override
  Future<bool> writeUserData(String rawUserData) async => false;
}

class _FakeSecureStorage extends SecureStorage {
  _FakeSecureStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> readStorage({required String key}) async => 'bukan-cipher';

  @override
  Future<void> writeStorage({
    required String key,
    required String value,
  }) async {}

  @override
  Future<void> deleteStorage({required String key}) async {}
}

class _FakeBiomStorage extends BiomStorage {
  _FakeBiomStorage() : super(LocalAuthentication());

  bool deleted = false;

  @override
  Future<String?> read() async => 'master-key';

  @override
  Future<bool> delete() async {
    deleted = true;
    return true;
  }
}

void main() {
  group('DioHelper cancel tokens', () {
    test('old request cannot remove the newer token for the same key', () {
      final tokens = <String, CancelToken>{};

      final first = DioHelper.createCancelToken(tokens, key: 'list');
      final second = DioHelper.createCancelToken(tokens, key: 'list');

      DioHelper.removeCancelToken(tokens, key: 'list', token: first);
      expect(tokens['list'], same(second));
      expect(first.isCancelled, isTrue);

      DioHelper.removeCancelToken(tokens, key: 'list', token: second);
      expect(tokens, isEmpty);
    });

    test('removeAllCancelToken cancels every live request and clears map', () {
      final tokens = <String, CancelToken>{};

      final first = DioHelper.createCancelToken(tokens, key: 'a');
      final second = DioHelper.createCancelToken(tokens, key: 'b');

      DioHelper.removeAllCancelToken(tokens);

      expect(first.isCancelled, isTrue);
      expect(second.isCancelled, isTrue);
      expect(tokens, isEmpty);
    });
  });

  test('logout clears the bearer token even when local cleanup fails', () async {
    final authCubit = AuthCubit(
      _FakeAuthRepository(),
      _ThrowingClearStorageRepository(),
    );
    authCubit.setToken('token-rahasia');

    authCubit.logout();
    await pumpEventQueue();

    expect(authCubit.accessToken, isNull);
    expect(authCubit.state.logoutStatus, Status.error);
  });

  test('failed decrypt does not delete the biometric master key', () async {
    SharedPreferences.setMockInitialValues({
      AppStrings.biometricEnabled: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final biomStorage = _FakeBiomStorage();
    final service = StorageService(
      _FakeSecureStorage(),
      biomStorage,
      prefs,
    );

    final result = await service.setupBiometric(false);

    expect(result, isFalse);
    expect(biomStorage.deleted, isFalse);
  });

  group('Boolean.fromString', () {
    test('accepts numeric strings from the measurement detail API', () {
      expect(Boolean.fromString('1'), Boolean.yes);
      expect(Boolean.fromString('0'), Boolean.no);
      expect(Boolean.fromString('ya'), Boolean.yes);
      expect(Boolean.fromString('tidak'), Boolean.no);
      expect(Boolean.fromString(null), Boolean.no);
    });
  });

  testWidgets('digit helper counts down while typing', (tester) async {
    final controller = TextEditingController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            child: BaseFormGroupField(
              label: 'NIK',
              controller: controller,
              maxLength: 16,
              minLength: 16,
              validator: (value) {
                if (value == null || value.length != 16) {
                  return 'NIK harus 16 digit';
                }
                return null;
              },
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '12345');
    await tester.pump();
    expect(find.text('Kurang 11 digit lagi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '1234567890123456');
    await tester.pump();
    expect(find.text('Sudah memenuhi 16 digit'), findsOneWidget);

    controller.dispose();
  });
}
