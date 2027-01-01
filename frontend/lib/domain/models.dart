import 'dart:convert';
import 'dart:typed_data';
import 'package:diacritic/diacritic.dart';

import 'package:uuid/uuid.dart';

typedef Json = Map<String, dynamic>;
typedef RowData = Map<String, Object?>;
String uid() => const Uuid().v4();
String day(DateTime date) => date.toIso8601String().substring(0, 10);
DateTime shift(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);
String fmt(num? n, [int decimals = 1]) => n == null
    ? '—'
    : n
          .toStringAsFixed(decimals)
          .replaceFirst(RegExp(r'\.0+$'), '')
          .replaceAll('.', ',');
String norm(String s) => removeDiacritics(
  s.toLowerCase(),
).replaceAll('đ', 'd').trim().replaceAll(RegExp(r'\s+'), ' ');
const mealNames = {
  'breakfast': 'Bữa sáng',
  'lunch': 'Bữa trưa',
  'dinner': 'Bữa tối',
  'snack': 'Bữa phụ',
};
const nutrients = ['Năng lượng', 'Protein', 'Carbohydrate', 'Chất béo'];
const units = ['kcal', 'g', 'g', 'g'];
String mealAt(int h) => h < 10
    ? 'breakfast'
    : h < 14
    ? 'lunch'
    : h < 17
    ? 'snack'
    : 'dinner';

class Problem implements Exception {
  final String message;
  const Problem(this.message);
  @override
  String toString() => message;
}

double? number(String text, {bool positive = false, bool required = false}) {
  final s = text.trim().replaceAll(',', '.');
  if (s.isEmpty && !required) return null;
  final n = double.tryParse(s);
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(s) ||
      n == null ||
      !n.isFinite ||
      n < 0 ||
      (positive && n == 0)) {
    throw Problem(positive ? 'Nhập số lớn hơn 0' : 'Nhập số không âm');
  }
  return n;
}

class Nutrition {
  final List<double?> values;
  Nutrition(Iterable<num?> fields)
    : values = List.unmodifiable(fields.map((x) => x?.toDouble())) {
    if (values.length != 4 ||
        values.any((x) => x != null && (!x.isFinite || x < 0))) {
      throw const Problem('Số liệu dinh dưỡng không hợp lệ.');
    }
  }
  factory Nutrition.from(dynamic json) =>
      Nutrition((json as List).cast<num?>());
  double? operator [](int i) => values[i];
  bool get missing => values.contains(null);
  Nutrition portion(double grams) {
    if (!grams.isFinite || grams <= 0) {
      throw const Problem('Khẩu phần phải lớn hơn 0 g.');
    }
    return Nutrition(values.map((v) => v == null ? null : v * grams / 100));
  }

  Nutrition per100(double servingGrams) {
    if (!servingGrams.isFinite || servingGrams <= 0) {
      throw const Problem('Thiếu khối lượng quy đổi.');
    }
    return portion(10000 / servingGrams);
  }

  double? ratio(int i, Nutrition? target) {
    final d = target?[i];
    if (d == null || d <= 0 || this[i] == null) return null;
    return this[i]! / d;
  }
}

class Food {
  final String id, name, category, prep, icon, source;
  final Nutrition per100;
  Food(
    this.id,
    this.name,
    this.category,
    this.prep,
    this.icon,
    this.source,
    this.per100,
  ) {
    if (id.isEmpty || name.trim().isEmpty || source.isEmpty) {
      throw const Problem('Thiếu tên món hoặc nguồn.');
    }
  }
  factory Food.from(Json j) => Food(
    j['id'],
    j['name'],
    j['category'],
    j['prep'],
    j['icon'],
    j['source'],
    Nutrition.from(j['values']),
  );
  Json get json => {
    'id': id,
    'name': name,
    'category': category,
    'prep': prep,
    'icon': icon,
    'source': source,
    'values': per100.values,
  };
  bool matches(String query) => norm('$name $prep').contains(norm(query));
}

