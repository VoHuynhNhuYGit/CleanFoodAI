import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show compute, kIsWeb, Uint8List;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:share_plus/share_plus.dart';
import 'domain/models.dart';
import 'data/temp_mobile.dart'
    if (dart.library.js_interop) 'data/temp_web.dart';
import 'data/repository.dart';
import 'data/cloud.dart';
import 'data/reminders.dart';
import 'features/recognition/service.dart';
import 'core/theme.dart';
import 'shared/bowl.dart';
import 'view_model.dart';
part 'shared/widgets.dart';
part 'features/dashboard/home.dart';
part 'features/food_library/library.dart';
part 'features/meal_diary/diary.dart';
part 'features/meal_diary/menus.dart';
part 'features/recognition/scanner.dart';
part 'features/analytics/analytics.dart';
part 'features/profile/profile.dart';
part 'features/admin/admin.dart';
part 'features/admin/users.dart';
part 'features/admin/catalog.dart';

const destinations = [
  ('/', 'Trang chủ', Icons.home_rounded),
  ('/scan', 'Quét món ăn', Icons.center_focus_strong_rounded),
  ('/diary', 'Nhật ký', Icons.menu_book_rounded),
  ('/foods', 'Thư viện món ăn', Icons.restaurant_menu_rounded),
  ('/stats', 'Thống kê', Icons.bar_chart_rounded),
  ('/history', 'Lịch sử', Icons.history_rounded),
  ('/stars', 'Yêu thích', Icons.favorite_border_rounded),
  ('/profile', 'Cá nhân', Icons.person_outline_rounded),
  ('/menus', 'Thực đơn', Icons.event_note_rounded),
];
final routes = GoRouter(
  routes: [
    GoRoute(path: '/admin', builder: (_, state) => const AdminPage()),
    for (final (index, item) in destinations.indexed)
      GoRoute(path: item.$1, builder: (_, state) => Shell(index)),
  ],
);

class CleanFoodApp extends ConsumerWidget {
  const CleanFoodApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(vm.select((m) => m.account), (previous, current) {
      // Dismiss pickers, drafts and dialogs belonging to the previous session.
      routes.routerDelegate.navigatorKey.currentState?.popUntil(
        (r) => r.isFirst,
      );
    });
    final dark = ref.watch(vm.select((m) => m.data?.settings['dark'] == true));
    return MaterialApp.router(
      title: 'CleanFoodAI',
      routerConfig: routes,
      debugShowCheckedModeBanner: false,
      theme: appTheme(false),
      darkTheme: appTheme(true),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

class Shell extends ConsumerWidget {
  final int index;
  const Shell(this.index, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(vm);
    if (m.data == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Brand(),
              const SizedBox(height: 24),
              if (m.failed) ...[
                const Text('Chưa mở được dữ liệu trên máy.'),
                FilledButton(onPressed: m.init, child: const Text('Thử lại')),
              ] else ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 16),
                const Text('Đang mở nhật ký…'),
              ],
            ],
          ),
        ),
      );
    }
    final width = MediaQuery.sizeOf(context).width;
    final large = width >= 1024, rail = width >= 720;
    void navigate(int i) => context.go(destinations[i].$1);
    const mobile = [0, 2, 1, 4, 7];
    final selected = mobile.contains(index) ? mobile.indexOf(index) : 4;
    final surface = Theme.of(context).colorScheme.surface;
    final name = m.j.settings['name'] as String? ?? '';
    final content = switch (index) {
      0 => HomeView(m),
      1 => Scanner(m),
      2 => DiaryView(m),
      3 => Library(m),
      4 => Analytics(m),
      5 => History(m),
      6 => Library(m, stars: true),
      8 => MenusView(m),
      _ => Profile(m),
    };
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (rail)
              Container(
                width: large ? 238 : 84,
                color: surface,
                padding: EdgeInsets.symmetric(
                  horizontal: large ? 16 : 10,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Brand(compact: !large),
                    ),
                    const SizedBox(height: 36),
                    Expanded(
                      child: ListView(
                        children: [
                          for (final (i, d) in destinations.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Tooltip(
                                message: large ? '' : d.$2,
                                child: Material(
                                  color: index == i
                                      ? mint(context)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(15),
                                  child: InkWell(
                                    onTap: () => navigate(i),
                                    borderRadius: BorderRadius.circular(15),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 15,
                                        horizontal: large ? 16 : 4,
                                      ),
                                      child: Row(
                                        mainAxisAlignment: large
                                            ? MainAxisAlignment.start
                                            : MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            d.$3,
                                            size: 23,
                                            color: index == i
                                                ? primary(context)
                                                : muted(context),
                                          ),
                                          if (large) ...[
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Text(
                                                d.$2,
                                                style: TextStyle(
                                                  fontWeight: index == i
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  color: index == i
                                                      ? primary(context)
                                                      : muted(context),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (large)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 6,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: mint(context),
                          child: Icon(
                            Icons.person_rounded,
                            color: primary(context),
                          ),
                        ),
                        title: Text(
                          name.isNotEmpty
                              ? name
                              : (m.account.isEmpty ? 'Khách' : m.cloud.email),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          m.j.settings['sync'] == true
                              ? 'Đã bật đồng bộ'
                              : 'Lưu trên máy',
                        ),
                        onTap: () => navigate(7),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: KeyedSubtree(
                    key: ValueKey('${m.j.profile}-$index'),
                    child: content,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: rail
          ? null
          : NavigationBar(
              selectedIndex: selected,
              onDestinationSelected: (i) => navigate(mobile[i]),
              backgroundColor: surface,
              indicatorColor: mint(context),
              height: 74,
              destinations: [
                for (final i in mobile)
                  NavigationDestination(
                    icon: i == 1
                        ? Container(
                            padding: const EdgeInsets.all(9),
                            decoration: const BoxDecoration(
                              color: green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.center_focus_strong_rounded,
                              color: Colors.white,
                            ),
                          )
                        : Icon(destinations[i].$3),
                    label: i == 1 ? 'Quét' : destinations[i].$2,
                  ),
              ],
            ),
    );
  }
}
