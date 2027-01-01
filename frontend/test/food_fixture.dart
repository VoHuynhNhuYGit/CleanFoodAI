import 'package:cleanfoodai/domain/models.dart';

final legacyFood = Food(
  '2707124',
  'Phở thịt',
  'Món ăn',
  'Phở có thịt và nước dùng, công thức khảo sát',
  '🍜',
  'USDA FNDDS 2021–23 · FDC 2707124',
  Nutrition([77, 5.81, 5.6, 3.33]),
);

Food personalFood() => Food(
  uid(),
  'Phở thịt',
  'Tự nhập',
  '',
  '🥣',
  'Tự nhập',
  Nutrition([77, 5, 8, 3]),
);
