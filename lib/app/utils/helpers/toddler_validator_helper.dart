import 'package:string_validator/string_validator.dart';

/// NIK wajib 16 digit dan tidak boleh diawali 0 (termasuk semua nol).
String? validateNik(String? value, String label) {
  if (value == null || value.isEmpty) {
    return 'Silahkan masukkan ${label.toLowerCase()}';
  }
  if (!value.isInt) {
    return '$label yang dimasukkan tidak valid';
  }
  if (value.length != 16) {
    return '$label harus berjumlah 16 digit';
  }

  return null;
}

String? validateNoKk(String? value) {
  if (value == null || value.isEmpty) {
    return 'Silahkan masukkan No. Kartu Keluarga balita';
  }
  if (value.startsWith('0')) {
    return 'No. Kartu Keluarga tidak boleh diawali angka 0';
  }
  if (!value.isInt) {
    return 'No. kartu keluarga yang dimasukkan tidak valid';
  }
  if (value.length != 16) {
    return 'No. kartu keluarga harus berjumlah 16 digit';
  }

  return null;
}

/// Angka lahir: `0.5` boleh, `088` / `0` / `0000` ditolak (nol tanpa titik).
/// Jika ada titik, maksimal 3 digit sebelum koma (misal: `000.000` valid, `0000.000` tolak).
/// Jika tidak ada titik, maksimal 4 digit (misal: `0000` valid, `00000` tolak).
String? validateBirthNumber(
  String? value, {
  required String label,
  required String unit,
  num? min,
  required num max,
  bool mandatory = true,
  String? emptyMessage,
}) {
  if (value == null || value.isEmpty) {
    return emptyMessage ?? (mandatory ? 'Silahkan masukkan ${label.toLowerCase()}' : null);
  }
  if (value.startsWith('0') && !value.startsWith('0.')) {
    return 'Tidak boleh diawali 0 tanpa koma';
  }
  if (value.contains('.')) {
    final parts = value.split('.');
    if (parts.first.length > 3) {
      return '$label maksimal 3 digit sebelum koma';
    }
  } else if (value.length > 4) {
    return '$label maksimal 4 digit';
  }

  final number = double.tryParse(value);
  if (number == null) {
    return '$label harus berupa angka';
  }
  if (min != null && number < min) {
    return '$label minimal ${_formatNumber(min)} $unit';
  }
  if (number > max) {
    return '$label maksimal ${_formatNumber(max)} $unit';
  }

  return null;
}

/// Usia kehamilan opsional; jika diisi harus angka bulat maksimal 99 minggu.
String? validateGestationalAge(String? value) {
  if (value == null || value.isEmpty) return null;

  final gestationalAge = int.tryParse(value);
  if (gestationalAge == null) {
    return 'Usia kehamilan harus berupa angka bulat';
  }
  if (gestationalAge > 99) {
    return 'Usia kehamilan maksimal 99 minggu';
  }

  return null;
}

String _formatNumber(num value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString();
