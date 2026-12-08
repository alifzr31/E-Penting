import 'package:dio/dio.dart';
import 'package:e_penting/app/configs/biom_storage/biom_storage.dart';
import 'package:e_penting/app/configs/secure_storage/secure_storage.dart';
import 'package:e_penting/app/cubits/auth/auth_cubit.dart';
import 'package:e_penting/app/models/profile.dart';
import 'package:e_penting/app/repositories/auth_repository.dart';
import 'package:e_penting/app/repositories/storage_repository.dart';
import 'package:e_penting/app/services/measurement_service.dart';
import 'package:e_penting/app/services/storage_service.dart';
import 'package:e_penting/app/utils/consts/app_strings.dart';
import 'package:e_penting/app/utils/enums/boolean.dart';
import 'package:e_penting/app/utils/enums/immunization_type.dart';
import 'package:e_penting/app/utils/helpers/dio_helper.dart';
import 'package:e_penting/app/utils/helpers/toddler_validator_helper.dart';
import 'package:e_penting/app/utils/text_input_formatters/decimal_input_formatter.dart';
import 'package:e_penting/app/utils/text_input_formatters/max_value_input_formatter.dart';
import 'package:e_penting/app/widgets/base_formfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextEditingValue;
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

  group('buildImunisasiPayload', () {
    test('sets only the chosen vaccine and keeps all 20 fields', () {
      final payload = buildImunisasiPayload([ImmunizationType.pcv3]);

      expect(payload, hasLength(20));
      expect(payload['pcv_3'], isTrue);
      expect(payload['hb'], isFalse);
      expect(payload['dpt_hb1'], isFalse);

      final empty = buildImunisasiPayload(const []);
      expect(empty, hasLength(20));
      expect(empty.values.every((value) => value == false), isTrue);
    });

    test('sets every selected vaccine to true', () {
      final payload = buildImunisasiPayload([
        ImmunizationType.hb,
        ImmunizationType.pcv3,
        ImmunizationType.polio1,
      ]);

      expect(payload['hb'], isTrue);
      expect(payload['pcv_3'], isTrue);
      expect(payload['polio1'], isTrue);
      expect(payload['bcg'], isFalse);
      expect(payload, hasLength(20));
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
    expect(find.text('Kurang 11 digit lagi'), findsNothing);
    expect(find.text('NIK harus 16 digit'), findsNothing);

    controller.dispose();
  });

  group('MaxValueInputFormatter', () {
    TextEditingValue _format(double max, String text, {String previous = ''}) {
      return MaxValueInputFormatter(max: max).formatEditUpdate(
        TextEditingValue(text: previous),
        TextEditingValue(text: text),
      );
    }

    test('allows values up to max and rejects anything above', () {
      expect(_format(999, '9').text, '9');
      expect(_format(999, '99.5').text, '99.5');
      expect(_format(999, '999').text, '999');

      // nilai melewati batas → huruf terakhir diabaikan, nilai lama dipertahankan
      expect(_format(999, '1000', previous: '999').text, '999');
      expect(_format(99, '100').text, '');
      expect(_format(99, '99').text, '99');
    });

    test('keeps empty input and non-numeric text untouched', () {
      expect(_format(999, '').text, '');
      expect(_format(99, '5.5').text, '5.5');
    });
  });

  group('DecimalInputFormatter', () {
    TextEditingValue _format(
      int decimalRange,
      String text, {
      String previous = '',
    }) {
      return DecimalInputFormatter(decimalRange: decimalRange).formatEditUpdate(
        TextEditingValue(text: previous),
        TextEditingValue(text: text),
      );
    }

    test('LiLA allows three decimals but rejects a fourth', () {
      expect(_format(3, '15.125').text, '15.125');
      // Digit ke-4 diabaikan, nilai lama dipertahankan.
      expect(_format(3, '15.1256', previous: '15.125').text, '15.125');
      // Field lain tetap dua desimal.
      expect(_format(2, '12.34').text, '12.34');
      expect(_format(2, '12.345', previous: '12.34').text, '12.34');
    });
  });

  group('toddler validator helper', () {
    test('rejects a leading zero without a dot but allows 0.x', () {
      final validator = (String? value) => validateBirthNumber(
        value,
        label: 'Berat lahir',
        unit: 'kg',
        min: 0.1,
        max: 999,
      );

      expect(validator('088'), 'Tidak boleh diawali 0 tanpa koma');
      expect(validator('0'), 'Tidak boleh diawali 0 tanpa koma');
      expect(validator('0.5'), isNull);
      expect(validator('12.5'), isNull);
    });

    test('rejects 0000 and 0.000 with short message', () {
      final validator = (String? value) => validateBirthNumber(
        value,
        label: 'Berat lahir',
        unit: 'kg',
        min: 0.1,
        max: 999,
      );
      expect(validator('0000'), 'Tidak boleh diawali 0 tanpa koma');
      expect(validator('0.000'), 'Berat lahir minimal 0.1 kg');
      expect(validator('1000'), 'Berat lahir maksimal 999 kg');
    });

    test('NIK rejects all-zero and leading zero, accepts 16 digits', () {
      expect(
        validateNik('0000000000000000', 'NIK balita'),
        'NIK balita yang dimasukkan tidak valid',
      );
      expect(
        validateNik('0123456789012345', 'NIK balita'),
        'NIK balita yang dimasukkan tidak valid',
      );
      expect(
        validateNik('123456789012345', 'NIK balita'),
        'NIK balita harus berjumlah 16 digit',
      );
      expect(validateNik('1234567890123456', 'NIK balita'), isNull);
    });

    test('No KK rejects leading zero and enforces 16 digits', () {
      expect(
        validateNoKk('0123456789012345'),
        'No. Kartu Keluarga tidak boleh diawali angka 0',
      );
      expect(
        validateNoKk('123456789012345'),
        'No. kartu keluarga harus berjumlah 16 digit',
      );
      expect(validateNoKk('1234567890123456'), isNull);
    });

    test('gestational age is optional but integer and capped at 99', () {
      expect(validateGestationalAge(''), isNull);
      expect(validateGestationalAge('12.5'),
          'Usia kehamilan harus berupa angka bulat');
      expect(validateGestationalAge('100'), 'Usia kehamilan maksimal 99 minggu');
      expect(validateGestationalAge('20'), isNull);
    });
  });
}
