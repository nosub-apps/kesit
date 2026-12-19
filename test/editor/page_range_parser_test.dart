import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/editor/domain/page_range_parser.dart';

void main() {
  test('tek sayfa, aralik ve karisik girisi cozer', () {
    expect(parsePageRanges('3', 10), {2});
    expect(parsePageRanges('1-3', 10), {0, 1, 2});
    expect(parsePageRanges('1-2, 5 ;7', 10), {0, 1, 4, 6});
  });

  test('gecersiz ya da sinir disi giriste null doner', () {
    for (final bad in [
      '',
      '  ',
      'abc',
      '0',
      '11',
      '5-3',
      '1-',
      '-2',
      '1-11',
      '2.5',
    ]) {
      expect(parsePageRanges(bad, 10), isNull, reason: bad);
    }
  });
}
