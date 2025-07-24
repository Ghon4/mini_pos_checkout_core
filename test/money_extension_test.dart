import 'package:flutter_test/flutter_test.dart';
import 'package:mini_pos_checkout_core/src/util/money_extension.dart';

void main() {
  test('num.asMoney returns string with 2 decimal places', () {
    expect(12.asMoney, '12.00');
    expect(12.3.asMoney, '12.30');
    expect(12.345.asMoney, '12.35');
    expect(0.asMoney, '0.00');
    expect((-5.1).asMoney, '-5.10');
  });
} 