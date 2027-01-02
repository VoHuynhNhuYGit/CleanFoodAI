part of '../../app.dart';

class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final m = ref.watch(vm);
    final cloud = m.cloud;
    final signedIn = m.account.isNotEmpty && m.account == cloud.uid;
    final authorized = signedIn && cloud.admin;
    final narrow = MediaQuery.sizeOf(c).width < 660;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        titleSpacing: narrow ? 12 : 28,
        backgroundColor: Theme.of(c).colorScheme.surface,
        title: Row(
          children: [
            Brand(compact: narrow),
            gap(14),
            Flexible(
              child: Text(
                'Quản trị',
                style: TextStyle(fontSize: 16, color: muted(c)),
              ),
            ),
          ],
        ),
        actions: [
          if (!narrow && signedIn)
            SizedBox(
              width: 210,
              child: Text(
                cloud.email,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          IconButton(
            tooltip: 'Về ứng dụng',
            icon: const Icon(Icons.home_outlined),
            onPressed: () => c.go('/'),
          ),
          if (signedIn)
            IconButton(
              tooltip: 'Đăng xuất',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () async {
                if (await ask(c, 'Đăng xuất?', cloud.email, yes: 'Đăng xuất') &&
                    c.mounted) {
                  await attempt(c, () async {
                    await cloud.logout();
                  });
                }
              },
            ),
          gap(8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: authorized ? 1240 : 480),
            child: m.data == null
                ? m.failed
                      ? FilledButton(
                          onPressed: m.init,
                          child: const Text('Thử lại'),
                        )
                      : const CircularProgressIndicator()
                : authorized
                ? StreamBuilder(
                    stream: cloud.sessions,
                    builder: (ctx, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.data?.uid != m.account) {
                        return const Text(
                          'Phiên đã thay đổi. Vui lòng tải lại trang.',
                        );
                      }
                      return AdminDashboard(
                        key: ValueKey(m.account),
                        request: cloud.request,
                        model: m,
                      );
                    },
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: panel(c, [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: mint(c),
                        child: Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 34,
                          color: primary(c),
                        ),
                      ),
                      gap(20),
                      Text(
                        !cloud.active
                            ? 'Chưa kết nối Firebase'
                            : signedIn
                            ? 'Cần quyền quản trị'
                            : 'Đăng nhập quản trị',
                        textAlign: TextAlign.center,
                        style: Theme.of(c).textTheme.titleLarge,
                      ),
                      gap(),
                      if (!cloud.active)
                        sub(
                          c,
                          'Bản này đang chạy trên máy. Hãy kết nối Firebase hoặc chạy Firebase Emulator theo hướng dẫn trong SETUP.md.',
                        )
                      else if (signedIn) ...[
                        sub(
                          c,
                          'Tài khoản này chưa có quyền quản trị. Nếu vừa được cấp quyền, hãy kiểm tra lại.',
                        ),
                        gap(),
                        Submit('Kiểm tra lại', () async {
                          if (!await cloud.checkAdmin(refresh: true)) {
                            throw const Problem(
                              'Chưa xác nhận được quyền quản trị.',
                            );
                          }
                          await m.reload();
                        }),
                      ] else
                        _AdminLogin(m),
                      if (emulator) ...[
                        gap(),
                        Center(
                          child: sub(
                            c,
                            'Firebase Emulator · Dữ liệu thử nghiệm',
                          ),
                        ),
                      ],
                      gap(8),
                      TextButton(
                        onPressed: () => c.go('/'),
                        child: const Text('Về ứng dụng'),
                      ),
                    ], pad: 26),
                  ),
          ),
        ),
      ),
    );
  }
}

