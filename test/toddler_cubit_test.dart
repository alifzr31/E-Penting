import 'package:e_penting/app/configs/dio/exceptions.dart';
import 'package:e_penting/app/cubits/toddler/toddler_cubit.dart';
import 'package:e_penting/app/models/toddler.dart';
import 'package:e_penting/app/repositories/toddler_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeToddlerRepository implements ToddlerRepository {
  List<Toddler> results;
  bool cancelNextFetch = false;

  _FakeToddlerRepository({List<Toddler>? results}) : results = results ?? [];

  @override
  Future<List<Toddler>> fetchToddlers({int? page, String? rangeMonthAge}) async {
    if (cancelNextFetch) {
      cancelNextFetch = false;
      throw RequestCancelledException();
    }

    return results;
  }

  @override
  Future<List<Toddler>> fetchSearchToddlers({String? keyword}) async => results;

  @override
  void cancelAllRequests() {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  const first = Toddler(id: 1, namaAnak: 'Bayi A', nikAnak: '111');
  const second = Toddler(id: 2, namaAnak: 'Bayi B', nikAnak: '222');

  group('ToddlerCubit refetchToddlers', () {
    test('keeps the current list when the refresh request is cancelled', () async {
      final repository = _FakeToddlerRepository(results: [first]);
      final cubit = ToddlerCubit(repository);
      addTearDown(cubit.close);

      await cubit.fetchToddlers();
      expect(cubit.state.toddlers, [first]);

      // Simulasi request refresh "dibunuh" request lain (cancel token sama).
      repository.cancelNextFetch = true;
      cubit.refetchToddlers();

      await Future<void>.delayed(Duration.zero);

      // List lama tetap tampil — bukan kosong, bukan skeleton macet.
      expect(cubit.state.toddlers, [first]);
    });

    test('replaces the list with fresh page-1 data without duplicating', () async {
      final repository = _FakeToddlerRepository(results: [first]);
      final cubit = ToddlerCubit(repository);
      addTearDown(cubit.close);

      await cubit.fetchToddlers();
      expect(cubit.state.toddlers, [first]);

      // Setelah simpan, server mengembalikan list yang memuat data baru.
      repository.results = [first, second];
      cubit.refetchToddlers();

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.toddlers, [first, second]);
      expect(cubit.state.toddlerStatus, Status.success);
    });

    test('search replaces the whole list', () async {
      final repository = _FakeToddlerRepository(results: [first]);
      final cubit = ToddlerCubit(repository);
      addTearDown(cubit.close);

      await cubit.fetchToddlers();
      repository.results = [second];
      cubit.refetchToddlers(keyword: 'Bayi');

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.toddlers, [second]);
    });
  });
}