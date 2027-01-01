part of '../../app.dart';

Future<void> editItem(
  BuildContext c,
  JournalModel m,
  Food start, {
  Meal? parent,
  Entry? item,
  String? scan,
  MenuDish? planned,
  DateTime? plannedDay,
}) async {
  final op = uid(), entryId = uid(), mealId = uid();
  var food = start;
  int inputVersion = 0;
  final weight = item?.grams ?? planned?.grams;
  var grams = weight == null
      ? ''
      : weight
            .toString()
            .replaceFirst(RegExp(r'\.0$'), '')
            .replaceAll('.', ',');
  final time = DateTime.now(), base = parent?.wall ?? plannedDay ?? m.date;
  var selected = DateTime(
    base.year,
    base.month,
    base.day,
    parent?.wall.hour ?? time.hour,
    parent?.wall.minute ?? time.minute,
  );
  String kind = parent?.type ?? planned?.type ?? mealAt(time.hour),
      memo = parent?.note ?? '';
  bool ack = false, changedTime = false;
  Meal? target = parent;
  final success = await sheet<bool>(
    c,
    item == null ? 'Khẩu phần & dinh dưỡng' : 'Sửa món',
    StatefulBuilder(
      builder: (ctx, set) {
        Nutrition? n;
        double? g;
        try {
          g = number(grams, positive: true, required: true);
          n = food.per100.portion(g!);
        } on Problem {
          n = null;
        }
        final adding = target != null && item == null;
        final matches = m.j.on(selected).where((e) => e.type == kind);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: foodIcon(food),
              title: Text(food.name),
              subtitle: Text(food.prep),
              trailing: TextButton(
                onPressed: () async {
                  final pick = await selectFood(ctx, m);
                  if (pick != null && ctx.mounted) {
                    set(() {
                      food = pick;
                      ack = false;
                    });
                  }
                },
                child: const Text('Đổi món'),
              ),
            ),
            gap(),
            KeyedSubtree(
              key: ValueKey(inputVersion),
              child: numberField(
                'Khối lượng ăn được',
                'g',
                (s) => set(() => grams = s),
                initial: grams,
                positive: true,
                required: true,
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final a in [50, 100, 150, 200])
                  ActionChip(
                    label: Text('$a g'),
                    onPressed: () => set(() {
                      grams = '$a';
                      inputVersion++;
                    }),
                  ),
              ],
            ),
            gap(),
            sub(ctx, '${food.source} · ${fmt(food.per100[0], 0)} kcal / 100 g'),
            gap(),
            if (n != null) ...[
              panel(ctx, [
                heading('Ước tính khẩu phần'),
                gap(),
                metrics(ctx, n),
              ], color: mint(ctx)),
              if (n.missing)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: ack,
                  onChanged: (v) => set(() => ack = v!),
                  title: const Text(
                    'Tôi hiểu một số giá trị còn thiếu và muốn lưu phần đã biết.',
                  ),
                ),
            ],
            gap(),
            heading(adding ? 'Thêm vào bữa đã chọn' : 'Thông tin bữa ăn'),
            if (parent != null && item != null && parent.items.length > 1)
              sub(
                ctx,
                'Đổi giờ hoặc loại bữa sẽ chuyển cả ${parent.items.length} món.',
              ),
            if (!adding) ...[
              Wrap(
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.today),
                    label: Text(when(selected)),
                    onPressed: () async {
                      final d = await pickDate(ctx, selected);
                      if (d != null && ctx.mounted) {
                        set(() {
                          changedTime = true;
                          selected = DateTime(
                            d.year,
                            d.month,
                            d.day,
                            selected.hour,
                            selected.minute,
                          );
                        });
                      }
                    },
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text(clock(selected)),
                    onPressed: () async {
                      final t = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(selected),
                      );
                      if (t != null && ctx.mounted) {
                        set(() {
                          changedTime = true;
                          selected = DateTime(
                            selected.year,
                            selected.month,
                            selected.day,
                            t.hour,
                            t.minute,
                          );
                        });
                      }
                    },
                  ),
                ],
              ),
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
              if (parent == null)
                for (final meal in matches)
                  TextButton(
                    onPressed: () => set(() => target = meal),
                    child: Text(
                      'Thêm vào ${mealNames[kind]} lúc ${clock(meal.wall)}',
                    ),
                  ),
              gap(8),
              TextFormField(
                initialValue: memo,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú (tùy chọn)',
                ),
                maxLength: 300,
                onChanged: (v) => memo = v,
              ),
            ] else
              ListTile(
                title: Text(
                  '${mealNames[target!.type]} · ${clock(target!.wall)} · ${when(target!.wall)}',
                ),
                trailing: parent == null
                    ? TextButton(
                        onPressed: () => set(() => target = null),
                        child: const Text('Tạo bữa mới'),
                      )
                    : null,
              ),
            gap(),
            Submit(
              'Lưu bữa ăn',
              n == null || n.missing && !ack
                  ? null
                  : () async {
                      final next =
                          item?.change(food, g!) ??
                          Entry(
                            entryId,
                            op,
                            food,
                            g!,
                            scan != null
                                ? 'scan'
                                : food.category == 'Tự nhập'
                                ? 'manual'
                                : 'library',
                            scan,
                          );
                      final entries = [
                        if (target != null)
                          for (final e in target!.items)
                            e.id == item?.id ? next : e,
                        if (item == null) next,
                      ];
                      final updated = target == null
                          ? Meal(
                              mealId,
                              kind,
                              memo,
                              selected.millisecondsSinceEpoch,
                              selected.timeZoneOffset.inMinutes,
                              entries,
                            )
                          : target!.revise(
                              entries,
                              time: changedTime && !adding ? selected : null,
                              kind: adding ? null : kind,
                              memo: adding ? null : memo,
                            );
                      await m.save((r) => r.commit(updated, op));
                      m.selectDate(updated.wall);
                      if (ctx.mounted) Navigator.pop(ctx, true);
                    },
            ),
          ],
        );
      },
    ),
  );
  if (success == true && c.mounted) {
    toast(c, 'Đã lưu vào nhật ký');
    c.go('/diary');
  }
}

