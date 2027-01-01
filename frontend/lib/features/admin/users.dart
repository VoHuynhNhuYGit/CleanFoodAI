part of '../../app.dart';

extension _UserPanel on _AdminDashboardState {
  String dateLabel(String? value) {
    final d = value == null ? null : DateTime.tryParse(value)?.toLocal();
    return d == null ? 'Chưa đăng nhập' : when(d);
  }

  Future<void> changeStatus(BuildContext c, Json user) async {
    final disable = !user['disabled'];
    final action = disable ? 'Khóa' : 'Mở khóa';
    final name = user['email'] == '' ? user['uid'] : user['email'];
    if (changing ||
        user['admin'] == true ||
        !await ask(
          c,
          '$action tài khoản?',
          disable
              ? '$name sẽ không thể đăng nhập hoặc đồng bộ. Dữ liệu trên thiết bị vẫn được giữ.'
              : 'Cho phép $name đăng nhập và đồng bộ trở lại.',
          yes: action,
        ) ||
        !mounted) {
      return;
    }
    update(() => changing = true);
    try {
      final result = await api('adminSetDisabled', {
        'uid': user['uid'],
        'disabled': disable,
      });
      if (result['disabled'] != disable) {
        throw const Problem('Trạng thái vừa thay đổi. Hãy kiểm tra lại.');
      }
      if (c.mounted) toast(c, disable ? 'Đã khóa $name.' : 'Đã mở khóa $name.');
    } catch (e) {
      if (c.mounted) toast(c, explain(e));
    } finally {
      if (mounted) {
        update(() => changing = false);
        await load();
      }
    }
  }

  void userDetails(BuildContext c, Json user) {
    sheet(
      c,
      'Thông tin tài khoản',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user['displayName'] != '') heading(user['displayName']),
          SelectableText(user['email']),
          gap(),
          sub(c, 'Mã người dùng'),
          SelectableText(user['uid']),
          gap(),
          Text(user['admin'] ? 'Quản trị viên' : 'Người dùng'),
          Text(user['verified'] ? 'Đã xác minh email' : 'Chưa xác minh email'),
          Text('Ngày tạo · ${dateLabel(user['created'])}'),
          Text('Đăng nhập gần nhất · ${dateLabel(user['last'])}'),
          gap(),
          badge(c, user['disabled']),
        ],
      ),
    );
  }

  Widget badge(BuildContext c, bool locked) {
    final fg = locked ? const Color(0xff953c1f) : primary(c);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: locked ? const Color(0xffffebe3) : mint(c),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        locked ? 'Đã khóa' : 'Đang mở',
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: fg),
      ),
    );
  }

  List<Widget> userPanel(BuildContext c) {
    final rows = directory!['users'] as List;
    final matched = directory!['matched'] as int;
    final wide = MediaQuery.sizeOf(c).width >= 910;
    final field = TextField(
      controller: search,
      maxLength: 128,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Tìm tên, email hoặc UID',
        counterText: '',
        suffixIcon: search.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Xóa tìm kiếm',
                icon: const Icon(Icons.close),
                onPressed: () {
                  search.clear();
                  filter('');
                },
              ),
      ),
      onChanged: filter,
    );
    final dropdown = DropdownButtonFormField<String>(
      initialValue: status,
      isExpanded: true,
      decoration: const InputDecoration(prefixIcon: Icon(Icons.filter_list)),
      items: [
        for (final item in const [
          ('all', 'Tất cả'),
          ('enabled', 'Đang mở'),
          ('disabled', 'Đã khóa'),
          ('admin', 'Quản trị viên'),
        ])
          DropdownMenuItem(value: item.$1, child: Text(item.$2)),
      ],
      onChanged: changing
          ? null
          : (s) {
              if (s != null) {
                status = s;
                pageIndex = 0;
                load(refresh: false);
              }
            },
    );
    return [
      if (wide)
        Row(
          children: [
            Expanded(child: field),
            gap(),
            SizedBox(width: 220, child: dropdown),
          ],
        )
      else ...[
        field,
        gap(10),
        dropdown,
      ],
      gap(18),
      if (wide)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(c).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(flex: 4, child: sub(c, 'Tài khoản')),
              Expanded(flex: 2, child: sub(c, 'Vai trò')),
              Expanded(flex: 2, child: sub(c, 'Đăng nhập gần nhất')),
              Expanded(flex: 2, child: sub(c, 'Trạng thái')),
              const SizedBox(width: 48),
            ],
          ),
        ),
      if (rows.isEmpty && !loading)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('Không tìm thấy tài khoản phù hợp.')),
        ),
      for (final item in rows) ...[
        userRow(c, Json.from(item), wide),
        const Divider(height: 1),
      ],
      gap(8),
      Row(
        children: [
          Expanded(
            child: sub(
              c,
              matched == 0
                  ? '0 tài khoản'
                  : '${pageIndex * 10 + 1}–${pageIndex * 10 + rows.length} / $matched tài khoản',
            ),
          ),
          IconButton(
            tooltip: 'Trang trước',
            onPressed: loading || changing || pageIndex == 0
                ? null
                : () {
                    pageIndex--;
                    load(refresh: false);
                  },
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Trang sau',
            onPressed: loading || changing || (pageIndex + 1) * 10 >= matched
                ? null
                : () {
                    pageIndex++;
                    load(refresh: false);
                  },
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ];
  }

  Widget userRow(BuildContext c, Json user, bool wide) {
    final bool admin = user['admin'], locked = user['disabled'];
    final String email = user['email'];
    final String name = user['displayName'] != ''
        ? user['displayName']
        : email.isEmpty
        ? user['uid']
        : email.split('@').first;
    final role = admin ? 'Quản trị viên' : 'Người dùng';
    final date = dateLabel(user['last']);
    return InkWell(
      onTap: () => userDetails(c, user),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: wide ? 12 : 0),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  if (wide) ...[
                    CircleAvatar(
                      backgroundColor: admin ? green : mint(c),
                      foregroundColor: admin ? Colors.white : primary(c),
                      child: Text(name.characters.first.toUpperCase()),
                    ),
                    gap(12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: muted(c)),
                        ),
                        if (!wide) ...[
                          gap(6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [badge(c, locked), sub(c, role)],
                          ),
                        ],
                      ],
                    ),
                  ),
                  gap(6),
                ],
              ),
            ),
            if (wide) ...[
              Expanded(
                flex: 2,
                child: Text(
                  role,
                  style: admin
                      ? TextStyle(
                          fontWeight: FontWeight.w600,
                          color: primary(c),
                        )
                      : null,
                ),
              ),
              Expanded(flex: 2, child: Text(date)),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: badge(c, locked),
                ),
              ),
            ],
            if (admin)
              IconButton(
                tooltip: 'Xem quản trị viên',
                onPressed: () => userDetails(c, user),
                icon: const Icon(Icons.shield_outlined),
              )
            else
              IconButton(
                tooltip: locked ? 'Mở khóa tài khoản' : 'Khóa tài khoản',
                onPressed: changing || loading
                    ? null
                    : () => changeStatus(c, user),
                icon: Icon(
                  locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                  color: muted(c),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
