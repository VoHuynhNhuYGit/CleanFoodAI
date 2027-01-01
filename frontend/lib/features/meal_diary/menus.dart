part of '../../app.dart';

class MenusView extends StatefulWidget {
  final JournalModel m;
  const MenusView(this.m, {super.key});
  @override
  State<MenusView> createState() => _MenusViewState();
}

class _MenusViewState extends State<MenusView> {
  int tab = 0;
  final search = TextEditingController();
  String get query => search.text;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  JournalModel get m => widget.m;

  Future<void> edit({
    FoodMenu? original,
    List<Meal>? meals,
    bool copy = false,
  }) async {
    final saved = await editMenu(
      context,
      m,
      original: original,
      meals: meals,
      copy: copy,
      scheduled: copy || tab == 2,
    );
    if (saved != null && mounted) {
      setState(() {
        tab = saved.date == null ? 1 : 2;
        search.clear();
      });
    }
  }

  @override
  Widget build(BuildContext c) {
    final days = <String, List<Meal>>{};
    for (final meal in m.j.meals) {
      (days[meal.date] ??= []).add(meal);
    }
    final dates =
        days.keys
            .where(
              (d) => days[d]!.any(
                (meal) => meal.items.any((e) => e.food.matches(query)),
              ),
            )
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final menus = m.j.menus
        .where(
          (menu) =>
              (menu.date != null) == (tab == 2) &&
              (norm(menu.name).contains(norm(query)) ||
                  menu.dishes.any((e) => e.food.matches(query))),
        )
        .toList();
    final today = day(DateTime.now());
    if (tab == 2) {
      menus.sort((a, b) {
        final aPast = a.date!.compareTo(today) < 0;
        final bPast = b.date!.compareTo(today) < 0;
        if (aPast != bPast) return aPast ? 1 : -1;
        return aPast ? b.date!.compareTo(a.date!) : a.date!.compareTo(b.date!);
      });
    }
    return page(c, 'Thực đơn', [
      sub(
        c,
        m.account.isEmpty ? 'Hồ sơ khách trên thiết bị này' : m.cloud.email,
      ),
      gap(),
      Wrap(
        spacing: 8,
        children: [
          for (final (i, label) in [
            'Lịch sử ăn uống',
            'Đã lưu',
            'Kế hoạch',
          ].indexed)
            ChoiceChip(
              label: Text(label),
              selected: tab == i,
              onSelected: (_) => setState(() {
                tab = i;
                search.clear();
              }),
            ),
        ],
      ),
      gap(),
      TextField(
        controller: search,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: tab == 0 ? 'Tìm món đã ăn…' : 'Tìm tên thực đơn hoặc món…',
        ),
        onChanged: (_) => setState(() {}),
      ),
      gap(),
      if (tab == 0) ...[
        if (dates.isEmpty)
          empty(
            c,
            Icons.history,
            query.isEmpty
                ? 'Chưa có bữa ăn nào trong nhật ký.'
                : 'Không tìm thấy món đã ăn.',
            addButton(c),
          ),
        for (final date in dates)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: history(c, date, days[date]!),
          ),
      ] else ...[
        sub(
          c,
          tab == 1
              ? 'Lưu các món thường ăn để dùng lại hoặc lên lịch cho ngày khác.'
              : 'Chỉ món bạn xác nhận lưu vào nhật ký mới được tính vào tổng ngày.',
        ),
        gap(),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () => edit(),
            icon: const Icon(Icons.add),
            label: Text(tab == 1 ? 'Tạo thực đơn' : 'Lên kế hoạch'),
          ),
        ),
        gap(),
        if (menus.isEmpty)
          sub(
            c,
            query.isNotEmpty
                ? 'Không tìm thấy thực đơn phù hợp.'
                : tab == 1
                ? 'Bạn cũng có thể lưu thực đơn từ lịch sử ăn uống.'
                : 'Bạn chưa lên kế hoạch bữa ăn.',
          ),
        for (final menu in menus)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: card(c, menu, today),
          ),
      ],
    ]);
  }

  Widget history(BuildContext c, String date, List<Meal> meals) {
    final d = DateTime.parse(date);
    return panel(c, [
      heading(when(d)),
      gap(8),
      for (final meal in meals)
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text('${mealNames[meal.type]} · ${clock(meal.wall)}'),
          subtitle: Text(
            meal.items
                .map((e) => '${e.food.name} (${fmt(e.grams)} g)')
                .join(', '),
          ),
        ),
      Wrap(
        spacing: 8,
        children: [
          TextButton(
            onPressed: () {
              m.selectDate(d);
              c.go('/diary');
            },
            child: const Text('Xem nhật ký'),
          ),
          TextButton.icon(
            onPressed: () => edit(meals: meals),
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Lưu thực đơn'),
          ),
        ],
      ),
    ]);
  }

  Widget card(BuildContext c, FoodMenu menu, String today) {
    final date = menu.date;
    final canLog = date == null || date.compareTo(today) <= 0;
    return panel(c, [
      if (date != null)
        sub(
          c,
          '${date == today ? "Hôm nay · " : ""}${when(DateTime.parse(date))}',
        ),
      heading(
        menu.name,
        action: IconButton(
          tooltip: 'Sửa thực đơn',
          onPressed: () => edit(original: menu),
          icon: const Icon(Icons.edit_outlined),
        ),
      ),
      for (final dish in menu.dishes)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: foodIcon(dish.food),
          title: Text(dish.food.name),
          subtitle: Text('${mealNames[dish.type]} · ${fmt(dish.grams)} g'),
          trailing: !canLog
              ? null
              : IconButton(
                  tooltip: 'Ghi vào nhật ký',
                  icon: const Icon(Icons.playlist_add_rounded),
                  onPressed: () async {
                    final food =
                        m.j.byId(dish.food.id) ?? await selectFood(c, m);
                    if (food != null && c.mounted) {
                      await editItem(
                        c,
                        m,
                        food,
                        planned: dish,
                        plannedDay: date == null
                            ? DateTime.now()
                            : DateTime.parse(date),
                      );
                    }
                  },
                ),
        ),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: () => edit(original: menu, copy: true),
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              date == null ? 'Lên kế hoạch' : 'Sao chép sang ngày khác',
            ),
          ),
          TextButton(
            onPressed: () async {
              if (await ask(
                    c,
                    'Xóa thực đơn?',
                    'Xóa “${menu.name}”. Các bữa đã ghi vẫn được giữ.',
                  ) &&
                  c.mounted) {
                await attempt(c, () => m.save((r) => r.removeMenu(menu.id)));
              }
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    ]);
  }
}