Widget mealTile(
  BuildContext c,
  JournalModel m,
  Meal meal, {
  bool edit = false,
}) {
  final summary = meal.summary;
  Future<void> remove([Entry? item]) async {
    final whole = item == null || meal.items.length == 1;
    if (!await ask(
          c,
          whole ? 'Xóa cả bữa?' : 'Xóa món?',
          whole
              ? 'Bữa ăn và các món bên trong sẽ được xóa.'
              : 'Xóa ${item.food.name} khỏi bữa này?',
        ) ||
        !c.mounted) {
      return;
    }
    final op = uid();
    await attempt(
      c,
      () => m.save(
        (r) => whole
            ? r.remove(meal)
            : r.commit(
                meal.revise(meal.items.where((e) => e.id != item.id).toList()),
                op,
              ),
      ),
    );
  }

  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: panel(c, [
      Row(
        children: [
          Expanded(
            child: Text(
              '${mealNames[meal.type]} · ${clock(meal.wall)}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            '${fmt(summary.total[0], 0)} kcal',
            style: TextStyle(color: primary(c), fontWeight: FontWeight.bold),
          ),
          if (edit)
            IconButton(
              tooltip: 'Xóa bữa',
              onPressed: () => remove(),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      if (summary.missing[0] > 0)
        sub(c, 'Thiếu năng lượng ở ${summary.missing[0]} món'),
      if (meal.note.isNotEmpty) sub(c, meal.note),
      for (final e in meal.items)
        ListTile(
          leading: foodIcon(e.food),
          title: Text(e.food.name),
          subtitle: Text(
            '${fmt(e.grams)} g · ${fmt(e.total[0], 0)} kcal${e.total.missing ? " · Thiếu dữ liệu" : ""}',
          ),
          onTap: () => editItem(c, m, e.food, parent: meal, item: e),
          trailing: edit
              ? IconButton(
                  tooltip: 'Xóa món',
                  onPressed: () => remove(e),
                  icon: const Icon(Icons.remove_circle_outline),
                )
              : const Icon(Icons.chevron_right),
        ),
      if (edit) ...[
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Tổng dinh dưỡng bữa'),
          children: [metrics(c, summary.total, summary: summary)],
        ),
        TextButton.icon(
          onPressed: () async {
            final f = await selectFood(c, m);
            if (f != null && c.mounted) editItem(c, m, f, parent: meal);
          },
          icon: const Icon(Icons.add),
          label: const Text('Thêm vào bữa này'),
        ),
      ],
    ], pad: 16),
  );
}

class DiaryView extends StatelessWidget {
  final JournalModel m;
  const DiaryView(this.m, {super.key});
  @override
  Widget build(BuildContext c) {
    final list = m.j.on(m.date);
    final summary = Summary(list.expand((e) => e.items));
    return page(
      c,
      'Nhật ký',
      [
        dateBar(c, m.date, m.selectDate),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () => c.go('/menus'),
              icon: const Icon(Icons.event_note_outlined),
              label: const Text('Thực đơn'),
            ),
            if (list.isNotEmpty)
              TextButton.icon(
                onPressed: () => editMenu(c, m, meals: list),
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Lưu thực đơn'),
              ),
          ],
        ),
        gap(),
        if (list.isEmpty)
          empty(
            c,
            Icons.menu_book,
            'Chưa ghi nhận bữa ăn trong ngày này.',
            addButton(c),
          )
        else ...[
          panel(c, [
            heading('Tổng đã ghi nhận'),
            gap(),
            metrics(c, summary.total, summary: summary),
          ]),
          gap(),
          for (final meal in list) mealTile(c, m, meal, edit: true),
        ],
      ],
      action: IconButton(
        tooltip: 'Thêm món',
        icon: const Icon(Icons.add_circle_outline),
        onPressed: () => c.go('/foods'),
      ),
    );
  }
}
