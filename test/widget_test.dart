import 'package:flutter_test/flutter_test.dart';
import '../tool/check_guardrails.dart' as guards;

void main() {
  test('Reject unsafe meal estimates and cross-account cache reads', guards.main);
}
