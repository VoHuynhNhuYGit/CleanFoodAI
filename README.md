<p align="center">
  <img src="frontend/web/icons/Icon-192.png" width="72" alt="Biểu tượng chiếc lá của CleanFoodAI">
</p>

<h1 align="center">CleanFoodAI</h1>

<p align="center">
  <strong>Nhận diện món ăn từ ảnh, tính dinh dưỡng theo khẩu phần và theo dõi bữa ăn mỗi ngày.</strong>
</p>

<p align="center">
  <a href="#chạy-nhanh">Chạy nhanh</a> ·
  <a href="#cấu-trúc-dự-án">Mã nguồn</a> ·
  <a href="docs/ARCHITECTURE.md">Kiến trúc</a> ·
  <a href="docs/TEST_REPORT.md">Kiểm thử</a>
</p>

CleanFoodAI là ứng dụng nhật ký ăn uống bằng tiếng Việt, được xây dựng với Flutter cho đồ án **Lập trình trên thiết bị di động**. Bạn có thể chụp ảnh để nhận gợi ý món ăn hoặc tìm món trực tiếp trong thư viện. Sau khi bạn xác nhận tên món và nhập số gram, ứng dụng tính năng lượng, protein, carbohydrate và chất béo cho khẩu phần đó.

<p align="center">
  <img src="docs/screens/home.png" width="30%" alt="Trang chủ hiển thị tổng năng lượng và các chất dinh dưỡng trong ngày">
  <img src="docs/screens/portion.png" width="30%" alt="Chọn khẩu phần Phở thịt 200 g và xem nguồn dinh dưỡng">
  <img src="docs/screens/stats.png" width="30%" alt="Thống kê tuần với biểu đồ năng lượng theo ngày">
</p>

## Tính năng chính

- **Quét món ăn** — Chụp hoặc chọn ảnh, xoay và cắt ảnh, xem tối đa ba gợi ý rồi xác nhận hoặc sửa tên món.
- **Thư viện món ăn** — Tìm bằng tiếng Việt có dấu hoặc không dấu, lọc theo nhóm, lưu món yêu thích và thêm món riêng.
- **Nhật ký** — Ghi nhiều món trong một bữa, đổi giờ ăn hoặc khẩu phần. Mỗi lần lưu giữ lại số liệu dinh dưỡng tại thời điểm đó để các cập nhật danh mục sau này không làm thay đổi lịch sử.
- **Tài khoản** — Đăng ký hoặc đăng nhập bằng email tại Trang chủ hoặc Cá nhân. Mỗi người có thư viện món, nhật ký, lịch sử quét và thực đơn riêng. Hồ sơ khách tách biệt với tài khoản.
- **Thực đơn** — Tìm món đã ăn theo ngày, lưu thực đơn có tên để dùng lại và lập kế hoạch nhiều bữa cho ngày tới. Kế hoạch không làm tăng tổng năng lượng đã ăn.
- **Thống kê** — Xem biểu đồ theo ngày, tuần hoặc tháng và so sánh với mục tiêu cá nhân. Khi tính trung bình, ứng dụng chỉ tính những ngày có dữ liệu.
- **Tiện ích** — Đặt giờ nhắc bữa ăn, chuyển giao diện sáng hoặc tối và xuất nhật ký ra CSV.

## Chạy nhanh

Cần Git, Flutter và Chrome. Dự án đã được kiểm thử với **Flutter 3.41.9** và **Dart 3.11.5**. Model đã có trong kho mã. Bạn có thể chạy chế độ khách ngay mà không cần tài khoản Firebase hay môi trường Python.

```bash
git clone https://github.com/VoHuynhNhuYGit/CleanFoodAI.git
cd CleanFoodAI/frontend
flutter pub get
flutter run -d chrome
```

Để chạy trên Android, mở máy ảo hoặc kết nối điện thoại, dùng `flutter devices` để xem mã thiết bị rồi chạy `flutter run -d <device-id>` từ thư mục `frontend/`.

### Đăng nhập và thực đơn cá nhân

