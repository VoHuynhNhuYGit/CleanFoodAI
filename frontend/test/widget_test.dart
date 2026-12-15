import 'package:cleanfoodai/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ước tính theo gram, chuẩn hóa và giữ null', () {
    final n = Nutrition([110, 7, 12, 3.6]);
    expect(n.portion(400).values, [440, 28, 48, 14.4]);
    expect(n.portion(200)[0], 220);
    expect(n.portion(200).per100(200)[0], 110);
    for (final g in [0.0, -1.0, double.nan, double.infinity]) {
      expect(() => n.portion(g), throwsA(isA<Problem>()));
    }
    expect(Nutrition([0, null, 0, 2]).portion(200).values, [0, null, 0, 4]);
    expect(norm('Đậu Hũ'), 'dau hu');
    expect(number('14,4'), 14.4);
    expect(() => number('NaN'), throwsA(isA<Problem>()));
    expect(csvCell('=2+2'), "\"'=2+2\"");
  });
}
