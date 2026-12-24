import 'dart:math' show Random;

class NikHelper {
  static final Random _secureRandom = Random.secure();

  static const String _forbiddenPrefix = '3273';

  static String generateDummyNik() {
    String prefix;

    do {
      prefix = (1000 + _secureRandom.nextInt(9000)).toString();
    } while (prefix == _forbiddenPrefix);

    final buffer = StringBuffer(prefix);

    for (int i = 0; i < 12; i++) {
      buffer.write(_secureRandom.nextInt(10));
    }

    return buffer.toString();
  }
}
