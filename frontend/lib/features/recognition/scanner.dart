part of '../../app.dart';

class Scanner extends StatefulWidget {
  final JournalModel m;
  final RecognitionService? service;
  const Scanner(this.m, {super.key, this.service});
  @override
  State<Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> with WidgetsBindingObserver {
  CameraController? controller;
  int request = 0;
  Uint8List? photo;
  String? error, scanId;
  bool busy = false;
  List<Prediction>? guesses;
  int? choice;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void release() {
    final old = controller;
    controller = null;
    old?.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && controller != null) {
      reset();
    }
  }

  @override
  void dispose() {
    request++;
    release();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void reset() {
    request++;
    release();
    setState(() {
      photo = null;
      busy = false;
      error = null;
      choice = null;
      scanId = null;
      guesses = null;
    });
  }

  Future<void> task(Future<void> Function(int) action, String message) async {
    final key = ++request;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action(key);
    } catch (e) {
      if (mounted && request == key) {
        error = e is Problem ? e.message : message;
        release();
      }
    } finally {
      if (mounted && request == key) setState(() => busy = false);
    }
  }

  void camera() => task((key) async {
    final list = await availableCameras();
    if (!mounted || key != request) return;
    final ctrl = CameraController(
      list
              .where((c) => c.lensDirection == CameraLensDirection.back)
              .firstOrNull ??
          list.first,
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await ctrl.initialize();
    } catch (_) {
      await ctrl.dispose();
      rethrow;
    }
    if (!mounted || key != request) {
      await ctrl.dispose();
      return;
    }
    controller = ctrl;
  }, 'Không mở được camera. Kiểm tra quyền camera hoặc chọn ảnh có sẵn.');
  Future<void> read(XFile? file, int key) async {
    if (file == null) return;
    try {
      if (!mounted || key != request) return;
      if (await file.length() > 12 * 1024 * 1024) {
        throw const Problem('Ảnh vượt quá 12 MB.');
      }
      final bytes = await compute(prepare, (
        await file.readAsBytes(),
        0,
        false,
      ));
      if (mounted && request == key) {
        release();
        photo = bytes;
        choice = null;
        guesses = null;
        scanId = null;
      }
    } finally {
      try {
        await releaseTemp(file.path);
      } catch (_) {
        if (mounted && key == request) {
          error = 'Chưa dọn được ảnh tạm trong bộ nhớ đệm.';
        }
      }
    }
  }

  void analyze() => task((key) async {
    final m = widget.m;
    final results = await (widget.service ?? DeviceRecognition())
        .recognize(photo!, m.j.foods)
        .timeout(const Duration(seconds: 45));
    if (!mounted || key != request) return;
    guesses = results;
    choice = null;
    if (m.j.settings['history'] == true) {
      final id = uid();
      final thumb = m.j.settings['images'] == true
          ? await compute(thumbnail, photo!)
          : null;
      if (!mounted || key != request) return;
      try {
        await m.save(
          (r) => r.remember(
            Scan(id, modelVersion, now, results, null, null, thumb),
          ),
        );
        if (mounted && key == request) scanId = id;
      } catch (_) {
        if (mounted && key == request) {
          error = 'Không lưu được lịch sử. Bạn vẫn có thể chọn món.';
        }
      }
    }
  }, 'Chưa phân tích được ảnh. Thử lại hoặc tìm món trong thư viện.');
  Future<void> choose([Food? f]) async {
    final m = widget.m;
    f ??= await selectFood(context, m);
    if (f == null || !mounted) return;
    final selected = f;
    if (scanId != null &&
        !await attempt(
          context,
          () => m.save((r) => r.confirm(scanId!, selected)),
        )) {
      return;
    }
    if (mounted) await editItem(context, m, selected, scan: scanId);
  }