Future<FoodMenu?> editMenu(
  BuildContext c,
  JournalModel m, {
  FoodMenu? original,
  List<Meal>? meals,
  bool scheduled = false,
  bool copy = false,
}) async {
  final id = copy || original == null ? uid() : original.id;
  final dishes = [
    ...?original?.dishes,
    if (meals != null) ...FoodMenu.fromMeals(meals),
  ];
  String title =
      original?.name ??
      (meals == null ? '' : 'Thực đơn ${when(meals.first.wall)}');
  DateTime? date = original?.date == null
      ? null
      : DateTime.parse(original!.date!);
  if (scheduled && (copy || date == null)) {
    date = await pickDate(c, shift(DateTime.now(), 1));
    if (date == null || !c.mounted) return null;
  }
  final saved = await sheet<FoodMenu>(
    c,
    date == null ? 'Thực đơn của tôi' : 'Kế hoạch bữa ăn',
    StatefulBuilder(
      builder: (ctx, set) {
        Future<void> configure([int? index]) async {
          final existing = index == null ? null : dishes[index];
          final food = existing?.food ?? await selectFood(ctx, m);
          if (food == null || !ctx.mounted) return;
          final dish = await portionForMenu(ctx, food, existing);
          if (dish != null && ctx.mounted) {
            set(() {
              if (index == null) {
                dishes.add(dish);
              } else {
                dishes[index] = dish;
              }
            });
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              initialValue: title,
              maxLength: 100,
              onChanged: (s) => title = s,
              decoration: const InputDecoration(labelText: 'Tên thực đơn'),
            ),
            if (date != null)
              TextButton.icon(
                onPressed: () async {
                  final d = await pickDate(ctx, date!);
                  if (d != null && ctx.mounted) set(() => date = d);
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(when(date!)),
              ),
            for (final (i, d) in dishes.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => configure(i),
                title: Text(d.food.name),
                subtitle: Text('${mealNames[d.type]} · ${fmt(d.grams)} g'),
                trailing: IconButton(
                  tooltip: 'Bỏ món',
                  onPressed: () => set(() => dishes.removeAt(i)),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => configure(),
              icon: const Icon(Icons.add),
              label: const Text('Thêm món vào thực đơn'),
            ),
            gap(),
            Submit(date == null ? 'Lưu thực đơn' : 'Lưu kế hoạch', () async {
              final menu = FoodMenu(
                id,
                title,
                date == null ? null : day(date!),
                dishes,
              );
              await m.save((r) => r.saveMenu(menu));
              if (ctx.mounted) Navigator.pop(ctx, menu);
            }),
          ],
        );
      },
    ),
  );
  if (saved != null && c.mounted) {
    toast(
      c,
      saved.date == null
          ? 'Đã lưu trong Thực đơn → Đã lưu'
          : 'Đã lưu kế hoạch bữa ăn',
    );
  }
  return saved;
}

Future<MenuDish?> portionForMenu(BuildContext c, Food food, MenuDish? current) {
  String kind = current?.type ?? mealAt(DateTime.now().hour);
  String grams = current?.grams.toString() ?? '';
  return sheet<MenuDish>(
    c,
    food.name,
    StatefulBuilder(
      builder: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final k in mealNames.keys)
                ChoiceChip(
                  label: Text(mealNames[k]!),
                  selected: kind == k,
                  onSelected: (_) => set(() => kind = k),
                ),
            ],
          ),
          gap(),
          numberField(
            'Khối lượng',
            'g',
            (s) => grams = s,
            initial: grams,
            positive: true,
            required: true,
          ),
          gap(),
          Submit('Xác nhận khẩu phần', () async {
            final g = number(grams, positive: true, required: true)!;
            Navigator.pop(ctx, MenuDish(kind, food, g));
          }),
        ],
      ),
    ),
  );
}
