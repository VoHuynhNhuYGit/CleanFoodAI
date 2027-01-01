part of '../../app.dart';

extension _AdminCatalog on _AdminDashboardState {
  List<Widget> catalogPanel(BuildContext c) {
    final foods = model.j.foods
        .where((f) => f.category != 'Tự nhập' && f.matches(query))
        .toList();
    return [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Text(
            'Danh mục chung · ${foods.length}',
            style: Theme.of(c).textTheme.titleLarge,
          ),
          FilledButton.icon(
            onPressed: changing ? null : () => editFood(c),
            icon: const Icon(Icons.add),
            label: const Text('Thêm món'),
          ),
        ],
      ),
      gap(),
      sub(
        c,
        'Phiên bản $revision · Thay đổi áp dụng cho lần chọn món tiếp theo sau khi thiết bị cập nhật.',
      ),
      gap(),
      TextField(
        controller: search,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Tìm món trong danh mục',
        ),
        onChanged: (s) => update(() {
          query = s;
          pageIndex = 0;
        }),
      ),
      gap(),
      if (foods.isEmpty) const Center(child: Text('Không có món phù hợp.')),
      for (final f in foods.skip(pageIndex * 10).take(10))
        ListTile(
          leading: MediaQuery.sizeOf(c).width > 500 ? foodIcon(f) : null,
          title: Text(f.name),
          subtitle: Text('${f.category} · ${fmt(f.per100[0])} kcal/100 g'),
          onTap: changing ? null : () => editFood(c, f),
          trailing: PopupMenuButton<String>(
            enabled: !changing,
            tooltip: 'Thao tác với ${f.name}',
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Sửa món')),
              PopupMenuItem(value: 'remove', child: Text('Gỡ khỏi thư viện')),
            ],
            onSelected: (action) async {
              if (action == 'edit') {
                await editFood(c, f);
                return;
              }
              if (await ask(
                    c,
                    'Gỡ ${f.name}?',
                    'Món sẽ ẩn khỏi thư viện chung. Các bữa đã lưu vẫn giữ số liệu cũ.',
                    yes: 'Gỡ món',
                  ) &&
                  c.mounted) {
                update(() => changing = true);
                await attempt(c, () async {
                  await api('adminPublishFood', {
                    'id': f.id,
                    'revision': revision,
                    'food': null,
                  });
                });
                if (mounted) {
                  update(() {
                    changing = false;
                    pageIndex = 0;
                  });
                  await load();
                }
              }
            },
          ),
        ),
      Row(
        children: [
          Expanded(child: sub(c, 'Trang ${pageIndex + 1}')),
          IconButton(
            tooltip: 'Trang trước',
            onPressed: pageIndex == 0 ? null : () => update(() => pageIndex--),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Trang sau',
            onPressed: (pageIndex + 1) * 10 >= foods.length
                ? null
                : () => update(() => pageIndex++),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ];
  }

  Future<void> editFood(BuildContext c, [Food? original]) async {
    final key = GlobalKey<FormState>();
    final id = original?.id ?? uid();
    final fields = [
      original?.name ?? '',
      original?.category ?? '',
      original?.prep ?? '',
      original?.source ?? '',
    ];
    final values = [
      for (int i = 0; i < 4; i++) original?.per100[i]?.toString() ?? '',
    ];
    const labels = ['Tên món', 'Nhóm món', 'Cách chế biến', 'Nguồn dinh dưỡng'];
    final saved = await sheet<bool>(
      c,
      original == null ? 'Thêm món chung' : 'Sửa món chung',
      Builder(
        builder: (ctx) => Form(
          key: key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, label) in labels.indexed) ...[
                TextFormField(
                  initialValue: fields[i],
                  decoration: InputDecoration(
                    labelText: label,
                    counterText: '',
                  ),
                  maxLength: i == 2 ? 256 : 128,
                  onChanged: (s) => fields[i] = s.trim(),
                  validator: (s) {
                    if (i != 2 && (s ?? '').trim().isEmpty) {
                      return 'Vui lòng nhập thông tin';
                    }
                    if (i == 1 && s?.trim() == 'Tự nhập') {
                      return 'Nhóm này dành cho món cá nhân';
                    }
                    return null;
                  },
                ),
                gap(12),
              ],
              sub(ctx, 'Giá trị trên 100 g. Để trống chất chưa biết.'),
              gap(),
              for (int i = 0; i < 4; i++) ...[
                numberField(
                  nutrients[i],
                  units[i],
                  (s) => values[i] = s,
                  initial: values[i],
                ),
                gap(12),
              ],
              Submit('Lưu vào thư viện chung', () async {
                if (!key.currentState!.validate()) return;
                final nutrition = Nutrition(values.map((s) => number(s)));
                if (nutrition.values.every((v) => v == null)) {
                  throw const Problem('Nhập ít nhất một giá trị dinh dưỡng.');
                }
                if ((nutrition[0] ?? 0) > 1000 ||
                    nutrition.values.skip(1).any((v) => (v ?? 0) > 100)) {
                  throw const Problem(
                    'Kiểm tra lại năng lượng và số gram trên 100 g.',
                  );
                }
                final food = Food(
                  id,
                  fields[0],
                  fields[1],
                  fields[2],
                  original?.icon ?? '🥣',
                  fields[3],
                  nutrition,
                );
                await api('adminPublishFood', {
                  'revision': revision,
                  'id': id,
                  'food': food.json,
                });
                if (ctx.mounted) Navigator.pop(ctx, true);
              }),
            ],
          ),
        ),
      ),
    );
    if (saved == true && mounted) {
      search.clear();
      query = '';
      pageIndex = 0;
      await load();
      if (c.mounted && error == null) toast(c, 'Đã cập nhật thư viện chung.');
    }
  }
}