class _AdminLogin extends StatefulWidget {
  final JournalModel m;
  const _AdminLogin(this.m);
  @override
  State<_AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<_AdminLogin> {
  String email = '', pass = '';
  bool hidden = true;
  @override
  Widget build(BuildContext c) => Column(
    children: [
      if (widget.m.cloud.googleAvailable) _GoogleLogin(widget.m.cloud),
      TextField(
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        onChanged: (s) => email = s,
        decoration: const InputDecoration(
          labelText: 'Email',
          prefixIcon: Icon(Icons.mail_outline),
        ),
      ),
      gap(),
      TextField(
        obscureText: hidden,
        autofillHints: const [AutofillHints.password],
        onChanged: (s) => pass = s,
        decoration: InputDecoration(
          labelText: 'Mật khẩu',
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
            onPressed: () => setState(() => hidden = !hidden),
            icon: Icon(
              hidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
        ),
      ),
      gap(20),
      Submit('Đăng nhập', () async {
        final m = widget.m;
        if (!email.contains('@') || pass.isEmpty) {
          throw const Problem('Nhập email và mật khẩu.');
        }
        await m.cloud.logIn(0, email.trim(), pass);
      }),
    ],
  );
}

typedef AdminRequest = Future<Json> Function(String, Json);

class AdminDashboard extends StatefulWidget {
  final AdminRequest request;
  final JournalModel model;
  const AdminDashboard({super.key, required this.request, required this.model});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int tab = 0, pageIndex = 0, sequence = 0, revision = 0;
  String status = 'all', query = '';
  Json? directory, stats;
  List reports = [];
  String? error;
  bool loading = true, changing = false;
  Timer? debounce;
  final search = TextEditingController();
  AdminRequest get api => widget.request;
  JournalModel get model => widget.model;
  void update(VoidCallback change) => setState(change);
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    super.dispose();
  }

  Future<void> load({bool refresh = true}) async {
    debounce?.cancel();
    final ticket = ++sequence;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        widget.request('adminUsers', {
          'query': query,
          'page': pageIndex,
          'status': status,
        }),
        if (refresh) widget.request('adminStats', {}),
        if (tab == 2) widget.request('adminReports', {}),
      ]);
      if (!mounted || ticket != sequence) return;
      final nextRevision = tab == 1
          ? await widget.model.refreshCatalog()
          : revision;
      if (!mounted || ticket != sequence) return;
      setState(() {
        directory = results.first;
        if (refresh) stats = results[1];
        if (tab == 2) reports = results.last['reports'];
        revision = nextRevision;
        loading = false;
      });
      if (pageIndex > 0 && pageIndex * 10 >= directory!['matched']) {
        pageIndex = 0;
        await load(refresh: false);
      }
    } catch (e) {
      if (mounted && ticket == sequence) {
        setState(() {
          loading = false;
          error = explain(e);
          directory = null;
          stats = null;
          reports = [];
        });
      }
    }
  }

  void filter(String value) {
    debounce?.cancel();
    sequence++;
    setState(() {
      query = value.trim();
      pageIndex = 0;
      loading = true;
    });
    debounce = Timer(
      const Duration(milliseconds: 300),
      () => load(refresh: stats == null),
    );
  }

  @override
  Widget build(BuildContext c) {
    final width = MediaQuery.sizeOf(c).width;
    final small = width < 720;
    final total = directory?['total'] as int?;
    final disabled = directory?['disabled'] as int?;
    const tabs = [
      (Icons.people_outline_rounded, 'Người dùng'),
      (Icons.restaurant_menu_rounded, 'Món ăn'),
      (Icons.rate_review_outlined, 'Phản hồi AI'),
    ];
    final metrics = [
      _Metric(
        'Tài khoản',
        total,
        Icons.group_outlined,
        'Firebase Auth',
        featured: true,
      ),
      _Metric(
        'Đã khóa',
        disabled,
        Icons.lock_outline_rounded,
        total == null ? '' : '${total - disabled!} đang mở',
        warm: true,
      ),
      _Metric(
        'Bữa đã đồng bộ',
        stats?['meals'],
        Icons.ramen_dining_rounded,
        '${stats?['scanned'] ?? '—'} bữa có ghi nhận quét',
      ),
      _Metric(
        'Phản hồi AI',
        stats?['reports'],
        Icons.forum_outlined,
        'Do người dùng gửi',
      ),
    ];
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 14 : 32,
        vertical: small ? 18 : 32,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tổng quan',
                    style: TextStyle(
                      fontSize: small ? 26 : 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.8,
                    ),
                  ),
                  sub(
                    c,
                    emulator
                        ? 'Firebase Emulator · Dữ liệu thử nghiệm'
                        : 'Dữ liệu đám mây · Không gồm hồ sơ khách',
                  ),
                ],
              ),
            ),
            if (small)
              IconButton(
                tooltip: 'Tải lại',
                onPressed: loading || changing ? null : load,
                icon: const Icon(Icons.refresh),
              )
            else
              OutlinedButton.icon(
                onPressed: loading || changing ? null : load,
                icon: const Icon(Icons.refresh),
                label: const Text('Tải lại'),
              ),
          ],
        ),
        gap(22),
        if (directory != null) ...[
          LayoutBuilder(
            builder: (c, box) {
              final n = box.maxWidth >= 930
                  ? 4
                  : box.maxWidth >= 300
                  ? 2
                  : 1;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final item in metrics)
                    SizedBox(
                      width: (box.maxWidth - 12 * (n - 1)) / n,
                      child: item,
                    ),
                ],
              );
            },
          ),
          gap(24),
        ],
        panel(c, [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (i, item) in tabs.indexed)
                Material(
                  color: tab == i ? mint(c) : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                  child: Semantics(
                    selected: tab == i,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: tab == i ? primary(c) : muted(c),
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: changing || tab == i
                          ? null
                          : () {
                              search.clear();
                              setState(() {
                                tab = i;
                                query = '';
                                status = 'all';
                                pageIndex = 0;
                              });
                              load();
                            },
                      icon: Icon(
                        item.$1,
                        color: tab == i ? primary(c) : muted(c),
                      ),
                      label: Text(
                        item.$2,
                        style: TextStyle(
                          color: tab == i ? primary(c) : muted(c),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          gap(12),
          if (loading || changing)
            const LinearProgressIndicator(minHeight: 2)
          else
            const Divider(height: 2),
          gap(),
          if (error != null) ...[
            Text(error!, textAlign: TextAlign.center),
            gap(),
            Center(
              child: FilledButton(
                onPressed: load,
                child: const Text('Thử lại'),
              ),
            ),
          ] else if (directory != null) ...[
            if (tab == 0) ...userPanel(c),
            if (tab == 1 && !loading) ...catalogPanel(c),
            if (tab == 2 && !loading) ...[
              heading('Gợi ý cần xem lại'),
              sub(
                c,
                'Tối đa 100 phản hồi gần nhất, mỗi tài khoản giữ một phản hồi.',
              ),
              if (reports.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Chưa có phản hồi AI.')),
                ),
              for (final row in reports)
                ListTile(
                  leading: Icon(Icons.compare_arrows, color: primary(c)),
                  title: Text('${row['prediction']} → ${row['correction']}'),
                  subtitle: Text(
                    '${row['model']} · ${when(DateTime.fromMillisecondsSinceEpoch(row['sent']))}',
                  ),
                ),
            ],
          ],
        ], pad: small ? 12 : 22),
        gap(30),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  final String label, caption;
  final int? value;
  final IconData icon;
  final bool featured, warm;
  const _Metric(
    this.label,
    this.value,
    this.icon,
    this.caption, {
    this.featured = false,
    this.warm = false,
  });
  @override
  Widget build(BuildContext c) {
    final fg = featured ? Colors.white : Theme.of(c).colorScheme.onSurface;
    final accent = featured
        ? Colors.white
        : warm
        ? const Color(0xff984600)
        : primary(c);
    return Container(
      padding: EdgeInsets.all(MediaQuery.sizeOf(c).width < 720 ? 13 : 20),
      decoration: BoxDecoration(
        color: featured ? green : Theme.of(c).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                ),
              ),
              CircleAvatar(
                radius: 18,
                backgroundColor: featured
                    ? Colors.white12
                    : warm
                    ? const Color(0xffffeed9)
                    : mint(c),
                child: Icon(icon, size: 20, color: accent),
              ),
            ],
          ),
          gap(6),
          Text(
            value?.toString() ?? '—',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
          Text(
            caption,
            style: TextStyle(
              fontSize: 13,
              color: featured ? const Color(0xffdcf4e5) : muted(c),
            ),
          ),
        ],
      ),
    );
  }
}