class Entry {
  final String id, operation, method;
  final String? scan;
  final Food food;
  final double grams;
  final Nutrition total;
  Entry(
    this.id,
    this.operation,
    this.food,
    this.grams,
    this.method, [
    this.scan,
  ]) : total = food.per100.portion(grams);
  factory Entry.from(Json j) => Entry(
    j['id'],
    j['op'],
    Food.from(j['food']),
    (j['grams'] as num).toDouble(),
    j['method'],
    j['scan'],
  );
  Json get json => {
    'id': id,
    'op': operation,
    'food': food.json,
    'grams': grams,
    'method': method,
    'scan': scan,
  };
  Entry change(Food next, double g) =>
      Entry(id, operation, next, g, method, scan);
}

class Meal {
  final String id, type, note;
  final int utc, offset;
  final List<Entry> items;
  final int revision;
  Meal(
    this.id,
    this.type,
    this.note,
    this.utc,
    this.offset,
    this.items, {
    this.revision = 0,
  }) {
    if (!mealNames.containsKey(type) || items.isEmpty || offset.abs() > 840) {
      throw const Problem('Bữa ăn không hợp lệ.');
    }
  }
  DateTime get wall => DateTime.fromMillisecondsSinceEpoch(
    utc,
    isUtc: true,
  ).add(Duration(minutes: offset));
  String get date => day(wall);
  Summary get summary => Summary(items);
  factory Meal.from(Json j) => Meal(
    j['id'],
    j['type'],
    j['note'],
    j['utc'],
    j['offset'],
    [for (final e in j['items']) Entry.from(e)],
    revision: j['revision'] ?? 0,
  );
  Json get json => {
    'id': id,
    'type': type,
    'note': note,
    'utc': utc,
    'offset': offset,
    'items': [for (final e in items) e.json],
  };
  Meal revise(
    List<Entry> entries, {
    DateTime? time,
    String? kind,
    String? memo,
  }) => Meal(
    id,
    kind ?? type,
    memo ?? note,
    time?.millisecondsSinceEpoch ?? utc,
    time?.timeZoneOffset.inMinutes ?? offset,
    entries,
    revision: revision,
  );
}

class Summary {
  final List<int> missing = List.filled(4, 0);
  final List<double> macroEnergy = List.filled(3, 0);
  int count = 0, complete = 0;
  late final Nutrition total;
  Summary(Iterable<Entry> items) {
    final sums = List<double?>.filled(4, null);
    for (final e in items) {
      count++;
      final n = e.total;
      for (int i = 0; i < 4; i++) {
        if (n[i] == null) {
          missing[i]++;
        } else {
          sums[i] = (sums[i] ?? 0) + n[i]!;
        }
      }
      if (!n.values.skip(1).contains(null)) {
        complete++;
        for (int i = 0; i < 3; i++) {
          macroEnergy[i] += n[i + 1]! * (i == 2 ? 9 : 4);
        }
      }
    }
    total = Nutrition(sums);
  }
  List<double> get shares {
    final sum = macroEnergy.reduce((a, b) => a + b);
    return sum > 0 ? [for (final v in macroEnergy) 100 * v / sum] : [];
  }
}

class Period {
  final List<DateTime> dates;
  final List<Meal> meals;
  late final List<Summary> series;
  late final Summary summary;
  Period(List<Meal> all, DateTime start, DateTime end)
    : dates = [
        for (var d = shift(start, 0); !d.isAfter(end); d = shift(d, 1)) d,
      ],
      meals = all
          .where(
            (m) =>
                m.date.compareTo(day(start)) >= 0 &&
                m.date.compareTo(day(end)) <= 0,
          )
          .toList() {
    final grouped = <String, List<Entry>>{};
    for (final m in meals) {
      (grouped[m.date] ??= []).addAll(m.items);
    }
    series = [for (final d in dates) Summary(grouped[day(d)] ?? [])];
    summary = Summary(meals.expand((m) => m.items));
  }
  int days(int i) => series.where((s) => s.total[i] != null).length;
  int get recorded => series.where((s) => s.count > 0).length;
  double? average(int i) => days(i) == 0 ? null : summary.total[i]! / days(i);
}

class Prediction {
  final String name;
  final double score;
  final String? foodId;
  const Prediction(this.name, this.score, this.foodId);
}