Với cấu hình Firebase Web ở `frontend/.env`, chạy `.\run-web.cmd` từ gốc dự án trên Windows và mở [CleanFoodAI](http://localhost:8712). Xem [hướng dẫn cấu hình](SETUP.md#tài-khoản-cá-nhân). Bản chạy không có cấu hình Firebase vẫn dùng được ở chế độ khách.

1. Chọn **Đăng nhập → Tiếp tục với Google** trên [bản đã cấu hình Google](DEPLOYMENT.md#đăng-nhập-google), hoặc đăng ký và đăng nhập bằng email, mật khẩu. Để dùng trên thiết bị khác, bật **Cá nhân → Đồng bộ dữ liệu** trên cả hai thiết bị.
2. Mở **Thực đơn → Lịch sử ăn uống** để tìm món và xem từng ngày. Chọn **Lưu thực đơn** để đặt tên cho các bữa trong ngày hoặc vào **Đã lưu → Tạo thực đơn** để tự chọn món.
3. Chọn **Lên kế hoạch**, chọn ngày, điều chỉnh món và khẩu phần rồi **Lưu kế hoạch**. Khi đã ăn, chọn **Ghi vào nhật ký** ở cạnh món, kiểm tra thông tin rồi **Lưu bữa ăn**.

### Trang quản trị

Trên Windows, chạy `./admin-demo.cmd` từ thư mục gốc, chờ mật khẩu thử nghiệm hiện trong Terminal rồi mở [trang quản trị cục bộ](http://127.0.0.1:5000/admin). Xem [hướng dẫn quản trị](SETUP.md#trang-quản-trị) về môi trường, phân quyền và cách chạy lại. Bản Guest thuần túy không kết nối được trang này.

### Thử ghi bữa ăn đầu tiên

1. Tại **Trang chủ**, chọn **Thêm món** → **Tạo món**.
2. Nhập tên và số liệu dinh dưỡng trên 100 g. Chọn **Lưu món** rồi nhập khối lượng đã ăn.
3. Kiểm tra kết quả, chọn loại bữa rồi nhấn **Lưu bữa ăn**. Mở **Nhật ký** và **Thống kê** để xem số liệu vừa ghi.

## AI, dữ liệu và quyền riêng tư

**Nhận diện trên thiết bị.** Ứng dụng dùng CleanFood 103 (224 × 224, RGB Float32) qua TensorFlow Lite trên Android và TFLite WebAssembly trên Web. Ảnh được xử lý ngay trên thiết bị hoặc trong trình duyệt. AI gợi ý tên món, còn khối lượng do người dùng nhập. Dự án chưa có kết quả đánh giá độ chính xác trên tập ảnh món Việt.

**Nguồn dinh dưỡng.** Thư viện khách mới bắt đầu trống. Bạn có thể tự nhập món hoặc chọn món do quản trị viên công bố khi có kết nối Firebase. Khi nâng cấp, ứng dụng gỡ 57 món USDA có sẵn và giữ nguyên số liệu của bữa đã ghi. Xem [giới hạn của model và quy trình huấn luyện](ai/reports/EVALUATION.md).

**Lưu trữ.** Chế độ khách lưu nhật ký trên máy. Lịch sử quét, ảnh thu nhỏ và đồng bộ đều mặc định tắt. Bạn có thể xóa lịch sử quét mà vẫn giữ các bữa đã lưu. Trên Web, xóa dữ liệu trang có thể làm mất nhật ký cục bộ. Hãy xuất CSV trước khi xóa nếu cần giữ một bản sao.

## Cấu trúc dự án

| Thư mục | Vai trò | Công nghệ |
| --- | --- | --- |
| [frontend/](frontend/) | Giao diện, tính dinh dưỡng, nhật ký và nhận diện tại thiết bị | Flutter, Dart, Riverpod, GoRouter |
| [backend/](backend/) | Xác thực, đồng bộ tùy chọn, xử lý xung đột và phân quyền | Firebase Auth, Cloud Functions, Firestore, Node.js |
| [database/](database/) | Schema, migration, danh mục và ánh xạ nhãn AI với món ăn | SQLite, WebAssembly, IndexedDB |
| [ai/](ai/) | Chuẩn bị model, thử nghiệm huấn luyện và đánh giá | Python, TensorFlow, MobileNetV2 |
| [docs/](docs/) | Sơ đồ kiến trúc, thiết kế dữ liệu, kết quả kiểm thử và kế hoạch | Markdown, Mermaid |

Flutter sử dụng gói nội bộ `../database`, nên cần giữ `frontend/` và `database/` cùng cấp. Chạy Firebase CLI tại thư mục gốc chứa [firebase.json](firebase.json). Tham khảo [hướng dẫn cài đặt](SETUP.md) để thử đăng nhập và đồng bộ bằng Firebase Emulator.

## Kiểm thử và tình trạng phát triển

Chạy các lệnh sau trong `frontend/` sau khi cài đặt phụ thuộc.

```bash
flutter analyze
flutter test
```

| Nền tảng | Phạm vi đã kiểm tra |
| --- | --- |
| Web | Đã build và kiểm tra trên Chrome từ bước chọn ảnh đến lưu bữa, xem thống kê và tải lại trang. |
| Android | Đã build APK debug. Luồng nhận diện và lưu SQLite đã được kiểm thử trên máy ảo 4 GB. |
| iOS | Có mã dự án, chưa build hoặc kiểm thử trên macOS. |
| Firebase | Đã kiểm thử Auth, Firestore và Functions bằng Emulator. Chưa triển khai lên môi trường thật. |

Xem [báo cáo kiểm thử](docs/TEST_REPORT.md) để biết điều kiện chạy và các hạn chế trên thiết bị ít RAM.

## Tài liệu

- [Cài đặt và chạy thử](SETUP.md) · [Đóng gói và triển khai](DEPLOYMENT.md)
- [Thiết kế giao diện](UI_DESIGN.md) · [Kiến trúc và sơ đồ cơ sở dữ liệu](docs/ARCHITECTURE.md)
- [Đặc tả gốc v2.0](docs/SPECIFICATION.md) · [Kế hoạch phát triển](docs/BACKLOG.md) · [Lịch sử thay đổi](CHANGELOG.md)
