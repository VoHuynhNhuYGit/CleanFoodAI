part of '../../app.dart';

class HomeView extends StatelessWidget {
  final JournalModel m;
  const HomeView(this.m, {super.key});
  @override
  Widget build(BuildContext c) {
    final meals = m.j.on(m.date);
    final summary = Summary(meals.expand((e) => e.items));
    final total = summary.total, goal = m.j.goal(m.date);
    final name = m.j.settings['name'] ?? '';
    final today = day(m.date) == day(DateTime.now());
    final narrow = MediaQuery.sizeOf(c).width < 720;
    final greeting = today
        ? 'Hôm nay bạn ăn gì?'
        : 'Bữa ăn ngày ${when(m.date)}';
    final hero = LayoutBuilder(
      builder: (context, box) {
        final small = box.maxWidth < 560;
        final picture = CustomPaint(
          size: Size(small ? 102 : 238, small ? 76 : 178),
          painter: Bowl(),
        );
        return Container(
          decoration: BoxDecoration(
            color: mint(c),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: small ? 18 : 30,
            vertical: small ? 18 : 6,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                greeting,
                                style: TextStyle(
                                  fontSize: small ? 21 : 29,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.7,
                                  height: 1.15,
                                ),
                              ),
                              gap(8),
                              sub(c, 'Chụp ảnh hoặc chọn món từ thư viện.'),
                            ],
                          ),
                        ),
                        if (small) picture,
                      ],
                    ),
                    gap(),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => c.go('/scan'),
                          icon: const Icon(Icons.center_focus_strong),
                          label: Text(small ? 'Quét món' : 'Quét món ăn'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => c.go('/foods'),
                          icon: const Icon(Icons.add),
                          label: const Text('Thêm món'),
                        ),
                        if (m.account.isEmpty && m.cloud.active)
                          TextButton.icon(
                            onPressed: () => login(c, m),
                            icon: const Icon(Icons.login_rounded),
                            label: const Text('Đăng nhập'),
                          ),
                      ],
                    ),
                    gap(6),
                  ],
                ),
              ),
              if (!small) picture,
            ],
          ),
        );
      },
    );
    final progress = panel(c, [
      heading(
        'Năng lượng',
        action: IconButton(
          tooltip: 'Đặt mục tiêu',
          onPressed: () => goals(c, m),
          icon: const Icon(Icons.track_changes_rounded),
        ),
      ),
      gap(),
      Row(
        children: [
          SizedBox.square(
            dimension: narrow ? 94 : 118,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CircularProgressIndicator(
                    value: (total.ratio(0, goal) ?? 0).clamp(0, 1),
                    strokeWidth: 11,
                    strokeCap: StrokeCap.round,
                    backgroundColor: mint(c),
                    semanticsLabel: 'Tiến độ năng lượng',
                  ),
                ),
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 42,
                  color: primary(c),
                ),
              ],
            ),
          ),
          gap(22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sub(c, summary.missing[0] > 0 ? 'Phần đã biết' : 'Đã ghi nhận'),
                Text(
                  '${fmt(total[0], 0)} kcal',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (goal?[0] != null)
                  sub(c, 'Mục tiêu ${fmt(goal![0], 0)} kcal')
                else
                  TextButton(
                    onPressed: () => goals(c, m),
                    child: const Text('Đặt mục tiêu'),
                  ),
                if (summary.missing[0] > 0)
                  sub(c, '${summary.missing[0]} món thiếu kcal'),
              ],
            ),
          ),
        ],
      ),
      gap(20),
      sub(
        c,
        meals.isEmpty
            ? 'Chưa có bữa ăn nào trong ngày này.'
            : '${meals.length} bữa ăn  ·  ${summary.count} món đã lưu',
      ),
    ]);
    final macros = panel(c, [
      heading('Dinh dưỡng'),
      gap(26),
      for (int i = 1; i < 4; i++) ...[
        Row(
          children: [
            Icon(Icons.circle, color: macroColors[i], size: 12),
            gap(8),
            Expanded(child: Text(nutrients[i])),
            Text(
              '${fmt(total[i])}${goal?[i] == null ? "" : " / ${fmt(goal![i])}"} g',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        gap(7),
        if (goal?[i] != null)
          LinearProgressIndicator(
            borderRadius: BorderRadius.circular(8),
            minHeight: 8,
            backgroundColor: mint(c),
            color: macroColors[i],
            value: (total.ratio(i, goal) ?? 0).clamp(0, 1),
          )
        else
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: mint(c),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        if (summary.missing[i] > 0)
          sub(c, '${summary.missing[i]} món chưa có dữ liệu'),
        gap(19),
      ],
    ]);
    return page(
      c,
      name == '' ? (narrow ? 'CleanFoodAI' : 'Trang chủ') : 'Chào, $name!',
      [
        if (narrow) dateBar(c, m.date, m.selectDate),
        hero,
        gap(20),
        duo(progress, macros),
        gap(22),
        heading(
          'Bữa ăn gần đây',
          action: TextButton(
            onPressed: () => c.go('/diary'),
            child: const Text('Nhật ký  →'),
          ),
        ),
        gap(8),
        if (meals.isEmpty)
          panel(c, [
            ListTile(
              leading: Icon(
                Icons.ramen_dining_rounded,
                color: primary(c),
                size: 32,
              ),
              title: const Text('Bắt đầu với món đầu tiên'),
              subtitle: const Text('Chọn một món để ghi vào nhật ký.'),
              trailing: const Icon(Icons.add_circle_outline),
              onTap: () => c.go('/foods'),
            ),
          ])
        else
          for (final meal in meals.take(3)) mealTile(c, m, meal),
        gap(),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final i in [8, 3, 5, 6])
              ActionChip(
                avatar: Icon(destinations[i].$3, size: 18),
                label: Text(destinations[i].$2),
                onPressed: () => c.go(destinations[i].$1),
              ),
          ],
        ),
        if (m.j.settings['intro'] != true) ...[
          gap(),
          panel(c, [
            heading('Lần đầu dùng CleanFoodAI?'),
            gap(8),
            sub(
              c,
              'Quét một món, kiểm tra tên và nhập số gram. Chỉ khi bạn bấm lưu, nhật ký mới thay đổi.',
            ),
            Wrap(
              children: [
                TextButton(
                  onPressed: () => onboarding(c, m),
                  child: const Text('Xem hướng dẫn'),
                ),
                TextButton(
                  onPressed: () =>
                      m.save((r) => r.preferences({'intro': true})),
                  child: const Text('Bỏ qua'),
                ),
              ],
            ),
          ]),
        ],
      ],
      action: narrow
          ? IconButton(
              tooltip: 'Cá nhân',
              onPressed: () => c.go('/profile'),
              icon: const Icon(Icons.account_circle_outlined),
            )
          : dateBar(c, m.date, m.selectDate),
    );
  }
}

void onboarding(BuildContext c, JournalModel m) => sheet(
  c,
  'Làm quen với CleanFoodAI',
  Builder(
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: CustomPaint(size: const Size(224, 168), painter: Bowl()),
        ),
        for (final pair in [
          ('1. Chụp rõ một món', 'Chọn ảnh có sẵn hoặc dùng camera khi cần.'),
          (
            '2. Kiểm tra tên món',
            'AI có thể nhầm. Bạn có thể tìm món khác hoặc tự nhập.',
          ),
          (
            '3. Xác nhận khẩu phần',
            'Nhập gram phần ăn được. Dinh dưỡng là ước tính theo nguồn tham khảo, không phải số đo từ ảnh.',
          ),
        ])
          ListTile(title: Text(pair.$1), subtitle: Text(pair.$2)),
        TextButton(
          onPressed: () => goals(ctx, m),
          child: const Text('Đặt mục tiêu (tùy chọn)'),
        ),
        Submit('Bắt đầu', () async {
          await m.save((r) => r.preferences({'intro': true}));
          if (ctx.mounted) Navigator.pop(ctx);
        }),
      ],
    ),
  ),
);
