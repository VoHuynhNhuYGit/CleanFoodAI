part of '../../app.dart';

class Library extends StatefulWidget {
  final JournalModel m;
  final bool stars, picker;
  const Library(this.m, {super.key, this.stars = false, this.picker = false});
  @override
  State<Library> createState() => _LibraryState();
}

class _LibraryState extends State<Library> {
  String query = '', group = 'Tất cả';
  @override
  Widget build(BuildContext c) {
    final m = widget.m;
    final list = m.j.foods
        .where(
          (f) =>
              (!widget.stars || m.j.favorites.contains(f.id)) &&
              (group == 'Tất cả' || f.category == group) &&
              f.matches(query),
        )
        .toList();
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(
          widget.picker
              ? 'Chọn món'
              : widget.stars
              ? 'Yêu thích'
              : 'Thư viện món ăn',
          action: TextButton.icon(
            onPressed: () async {
              final f = await customFood(c, m);
              if (f != null && c.mounted) {
                if (widget.picker) {
                  Navigator.pop(c, f);
                } else {
                  editItem(c, m, f);
                }
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Tạo món'),
          ),
        ),
        gap(),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Tìm theo tên món…',
          ),
          onChanged: (v) => setState(() => query = v),
        ),
        gap(),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final g in {'Tất cả', ...m.j.foods.map((f) => f.category)})
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(g),
                    selected: group == g,
                    onSelected: (_) => setState(() => group = g),
                  ),
                ),
            ],
          ),
        ),
        gap(),
        if (list.isEmpty)
          empty(
            c,
            Icons.search_off_rounded,
            widget.stars
                ? 'Chưa có món yêu thích phù hợp.'
                : m.j.foods.isEmpty && query.isEmpty
                ? 'Thư viện còn trống. Hãy tạo món đầu tiên.'
                : 'Chưa tìm thấy món phù hợp.',
            TextButton(
              onPressed: () async {
                if (widget.stars) {
                  c.go('/foods');
                  return;
                }
                final f = await customFood(c, m, query);
                if (f != null && c.mounted) {
                  if (widget.picker) {
                    Navigator.pop(c, f);
                  } else {
                    editItem(c, m, f);
                  }
                }
              },
              child: Text(widget.stars ? 'Xem thư viện' : 'Tự nhập món'),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth > 1080
            ? 3
            : box.maxWidth >= 700
            ? 2
            : 1;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 1 + (list.length / columns).ceil(),
          itemBuilder: (ctx, row) {
            if (row == 0) return header;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(columns, (col) {
                final index = (row - 1) * columns + col;
                if (index >= list.length) return const Spacer();
                final f = list[index];
                final liked = m.j.favorites.contains(f.id);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: panel(c, [
                      ListTile(
                        leading: foodIcon(f),
                        title: Text(
                          f.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${fmt(f.per100[0], 0)} kcal / 100 g\n${f.prep}',
                        ),
                        onTap: () => widget.picker
                            ? Navigator.pop(c, f)
                            : detail(c, m, f),
                        trailing: widget.picker
                            ? null
                            : IconButton(
                                tooltip: liked ? 'Bỏ yêu thích' : 'Yêu thích',
                                icon: Icon(
                                  liked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: primary(c),
                                ),
                                onPressed: () => attempt(
                                  c,
                                  () => m.save((r) => r.favorite(f, !liked)),
                                ),
                              ),
                      ),
                    ], pad: 10),
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }
}

Future<Food?> selectFood(BuildContext c, JournalModel m) => Navigator.push(
  c,
  MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(title: const Text('Tìm món')),
      body: Library(m, picker: true),
    ),
  ),
);
Future<Food?> customFood(BuildContext c, JournalModel m, [String name = '']) {
  final values = List.filled(4, '');
  final key = GlobalKey<FormState>();
  final id = uid();
  return sheet<Food>(
    c,
    'Tạo món của bạn',
    Builder(
      builder: (ctx) => Form(
        key: key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              initialValue: name,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Tên món'),
              onChanged: (v) => name = v,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Nhập tên món' : null,
            ),
            gap(8),
            sub(ctx, 'Nhập giá trị trên 100 g. Để trống nếu chưa biết.'),
            gap(),
            for (int i = 0; i < 4; i++) ...[
              numberField(nutrients[i], units[i], (v) => values[i] = v),
              gap(),
            ],
            Submit('Lưu món', () async {
              if (!key.currentState!.validate()) return;
              final f = Food(
                id,
                name.trim(),
                'Tự nhập',
                'Theo thông tin bạn cung cấp',
                '🥣',
                'Tự nhập · user_entered',
                Nutrition(values.map((s) => number(s))),
              );
              await m.save((r) => r.saveFood(f));
              if (ctx.mounted) Navigator.pop(ctx, f);
            }),
          ],
        ),
      ),
    ),
  );
}

void detail(BuildContext c, JournalModel m, Food f) => sheet(
  c,
  'Chi tiết món',
  Builder(
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: foodIcon(f),
          title: Text(f.name),
          subtitle: Text(f.prep),
        ),
        gap(),
        heading('Trong 100 g'),
        gap(),
        metrics(ctx, f.per100),
        gap(),
        sub(ctx, 'Nguồn · ${f.source}'),
        gap(),
        FilledButton(
          onPressed: () {
            Navigator.pop(ctx);
            editItem(c, m, f);
          },
          child: const Text('Chọn khẩu phần'),
        ),
      ],
    ),
  ),
);
