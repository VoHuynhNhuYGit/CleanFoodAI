part of '../../app.dart';

void goals(BuildContext c, JournalModel m) {
  var date = m.date;
  final current = m.j.goal(date);
  final values = [for (int i = 0; i < 4; i++) current?[i]?.toString() ?? ''];
  final form = GlobalKey<FormState>();
  sheet(
    c,
    'Mục tiêu cá nhân',
    StatefulBuilder(
      builder: (ctx, set) => Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            sub(
              ctx,
              'Đặt chỉ tiêu theo ngày nếu bạn muốn. Để trống những mục không cần theo dõi.',
            ),
            TextButton.icon(
              onPressed: () async {
                final d = await pickDate(ctx, date);
                if (d != null && ctx.mounted) set(() => date = d);
              },
              icon: const Icon(Icons.calendar_month),
              label: Text('Hiệu lực từ ${when(date)}'),
            ),
            for (int i = 0; i < 4; i++) ...[
              numberField(
                nutrients[i],
                units[i],
                (v) => values[i] = v,
                initial: values[i],
                positive: true,
              ),
              gap(),
            ],
            Submit('Lưu mục tiêu', () async {
              if (!form.currentState!.validate()) return;
              final value = Nutrition(
                values.map((s) => number(s, positive: true)),
              );
              await m.save((r) => r.target(day(date), value));
              if (ctx.mounted) Navigator.pop(ctx);
            }),
            TextButton(
              onPressed: () async {
                if (await attempt(
                      ctx,
                      () => m.save((r) => r.target(day(date), null)),
                    ) &&
                    ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Tắt mục tiêu từ ngày đã chọn'),
            ),
          ],
        ),
      ),
    ),
  );
}

class Analytics extends StatefulWidget {
  final JournalModel m;
  const Analytics(this.m, {super.key});
  @override
  State<Analytics> createState() => _AnalyticsState();
}

class _AnalyticsState extends State<Analytics> {
  int mode = 1;
  bool lines = false;
  @override
  Widget build(BuildContext c) {
    final m = widget.m, d = m.date;
    final start = switch (mode) {
      0 => shift(d, 0),
      1 => shift(d, 1 - d.weekday),
      _ => DateTime(d.year, d.month),
    };
    final end = switch (mode) {
      0 => start,
      1 => shift(start, 6),
      _ => DateTime(d.year, d.month + 1, 0),
    };
    final p = Period(m.j.meals, start, end), s = p.summary;
    final shares = s.shares;
    final xs = p.series;
    final bottom = AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: xs.length > 7 ? 6 : 1,
        reservedSize: 30,
        getTitlesWidget: (v, _) => v >= 0 && v < xs.length
            ? Text('${p.dates[v.toInt()].day}')
            : const SizedBox.shrink(),
      ),
    );
    final titles = FlTitlesData(
      show: true,
      topTitles: const AxisTitles(),
      leftTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      bottomTitles: bottom,
    );
    final color = primary(c);
    return page(c, 'Thống kê', [
      Wrap(
        spacing: 8,
        children: [
          for (final (i, n) in ['Ngày', 'Tuần', 'Tháng'].indexed)
            ChoiceChip(
              label: Text(n),
              selected: i == mode,
              onSelected: (_) => setState(() => mode = i),
            ),
        ],
      ),
      dateBar(c, d, m.selectDate),
      gap(),
      if (p.recorded == 0)
        empty(
          c,
          Icons.bar_chart,
          'Chưa có bữa ăn trong khoảng này.',
          addButton(c),
        )
      else ...[
        panel(c, [
          heading('${when(start)} – ${when(end)}'),
          gap(8),
          sub(c, '${p.recorded} ngày có ghi nhận · ${s.count} món'),
          gap(),
          metrics(c, s.total, summary: s, goal: mode == 0 ? m.j.goal(d) : null),
          gap(),
          for (int i = 0; i < 4; i++)
            if (p.days(i) > 0)
              sub(
                c,
                'Trung bình ${nutrients[i].toLowerCase()} · ${fmt(p.average(i))} ${units[i]} / ngày (${p.days(i)} ngày)',
              ),
        ]),
        gap(),
        if (p.days(0) > 0 && mode != 0)
          panel(c, [
            heading(
              'Năng lượng theo ngày',
              action: IconButton(
                tooltip: lines ? 'Biểu đồ cột' : 'Biểu đồ đường',
                onPressed: () => setState(() => lines = !lines),
                icon: Icon(lines ? Icons.bar_chart : Icons.show_chart),
              ),
            ),
            gap(),
            SizedBox(
              height: 200,
              child: lines
                  ? LineChart(
                      LineChartData(
                        minY: 0,
                        minX: 0,
                        maxX: xs.length - 1.0,
                        borderData: FlBorderData(show: false),
                        titlesData: titles,
                        lineBarsData: [
                          LineChartBarData(
                            color: color,
                            spots: [
                              for (final (i, x) in xs.indexed)
                                x.total[0] == null
                                    ? FlSpot.nullSpot
                                    : FlSpot(i.toDouble(), x.total[0]!),
                            ],
                          ),
                        ],
                      ),
                    )
                  : BarChart(
                      BarChartData(
                        titlesData: titles,
                        borderData: FlBorderData(show: false),
                        minY: 0,
                        barGroups: [
                          for (final (i, x) in xs.indexed)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: x.total[0] ?? 0,
                                  color: x.total[0] == null
                                      ? Colors.transparent
                                      : color,
                                  width: mode == 1 ? 16 : 5,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
            ),
            sub(c, 'Khoảng trống là ngày thiếu số liệu. Đơn vị kcal.'),
            for (final (i, x) in xs.indexed)
              if (x.count > 0)
                sub(
                  c,
                  '${when(p.dates[i])} · ${fmt(x.total[0], 0)} kcal${x.missing[0] > 0 ? " (thiếu ${x.missing[0]} món)" : ""}${m.j.goal(p.dates[i])?[0] == null ? "" : " / mục tiêu ${fmt(m.j.goal(p.dates[i])![0], 0)} kcal"}',
                ),
          ]),
        gap(),
        panel(c, [
          heading('Cơ cấu năng lượng'),
          gap(),
          if (shares.isEmpty)
            sub(
              c,
              'Cần đủ ba nhóm chất và tổng năng lượng từ các chất lớn hơn 0.',
            )
          else ...[
            SizedBox(
              height: 166,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 48,
                  sections: [
                    for (int i = 0; i < 3; i++)
                      PieChartSectionData(
                        value: shares[i],
                        color: macroColors[i + 1],
                        showTitle: false,
                        radius: 30,
                      ),
                  ],
                ),
              ),
            ),
            gap(),
            for (int i = 0; i < 3; i++)
              Row(
                children: [
                  Icon(Icons.circle, color: macroColors[i + 1], size: 12),
                  gap(6),
                  Text('${nutrients[i + 1]} · ${fmt(shares[i])}%'),
                ],
              ),
            gap(),
            sub(
              c,
              'Tính trên ${s.complete}/${s.count} món đủ cả ba chất, với hệ số 4 / 4 / 9 kcal mỗi gram.',
            ),
          ],
        ]),
      ],
    ]);
  }
}
