part of '../app.dart';

class Brand extends StatelessWidget {
  final bool compact;
  const Brand({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: green,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.crop_free_rounded, color: Colors.white, size: 32),
            Icon(Icons.eco_rounded, color: Color(0xffcef3b0), size: 19),
          ],
        ),
      ),
      if (!compact) ...[
        const SizedBox(width: 9),
        Text(
          'CleanFoodAI',
          style: TextStyle(
            color: primary(context),
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -.7,
          ),
        ),
      ],
    ],
  );
}

Widget panel(
  BuildContext c,
  List<Widget> kids, {
  Color? color,
  double pad = 20,
}) => Material(
  color: color ?? Theme.of(c).colorScheme.surface,
  borderRadius: BorderRadius.circular(22),
  child: Container(
    width: double.infinity,
    padding: EdgeInsets.all(pad),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: kids,
    ),
  ),
);
Widget heading(String text, {Widget? action}) => Row(
  children: [
    Expanded(
      child: Text(
        text,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
      ),
    ),
    ?action,
  ],
);
Widget sub(BuildContext c, String s) =>
    Text(s, style: TextStyle(color: muted(c), fontSize: 14, height: 1.45));
Widget gap([double d = 16]) => SizedBox(height: d, width: d);
Widget page(
  BuildContext c,
  String title,
  List<Widget> children, {
  Widget? action,
}) => ListView(
  padding: EdgeInsets.all(MediaQuery.sizeOf(c).width < 720 ? 16 : 28),
  children: [
    Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: MediaQuery.sizeOf(c).width < 720 ? 25 : 31,
              fontWeight: FontWeight.w800,
              letterSpacing: -.65,
            ),
          ),
        ),
        ?action,
      ],
    ),
    gap(20),
    ...children,
    gap(32),
  ],
);
Widget duo(Widget a, Widget b, {double breakpoint = 720}) => LayoutBuilder(
  builder: (_, box) => box.maxWidth < breakpoint
      ? Column(children: [a, gap(), b])
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: a),
            gap(20),
            Expanded(child: b),
          ],
        ),
);
void toast(BuildContext c, String s) {
  if (c.mounted) {
    ScaffoldMessenger.of(c)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s)));
  }
}

String explain(Object e) =>
    e is Problem ? e.message : 'Chưa thể hoàn tất. Hãy thử lại.';
Future<bool> attempt(BuildContext c, Future<void> Function() fn) async {
  try {
    await fn();
    return true;
  } catch (e) {
    if (c.mounted) toast(c, explain(e));
    return false;
  }
}

Future<bool> ask(
  BuildContext c,
  String title,
  String detail, {
  String yes = 'Xóa',
}) async =>
    (await showDialog<bool>(
      context: c,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(yes),
          ),
        ],
      ),
    )) ==
    true;
Future<T?> sheet<T>(BuildContext c, String title, Widget child) =>
    showModalBottomSheet<T>(
      context: c,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 620),
      builder: (ctx) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          22,
          0,
          22,
          24 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(
              title,
              action: IconButton(
                tooltip: 'Đóng',
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close),
              ),
            ),
            gap(),
            child,
          ],
        ),
      ),
    );
Future<DateTime?> pickDate(BuildContext c, DateTime d) => showDatePicker(
  context: c,
  initialDate: d,
  firstDate: DateTime(1900),
  lastDate: DateTime(2200),
);
String when(DateTime d) => DateFormat('dd/MM/yyyy', 'vi').format(d);
String clock(DateTime d) => DateFormat('HH:mm', 'vi').format(d);
Widget dateBar(BuildContext c, DateTime date, ValueChanged<DateTime> change) =>
    Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Ngày trước',
          onPressed: () => change(shift(date, -1)),
          icon: const Icon(Icons.chevron_left),
        ),
        Flexible(
          child: TextButton.icon(
            onPressed: () async {
              final d = await pickDate(c, date);
              if (d != null) change(d);
            },
            icon: const Icon(Icons.calendar_today_outlined, size: 17),
            label: Text(
              day(date) == day(DateTime.now()) ? 'Hôm nay' : when(date),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Ngày sau',
          onPressed: () => change(shift(date, 1)),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
Widget foodIcon(Food f) => CircleAvatar(
  radius: 24,
  backgroundColor: const Color(0xffeff5e7),
  child: Text(f.icon, style: const TextStyle(fontSize: 24)),
);
Widget empty(BuildContext c, IconData icon, String text, Widget action) =>
    panel(c, [
      gap(),
      Icon(icon, size: 42, color: primary(c)),
      gap(),
      Text(text, textAlign: TextAlign.center),
      gap(),
      Center(child: action),
      gap(),
    ]);
Widget addButton(BuildContext c) => FilledButton.icon(
  onPressed: () => c.go('/foods'),
  icon: const Icon(Icons.add),
  label: const Text('Thêm món'),
);

class Submit extends StatefulWidget {
  final String label;
  final Future<void> Function()? run;
  const Submit(this.label, this.run, {super.key});
  @override
  State<Submit> createState() => _SubmitState();
}

class _SubmitState extends State<Submit> {
  bool busy = false;
  String? error;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error != null)
        Text(error!, style: TextStyle(color: Theme.of(c).colorScheme.error)),
      FilledButton(
        onPressed: busy || widget.run == null
            ? null
            : () async {
                setState(() {
                  busy = true;
                  error = null;
                });
                try {
                  await widget.run!();
                } catch (e) {
                  error = explain(e);
                } finally {
                  if (mounted) setState(() => busy = false);
                }
              },
        child: busy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(widget.label),
      ),
    ],
  );
}

Widget numberField(
  String label,
  String unit,
  ValueChanged<String> update, {
  String? initial,
  bool positive = false,
  bool required = false,
}) => TextFormField(
  initialValue: initial,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  decoration: InputDecoration(labelText: label, suffixText: unit),
  onChanged: update,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  validator: (s) {
    try {
      number(s ?? '', positive: positive, required: required);
      return null;
    } on Problem catch (e) {
      return e.message;
    }
  },
);
Widget metrics(
  BuildContext c,
  Nutrition n, {
  Summary? summary,
  Nutrition? goal,
}) => Column(
  children: [
    for (int i = 0; i < 4; i++) ...[
      if (i != 0) gap(13),
      Row(
        children: [
          Icon(
            Icons.circle,
            size: 10,
            color: i == 0 ? primary(c) : macroColors[i],
          ),
          gap(8),
          Expanded(child: Text(nutrients[i])),
          Text(
            '${fmt(n[i], i == 0 ? 0 : 1)} ${units[i]}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      if (n[i] == null || summary != null && summary.missing[i] > 0)
        Align(
          alignment: Alignment.centerLeft,
          child: sub(
            c,
            summary == null
                ? 'Chưa có dữ liệu'
                : 'Thiếu số liệu ở ${summary.missing[i]} món',
          ),
        ),
      if (goal?[i] != null) ...[
        gap(6),
        LinearProgressIndicator(
          value: (n.ratio(i, goal) ?? 0).clamp(0, 1),
          minHeight: 7,
          color: macroColors[i],
          borderRadius: BorderRadius.circular(6),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: sub(c, 'Mục tiêu ${fmt(goal![i])} ${units[i]}'),
        ),
      ],
    ],
  ],
);
