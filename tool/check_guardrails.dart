import 'package:diet_log/core/utils/ownership.dart';
import 'package:diet_log/core/utils/validators.dart';
import 'package:diet_log/data/models/inference_result.dart';

void check(bool ok) {
  if (!ok) throw StateError('Guardrail failed');
}

void main() {
  check(ownsRecord('a', 'a'));
  check(!ownsRecord('a', 'b'));
  check(!ownsRecord(null, null));
  check(!ownsRecord('', ''));
  check(Validators.nonNegativeDouble('0', 'grams') == null);
  for (final input in ['NaN', 'Infinity', '-1', '1e500', '']) {
    check(Validators.nonNegativeDouble(input, 'grams') != null);
  }
  check(Validators.nonNegativeInt('0x10', 'kcal') != null);
  final meal = <String, dynamic>{
    'food_item_identified': 'Rice',
    'serving_size_estimate': '1 bowl',
    'calories_kcal': '210',
    'proteins_grams': 4.0,
    'carbohydrates_grams': 45,
    'fats_grams': '1',
    'confidence_score': 0.88,
  };
  check(InferenceResult.fromJson(meal).isValid);
  for (final bad in [null, 'abc', -1, -0.1, 1.5, 'Infinity', 'NaN']) {
    try {
      InferenceResult.fromJson({...meal, 'calories_kcal': bad});
      throw StateError('Invalid calories accepted');
    } on FormatException {
      // The parser must reject each malformed numeric value.
    }
  }
  for (final field in ['food_item_identified', 'serving_size_estimate']) {
    check(!InferenceResult.fromJson({...meal, field: ' '}).isValid);
  }
  check(!InferenceResult.fromJson({...meal, 'confidence_score': 1.1}).isValid);
}