  @override
  Widget build(BuildContext c) {
    final list = guesses;
    final capture = panel(c, [
      if (controller != null && !busy)
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: CameraPreview(controller!),
          ),
        )
      else if (photo != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.memory(photo!, height: 260, fit: BoxFit.contain),
        )
      else
        Container(
          height: 210,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: mint(c),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.crop_free, size: 190, color: primary(c)),
              CustomPaint(size: const Size(156, 117), painter: Bowl()),
            ],
          ),
        ),
      gap(),
      if (error != null) ...[
        Text(error!, style: TextStyle(color: Theme.of(c).colorScheme.error)),
        gap(),
      ],
      if (busy) ...[
        const LinearProgressIndicator(),
        gap(),
        Text(photo == null ? 'Đang mở ảnh…' : 'Đang xử lý ảnh trên thiết bị…'),
        TextButton(onPressed: reset, child: const Text('Hủy')),
      ] else ...[
        if (photo == null && controller == null)
          FilledButton.icon(
            onPressed: camera,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Mở camera'),
          ),
        if (controller != null)
          FilledButton.icon(
            onPressed: () => task(
              (k) async => read(await controller!.takePicture(), k),
              'Chưa chụp được ảnh.',
            ),
            icon: const Icon(Icons.camera),
            label: const Text('Chụp ảnh'),
          ),
        if (photo != null && list == null) ...[
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final crop in [false, true])
                TextButton.icon(
                  icon: Icon(crop ? Icons.crop : Icons.rotate_right),
                  label: Text(crop ? 'Cắt vuông' : 'Xoay ảnh'),
                  onPressed: () => task((k) async {
                    final image = await compute(prepare, (
                      photo!,
                      crop ? 0 : 1,
                      crop,
                    ));
                    if (mounted && k == request) photo = image;
                  }, 'Chưa chỉnh được ảnh.'),
                ),
            ],
          ),
          FilledButton(
            onPressed: analyze,
            child: Text(error == null ? 'Phân tích ảnh' : 'Thử lại'),
          ),
        ],
        if (controller != null || photo != null)
          TextButton(onPressed: reset, child: const Text('Chọn lại nguồn ảnh')),
        gap(8),
        OutlinedButton.icon(
          onPressed: () => task(
            (k) async => read(
              await ImagePicker().pickImage(source: ImageSource.gallery),
              k,
            ),
            'Ảnh không hợp lệ. Hãy chọn ảnh JPG hoặc PNG.',
          ),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Chọn ảnh có sẵn'),
        ),
      ],
    ]);
    final result = panel(c, [
      if (list == null) ...[
        heading('Chụp rõ một món'),
        gap(),
        sub(
          c,
          'Đặt món ăn vào giữa khung hình, đủ sáng và không bị che khuất.',
        ),
        gap(),
        sub(
          c,
          'Ảnh được xử lý trên thiết bị. Bạn luôn có thể kiểm tra lại tên món và khẩu phần.',
        ),
      ] else if (list.isEmpty) ...[
        heading('Chưa nhận ra món ăn'),
        sub(c, 'Đổi góc chụp hoặc tìm món theo tên.'),
      ] else ...[
        heading('Gợi ý từ ảnh'),
        gap(8),
        sub(
          c,
          list.first.score < .45 ||
                  (list.length > 1 && list.first.score - list[1].score < .1)
              ? 'Chưa chắc chắn. Chọn món phù hợp hoặc tìm món khác.'
              : 'Chọn tên phù hợp. Điểm gợi ý không cho biết lượng calo.',
        ),
        gap(),
        for (final (i, p) in list.indexed)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            selected: choice == i,
            selectedTileColor: mint(c),
            leading: Icon(
              choice == i ? Icons.radio_button_checked : Icons.radio_button_off,
            ),
            title: Text(p.name),
            subtitle: p.foodId == null
                ? const Text('Cần chọn nguồn dinh dưỡng')
                : null,
            trailing: Text('${fmt(p.score * 100)}%'),
            onTap: () => setState(() => choice = i),
          ),
        gap(),
        FilledButton(
          onPressed: choice == null
              ? null
              : () => choose(widget.m.j.byId(list[choice!].foodId)),
          child: Text(
            choice != null && list[choice!].foodId == null
                ? 'Chọn món trong thư viện'
                : 'Xác nhận món',
          ),
        ),
      ],
      gap(),
      TextButton.icon(
        onPressed: busy ? null : () => choose(),
        icon: const Icon(Icons.search),
        label: const Text('Tìm món thủ công'),
      ),
      if (list != null && list.isNotEmpty && widget.m.account.isNotEmpty)
        TextButton.icon(
          icon: const Icon(Icons.feedback_outlined),
          label: const Text('Báo gợi ý chưa đúng'),
          onPressed: busy
              ? null
              : () async {
                  final m = widget.m;
                  final prediction = list.first.name;
                  final correct = await selectFood(c, m);
                  if (correct == null || !c.mounted) return;
                  if (correct.name == prediction) {
                    toast(c, 'Tên món trùng với gợi ý đầu tiên.');
                    return;
                  }
                  if (!await ask(
                        c,
                        'Gửi phản hồi AI?',
                        'Gửi “$prediction” → “${correct.name}” và phiên bản model để quản trị viên xem lại. Không gửi ảnh. Firebase lưu phản hồi mới nhất theo tài khoản. Bạn có thể rút lại ở Cá nhân.',
                        yes: 'Gửi phản hồi',
                      ) ||
                      !c.mounted) {
                    return;
                  }
                  if (await attempt(c, () async {
                        await m.cloud.request('reportPrediction', {
                          'prediction': prediction,
                          'correction': correct.name,
                          'model': modelVersion,
                        });
                      }) &&
                      c.mounted) {
                    toast(c, 'Đã gửi phản hồi AI.');
                  }
                },
        ),
    ]);
    return page(c, list == null ? 'Quét món ăn' : 'Kết quả nhận diện', [
      duo(capture, result),
    ]);
  }
}

