import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/update/domain/version.dart';

void main() {
  test('v onekli ve oneksiz surumu okur', () {
    expect(Version.tryParse('1.2.3'), const Version(1, 2, 3));
    expect(Version.tryParse('v10.0.1'), const Version(10, 0, 1));
  });

  test('gecersiz bicimde null doner', () {
    for (final s in ['', '1.2', '1.2.3-beta', 'abc', 'v1.2.x']) {
      expect(Version.tryParse(s), isNull, reason: s);
    }
  });

  test('sayisal karsilastirir', () {
    expect(const Version(1, 10, 0) > const Version(1, 9, 9), isTrue);
    expect(const Version(2, 0, 0) > const Version(1, 99, 99), isTrue);
    expect(const Version(1, 0, 1) > const Version(1, 0, 1), isFalse);
    expect(const Version(1, 0, 0) > const Version(1, 0, 1), isFalse);
  });
}