class Scan {
  final String id, model;
  final int created;
  final List<Prediction> predictions;
  final String? choice, foodId;
  final Uint8List? photo;
  Scan(
    this.id,
    this.model,
    this.created,
    this.predictions,
    this.choice,
    this.foodId,
    this.photo,
  );
}

class MenuDish {
  final String type;
  final Food food;
  final double grams;
  MenuDish(this.type, this.food, this.grams) {
    if (!mealNames.containsKey(type)) throw const Problem('Bữa không hợp lệ.');
    food.per100.portion(grams);
  }
  factory MenuDish.from(Json j) =>
      MenuDish(j['type'], Food.from(j['food']), (j['grams'] as num).toDouble());
  Json get json => {'type': type, 'food': food.json, 'grams': grams};
}

// A template has no date. A dated copy is a plan, never a journal entry.
class FoodMenu {
  final String id, name;
  final String? date;
  final List<MenuDish> dishes;
  FoodMenu(this.id, String title, this.date, Iterable<MenuDish> items)
    : name = title.trim(),
      dishes = List.unmodifiable(items) {
    if (name.isEmpty || name.length > 100) {
      throw const Problem('Nhập tên thực đơn từ 1 đến 100 ký tự.');
    }
    if (dishes.isEmpty) throw const Problem('Thêm ít nhất một món.');
    if (date != null &&
        (DateTime.tryParse(date!) == null ||
            day(DateTime.parse(date!)) != date)) {
      throw const Problem('Ngày thực đơn không hợp lệ.');
    }
  }
  factory FoodMenu.from(Json j) => FoodMenu(j['id'], j['name'], j['date'], [
    for (final d in j['dishes']) MenuDish.from(d),
  ]);
  Json get json => {
    'id': id,
    'name': name,
    'date': date,
    'dishes': [for (final d in dishes) d.json],
  };
  static List<MenuDish> fromMeals(Iterable<Meal> meals) => [
    for (final m in meals)
      for (final e in m.items) MenuDish(m.type, e.food, e.grams),
  ];
}

class Journal {
  final String profile;
  final List<Food> foods;
  final List<Meal> meals;
  final List<FoodMenu> menus;
  final List<Scan> scans;
  final Map<String, Nutrition?> goals;
  final Set<String> favorites;
  final Json settings;
  final Map<String, int> reminders;
  final List<RowData> pending;
  Journal(
    this.profile,
    this.foods,
    this.meals,
    this.menus,
    this.scans,
    this.goals,
    this.favorites,
    this.settings,
    this.reminders,
    this.pending,
  );
  Nutrition? goal(DateTime date) {
    final keys = goals.keys.where((s) => s.compareTo(day(date)) <= 0).toList()
      ..sort();
    return keys.isEmpty ? null : goals[keys.last];
  }

  List<Meal> on(DateTime d) => meals.where((m) => m.date == day(d)).toList();
  Food? byId(String? id) => foods.where((f) => f.id == id).firstOrNull;
}

String csvCell(Object? v) {
  var s = v?.toString() ?? '';
  if (v is String && RegExp(r'^(\s*[=+@-]|[\t\r\n])').hasMatch(s)) {
    s = "'$s";
  }
  return '"${s.replaceAll('"', '""')}"';
}

Uint8List exportCsv(List<Meal> meals) {
  final rows = <List<Object?>>[
    [
      'Ngày',
      'Giờ',
      'Bữa',
      'Món',
      'Khối lượng (g)',
      'Năng lượng (kcal)',
      'Protein (g)',
      'Carbohydrate (g)',
      'Chất béo (g)',
      'Nguồn',
      'Ghi chú',
    ],
    for (final m in meals)
      for (final e in m.items)
        [
          m.date,
          m.wall.toIso8601String().substring(11, 16),
          mealNames[m.type],
          e.food.name,
          e.grams,
          ...e.total.values,
          e.food.source,
          m.note,
        ],
  ];
  return utf8.encode(
    '\ufeff${rows.map((r) => r.map(csvCell).join(',')).join('\r\n')}',
  );
}
