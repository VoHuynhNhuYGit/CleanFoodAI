part of '../../app.dart';

class Profile extends StatelessWidget {
  final JournalModel m;
  const Profile(this.m, {super.key});
  @override
  Widget build(BuildContext c) {
    final linked = m.account.isNotEmpty;
    final cloud = m.cloud;
    final name = m.j.settings['name'] ?? '';
    return page(c, 'Cá nhân', [
      panel(c, [
        ListTile(
          leading: CircleAvatar(
            backgroundColor: mint(c),
            child: const Icon(Icons.person),
          ),
          title: Text(
            name == '' ? (linked ? 'Tài khoản của tôi' : 'Khách') : name,
          ),
          subtitle: Text(linked ? cloud.email : 'Dữ liệu riêng trên thiết bị'),
          trailing: IconButton(
            tooltip: 'Sửa tên',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              String next = name;
              sheet(
                c,
                'Tên hiển thị',
                Builder(
                  builder: (ctx) => Column(
                    children: [
                      TextFormField(
                        initialValue: name,
                        maxLength: 64,
                        onChanged: (v) => next = v,
                        decoration: const InputDecoration(
                          labelText: 'Tên của bạn',
                        ),
                      ),
                      gap(),
                      Submit('Lưu', () async {
                        await m.save(
                          (r) => r.preferences({'name': next.trim()}),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (!linked && cloud.active) ...[
          sub(
            c,
            'Đăng nhập để mở thư viện món, nhật ký và thực đơn riêng. Dữ liệu khách được giữ tách biệt.',
          ),
          gap(10),
          FilledButton(
            onPressed: () => login(c, m),
            child: const Text('Đăng nhập hoặc đăng ký'),
          ),
        ],
        if (!cloud.active)
          sub(c, 'Chế độ trên máy · Chưa kết nối dịch vụ tài khoản.'),
        if (emulator) sub(c, 'Môi trường thử nghiệm Firebase Emulator'),
        if (linked) ...[
          if (cloud.admin)
            tile(
              Icons.admin_panel_settings_outlined,
              'Trang quản trị',
              () => c.go('/admin'),
            ),
          tile(Icons.feedback_outlined, 'Rút phản hồi AI đã gửi', () async {
            if (await ask(
                  c,
                  'Rút phản hồi AI?',
                  'Xóa phản hồi nhận diện mới nhất của tài khoản trên máy chủ.',
                  yes: 'Rút phản hồi',
                ) &&
                c.mounted) {
              if (await attempt(c, () async {
                    await cloud.request('reportPrediction', {'withdraw': true});
                  }) &&
                  c.mounted) {
                toast(c, 'Đã xóa phản hồi nếu có.');
              }
            }
          }),
          SwitchListTile(
            title: const Text('Đồng bộ dữ liệu'),
            subtitle: const Text(
              'Lưu và xem lại nhật ký, món tự nhập, thực đơn, kế hoạch, yêu thích, mục tiêu, tên và giao diện trên thiết bị khác. Không gồm ảnh và lịch sử quét.',
            ),
            value: m.j.settings['sync'] == true,
            onChanged: m.syncing
                ? null
                : (v) async {
                    if (v &&
                        !await ask(
                          c,
                          'Bật đồng bộ?',
                          'Gửi các nhóm dữ liệu đã nêu lên tài khoản này. Hồ sơ khách vẫn tách riêng.',
                          yes: 'Bật',
                        )) {
                      return;
                    }
                    if (!c.mounted) return;
                    await attempt(c, () async {
                      if (v) {
                        await cloud.enable(m.repo, m.j);
                        await m.reload();
                        await m.sync();
                      } else {
                        await m.save((r) => r.preferences({'sync': false}));
                      }
                    });
                  },
          ),
          if (m.j.settings['sync'] == true) ...[
            sub(
              c,
              m.syncing
                  ? 'Đang đồng bộ…'
                  : m.syncError ??
                        (m.j.pending.isEmpty
                            ? 'Đã đồng bộ'
                            : '${m.j.pending.length} thay đổi đang chờ'),
            ),
            TextButton(
              onPressed: m.syncing ? null : () => m.sync(force: true),
              child: const Text('Đồng bộ ngay'),
            ),
            for (final row in m.j.pending.where(
              (r) => r['status'] == 'conflict',
            ))
              ListTile(
                title: Text('Xung đột · ${row["entity"]}'),
                subtitle: const Text(
                  'Bản trên máy và bản trên tài khoản khác nhau.',
                ),
                onTap: () => resolve(c, m, row),
              ),
          ],
          TextButton(
            onPressed: () async {
              if (await ask(
                    c,
                    'Đăng xuất?',
                    'Dữ liệu trên máy sẽ được giữ riêng cho tài khoản này.',
                    yes: 'Đăng xuất',
                  ) &&
                  c.mounted) {
                await attempt(c, () async {
                  await cloud.logout();
                });
              }
            },
            child: const Text('Đăng xuất'),
          ),
          TextButton(
            onPressed: () => deleteUser(c, m),
            child: const Text('Xóa tài khoản'),
          ),
        ],
      ]),
      gap(),
      panel(c, [
        heading('Tiện ích'),
        for (final i in [8, 3, 5, 6])
          tile(
            destinations[i].$3,
            destinations[i].$2,
            () => c.go(destinations[i].$1),
          ),
        tile(
          Icons.track_changes_rounded,
          'Mục tiêu dinh dưỡng',
          () => goals(c, m),
        ),
        tile(
          Icons.notifications_none_rounded,
          'Nhắc bữa ăn',
          () => reminderPage(c, m),
        ),
        tile(
          Icons.download_rounded,
          'Xuất nhật ký CSV',
          () => exportPage(c, m),
        ),
      ]),
      gap(),
      panel(c, [
        heading('Cài đặt'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.dark_mode_outlined),
          title: const Text('Giao diện tối'),
          value: m.j.settings['dark'] == true,
          onChanged: (v) =>
              attempt(c, () => m.save((r) => r.preferences({'dark': v}))),
        ),
        tile(
          Icons.lock_outline,
          'Dữ liệu và quyền riêng tư',
          () => privacy(c, m),
        ),
        tile(Icons.help_outline, 'Hướng dẫn sử dụng', () => onboarding(c, m)),
        tile(
          Icons.info_outline,
          'Nguồn dữ liệu',
          () => sheet(
            c,
            'Về CleanFoodAI',
            const Text(
              'Scan Food. Know Your Nutrition.\n\nSố liệu dinh dưỡng đến từ món bạn tự nhập hoặc thư viện chung. Thành phần thực tế có thể khác tùy nguyên liệu và cách nấu.\n\nCleanFood 103 · Gợi ý tên món trên thiết bị, có thể nhầm với món ngoài tập. Ảnh không xác định chính xác khối lượng, nguyên liệu hoặc dị ứng.',
            ),
          ),
        ),
      ]),
    ]);
  }
}

Widget tile(IconData icon, String label, VoidCallback onTap) => ListTile(
  leading: Icon(icon),
  title: Text(label),
  trailing: const Icon(Icons.chevron_right),
  onTap: onTap,
);

class _GoogleLogin extends StatefulWidget {
  final Cloud cloud;
  const _GoogleLogin(this.cloud);

  @override
  State<_GoogleLogin> createState() => _GoogleLoginState();
}

class _GoogleLoginState extends State<_GoogleLogin> {
  bool busy = false;
  String? error;

  Future<void> signIn() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.cloud.signInWithGoogle();
    } catch (e) {
      error = explain(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton.icon(
        onPressed: busy ? null : signIn,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xff1f1f1f),
          side: const BorderSide(color: Color(0xff747775)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        icon: busy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Image.asset(
                'assets/google_g.png',
                width: 20,
                height: 20,
                excludeFromSemantics: true,
              ),
        label: Text(busy ? 'Đang xác thực…' : 'Tiếp tục với Google'),
      ),
      if (error != null) ...[
        gap(8),
        Semantics(
          liveRegion: true,
          child: Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const Expanded(child: Divider()),
            gap(12),
            sub(context, 'hoặc dùng email'),
            gap(12),
            const Expanded(child: Divider()),
          ],
        ),
      ),
    ],
  );
}

void login(BuildContext c, JournalModel m) {
  int mode = 0;
  String email = '', password = '', confirmation = '';
  bool hidden = true;
  sheet(
    c,
    'Tài khoản',
    StatefulBuilder(
      builder: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sub(
            ctx,
            mode == 2
                ? 'Nhập email của tài khoản để nhận liên kết đặt lại mật khẩu.'
                : 'Mỗi tài khoản có nhật ký và thực đơn riêng trên máy. Để dùng trên nhiều thiết bị, bật đồng bộ ở mục Cá nhân. Dữ liệu khách vẫn được giữ riêng.',
          ),
          gap(),
          if (mode != 2 && m.cloud.googleAvailable) _GoogleLogin(m.cloud),
          TextField(
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline),
            ),
            onChanged: (s) => email = s,
          ),
          gap(),
          if (mode != 2) ...[
            TextField(
              key: ValueKey(mode),
              obscureText: hidden,
              autofillHints: [
                mode == 1 ? AutofillHints.newPassword : AutofillHints.password,
              ],
              decoration: InputDecoration(
                labelText: 'Mật khẩu',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                  onPressed: () => set(() => hidden = !hidden),
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              onChanged: (s) => password = s,
            ),
            gap(),
          ],
          if (mode == 1) ...[
            TextField(
              obscureText: hidden,
              decoration: const InputDecoration(
                labelText: 'Nhập lại mật khẩu',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              onChanged: (s) => confirmation = s,
            ),
            gap(),
          ],
          Submit(
            ['Đăng nhập', 'Đăng ký', 'Gửi email đặt lại mật khẩu'][mode],
            () async {
              if (!RegExp(
                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
              ).hasMatch(email.trim())) {
                throw const Problem('Nhập địa chỉ email hợp lệ.');
              }
              if (mode != 2 && password.length < 6) {
                throw const Problem('Mật khẩu cần ít nhất 6 ký tự.');
              }
              if (mode == 1 && password != confirmation) {
                throw const Problem('Mật khẩu nhập lại chưa khớp.');
              }
              final action = mode;
              await m.cloud.logIn(action, email.trim(), password);
              if (action == 2 && ctx.mounted) {
                Navigator.pop(ctx);
                if (c.mounted) {
                  toast(c, 'Kiểm tra hộp thư để đặt lại mật khẩu.');
                }
              }
            },
            key: ValueKey('submit-$mode'),
          ),
          TextButton(
            onPressed: () => set(() {
              mode = mode == 0 ? 1 : 0;
              password = confirmation = '';
              hidden = true;
            }),
            child: Text(mode == 0 ? 'Tạo tài khoản mới' : 'Quay lại đăng nhập'),
          ),
          if (mode == 0)
            TextButton(
              onPressed: () => set(() => mode = 2),
              child: const Text('Quên mật khẩu?'),
            ),
        ],
      ),
    ),
  );
}

void deleteUser(BuildContext c, JournalModel m) {
  String pass = '';
  final google = m.cloud.usesGoogle;
  sheet(
    c,
    'Xóa tài khoản',
    Builder(
      builder: (ctx) => Column(
        children: [
          const Text(
            'Xóa vĩnh viễn hồ sơ tài khoản trên máy này, bản sao đám mây và thông tin đăng nhập. Hồ sơ khách được giữ nguyên.',
          ),
          gap(),
          if (google)
            const Text(
              'Sau khi xác nhận, hãy chọn lại đúng tài khoản Google để tiếp tục.',
            )
          else
            TextField(
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Xác nhận mật khẩu'),
              onChanged: (s) => pass = s,
            ),
          gap(),
          Submit('Xóa vĩnh viễn', () async {
            if (!await ask(
              ctx,
              'Xác nhận xóa tài khoản?',
              'Bạn không thể hoàn tác thao tác này.',
            )) {
              return;
            }
            final accountRepo = m.repo;
            await m.cloud.erase(pass);
            await accountRepo.clear('all');
          }),
        ],
      ),
    ),
  );
}

void resolve(BuildContext c, JournalModel m, RowData row) => sheet(
  c,
  'Xử lý xung đột',
  Builder(
    builder: (ctx) => Column(
      children: [
        const Text(
          'Giữ bản trên máy sẽ gửi lại thay đổi. Chọn bản đám mây sẽ bỏ thay đổi đang chờ của mục này.',
        ),
        for (final local in [true, false])
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Submit(
              local ? 'Giữ bản trên máy' : 'Lấy bản đám mây',
              () async {
                await m.cloud.resolve(m.repo, row, local);
                await m.reload();
                await m.sync();
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
          ),
      ],
    ),
  ),
);
void privacy(BuildContext c, JournalModel m) => sheet(
  c,
  'Dữ liệu và quyền riêng tư',
  StatefulBuilder(
    builder: (ctx, set) {
      final prefs = m.j.settings;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sub(
            ctx,
            'Chỉ xin quyền camera khi bạn mở máy ảnh. Ảnh được xử lý trên thiết bị và không được gửi để huấn luyện.',
          ),
          for (final key in ['history', 'images'])
            SwitchListTile(
              title: Text(
                key == 'history'
                    ? 'Lưu lịch sử quét'
                    : 'Giữ ảnh thu nhỏ trong lịch sử',
              ),
              value: prefs[key] == true,
              onChanged: key == 'images' && prefs['history'] != true
                  ? null
                  : (v) async {
                      await attempt(
                        ctx,
                        () => m.save((r) => r.preferences({key: v})),
                      );
                      if (ctx.mounted) set(() {});
                    },
            ),
          sub(
            ctx,
            'Tắt lưu chỉ áp dụng cho lần quét mới. Dùng các mục dưới đây để xóa dữ liệu hiện có.',
          ),
          gap(),
          for (final (key, name, msg) in [
            ('images', 'Xóa ảnh đã lưu', 'Giữ thông tin nhận diện.'),
            ('history', 'Xóa lịch sử quét', 'Bao gồm ảnh. Nhật ký vẫn còn.'),
            (
              'diary',
              'Xóa toàn bộ nhật ký',
              'Xóa tất cả bữa ăn.${prefs["sync"] == true ? " Lần đồng bộ tiếp theo cũng xóa trên tài khoản." : ""}',
            ),
            (
              'all',
              'Xóa hồ sơ trên máy',
              'Xóa cả nhật ký, thực đơn, kế hoạch, món tự nhập, cài đặt và dữ liệu chưa đồng bộ trên máy. Bản đám mây vẫn còn.',
            ),
          ])
            tile(Icons.delete_outline, name, () async {
              if (!await ask(ctx, '$name?', msg) || !ctx.mounted) return;
              final ok = await attempt(ctx, () async {
                if (key == 'all') {
                  await reminders.restore({});
                  await m.repo.clear(key);
                  await m.changeAccount(m.account);
                } else {
                  await m.save((r) => r.clear(key));
                }
              });
              if (ok && ctx.mounted) {
                Navigator.pop(ctx);
                if (c.mounted) toast(c, 'Đã xóa dữ liệu đã chọn');
              }
            }),
        ],
      );
    },
  ),
);
void reminderPage(BuildContext c, JournalModel m) => sheet(
  c,
  'Nhắc bữa ăn',
  StatefulBuilder(
    builder: (ctx, set) {
      String? message;
      return Column(
        children: [
          sub(
            ctx,
            kIsWeb
                ? 'Nhắc hằng ngày theo giờ địa phương khi tab này đang mở.'
                : 'Nhắc hằng ngày theo múi giờ trên máy.',
          ),
          for (final k in mealNames.keys.take(3))
            Builder(
              builder: (b) {
                final minutes = m.j.reminders[k];
                final time = TimeOfDay(
                  hour:
                      (minutes ??
                          {
                            'breakfast': 420,
                            'lunch': 720,
                            'dinner': 1080,
                          }[k]!) ~/
                      60,
                  minute: (minutes ?? 0) % 60,
                );
                Future<void> change(int? value) async {
                  try {
                    await reminders.change(k, value);
                    await m.save((r) => r.remind(k, value));
                  } catch (e) {
                    message = explain(e);
                    await reminders.restore(m.j.reminders);
                    if (ctx.mounted) {
                      await ask(
                        ctx,
                        'Chưa cập nhật lịch',
                        message!,
                        yes: 'Đóng',
                      );
                    }
                  }
                  if (ctx.mounted) set(() {});
                }

                return ListTile(
                  title: Text(mealNames[k]!),
                  subtitle: Text(
                    minutes == null ? 'Chưa bật' : time.format(ctx),
                  ),
                  trailing: Switch(
                    value: minutes != null,
                    onChanged: (v) =>
                        change(v ? time.hour * 60 + time.minute : null),
                  ),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: ctx,
                      initialTime: time,
                    );
                    if (t != null) await change(t.hour * 60 + t.minute);
                  },
                );
              },
            ),
        ],
      );
    },
  ),
);
void exportPage(BuildContext c, JournalModel m) {
  var start = shift(DateTime.now(), -29), end = DateTime.now();
  sheet(
    c,
    'Xuất nhật ký CSV',
    StatefulBuilder(
      builder: (ctx, set) {
        final selected = m.j.meals
            .where(
              (e) =>
                  e.date.compareTo(day(start)) >= 0 &&
                  e.date.compareTo(day(end)) <= 0,
            )
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final first in [true, false])
              TextButton(
                onPressed: () async {
                  final d = await pickDate(ctx, first ? start : end);
                  if (d != null && ctx.mounted) {
                    set(() {
                      if (first) {
                        start = d;
                      } else {
                        end = d;
                      }
                    });
                  }
                },
                child: Text(
                  '${first ? "Từ" : "Đến"} ${when(first ? start : end)}',
                ),
              ),
            sub(
              ctx,
              start.isAfter(end)
                  ? 'Kiểm tra lại thứ tự ngày.'
                  : '${selected.length} bữa · ${selected.expand((m) => m.items).length} món · Bao gồm ghi chú cá nhân',
            ),
            gap(),
            Submit(
              'Lưu hoặc chia sẻ',
              selected.isEmpty
                  ? null
                  : () async {
                      final file = XFile.fromData(
                        exportCsv(selected),
                        mimeType: 'text/csv',
                      );
                      final rect = ctx.findRenderObject() as RenderBox;
                      await SharePlus.instance.share(
                        ShareParams(
                          files: [file],
                          fileNameOverrides: [
                            'CleanFoodAI-${day(start)}-${day(end)}.csv',
                          ],
                          sharePositionOrigin:
                              rect.localToGlobal(Offset.zero) & rect.size,
                        ),
                      );
                    },
            ),
          ],
        );
      },
    ),
  );
}