class History extends StatefulWidget {
  final JournalModel m;
  const History(this.m, {super.key});
  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  String query = '';
  DateTime? date;
  @override
  Widget build(BuildContext c) {
    final m = widget.m;
    final scans = m.j.scans.where(
      (s) =>
          (date == null ||
              day(DateTime.fromMillisecondsSinceEpoch(s.created)) ==
                  day(date!)) &&
          norm(
            '${s.choice ?? ""} ${s.predictions.map((p) => p.name).join(" ")}',
          ).contains(norm(query)),
    );
    return page(c, 'Lịch sử quét', [
      TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Tìm món đã quét',
        ),
        onChanged: (v) => setState(() => query = v),
      ),
      Wrap(
        children: [
          TextButton(
            onPressed: () async {
              final d = await pickDate(c, date ?? DateTime.now());
              if (d != null && mounted) setState(() => date = d);
            },
            child: Text(date == null ? 'Lọc ngày' : when(date!)),
          ),
          if (date != null)
            TextButton(
              onPressed: () => setState(() => date = null),
              child: const Text('Bỏ lọc'),
            ),
        ],
      ),
      if (scans.isEmpty)
        empty(
          c,
          Icons.history,
          'Chưa có lần quét phù hợp.',
          TextButton(
            onPressed: () => privacy(c, m),
            child: const Text('Cài đặt lưu lịch sử'),
          ),
        ),
      for (final s in scans) ...[
        panel(c, [
          ListTile(
            leading: s.photo == null
                ? const Icon(Icons.image_not_supported_outlined)
                : Image.memory(s.photo!, width: 60),
            title: Text(s.choice ?? 'Chưa xác nhận'),
            subtitle: Text(
              '${DateFormat('HH:mm · dd/MM/yyyy', 'vi').format(DateTime.fromMillisecondsSinceEpoch(s.created))} · ${s.model}',
            ),
            trailing: IconButton(
              tooltip: 'Xóa lần quét',
              onPressed: () async {
                if (await ask(
                      c,
                      'Xóa lần quét?',
                      'Xóa cả ảnh đã lưu. Nhật ký vẫn giữ nguyên.',
                    ) &&
                    c.mounted) {
                  await attempt(
                    c,
                    () => m.save((r) => r.clear('history', id: s.id)),
                  );
                }
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ),
          sub(
            c,
            s.predictions.isEmpty
                ? 'Chưa có gợi ý'
                : s.predictions
                      .map((p) => '${p.name} ${fmt(p.score * 100)}%')
                      .join(' · '),
          ),
          for (final meal in m.j.meals.where(
            (meal) => meal.items.any((e) => e.scan == s.id),
          ))
            TextButton(
              onPressed: () {
                m.selectDate(meal.wall);
                c.go('/diary');
              },
              child: Text('Xem ${mealNames[meal.type]} · ${when(meal.wall)}'),
            ),
          Wrap(
            children: [
              TextButton(
                onPressed: () async {
                  final f = await selectFood(c, m);
                  if (f != null && c.mounted) {
                    await attempt(c, () => m.save((r) => r.confirm(s.id, f)));
                  }
                },
                child: const Text('Chọn lại món'),
              ),
              TextButton(
                onPressed: () async {
                  final f = m.j.byId(s.foodId) ?? await selectFood(c, m);
                  if (f != null && c.mounted) editItem(c, m, f, scan: s.id);
                },
                child: const Text('Ghi nhận thêm'),
              ),
            ],
          ),
        ]),
        gap(),
      ],
    ]);
  }
}
