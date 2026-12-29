enum UserRole {
  unknown(value: 'tidak_diketahui', label: 'Tidak Diketahui'),
  cadre(value: 'kader_posyandu', label: 'Kader Posyandu'),
  parent(value: 'orangtua', label: 'Orang Tua');

  final String value;
  final String label;

  const new({required this.value, required this.label});

  factory UserRole.fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();

    if (normalized == null || normalized.isEmpty) {
      return .unknown;
    }

    return UserRole.values.firstWhere(
      (element) => element.value.toLowerCase() == normalized,
      orElse: () => .unknown,
    );
  }

  factory UserRole.fromLabel(String? label) {
    final normalized = label?.trim().toLowerCase();

    if (normalized == null || normalized.isEmpty) {
      return .unknown;
    }

    return UserRole.values.firstWhere(
      (element) => element.label.toLowerCase() == normalized,
      orElse: () => .unknown,
    );
  }
}
