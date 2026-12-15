# Chạy CleanFoodAI từ mã nguồn

Mở PowerShell tại gốc CleanFoodAI. Lệnh Flutter chạy trong frontend, lệnh Firebase và Python chạy tại gốc. Giữ nguyên các thư mục cùng cấp vì frontend khai báo gói nội bộ `../database`. Bản Guest đã có danh mục, model, phông chữ, WebAssembly và worker trong kho mã. Không cần tải dataset hoặc đăng nhập để thử luồng chính.

## Flutter

Đã dùng Flutter stable 3.41.9, Dart 3.11.5, Chrome và Android SDK trên Windows. Dùng đường dẫn SDK không có dấu cách để tránh lỗi Dart native hooks. Bản sao SDK trong .tooling chỉ dùng trên máy phát triển, bỏ qua khi đóng gói.

```powershell
if (Test-Path .tooling/flutter/bin/flutter.bat) { $env:Path = "$PWD\.tooling\flutter\bin;$env:Path" }
Set-Location frontend
flutter doctor -v
flutter pub get
flutter devices
flutter run -d chrome
```

Với Android, dùng JDK tương thích Gradle (khuyến nghị JDK 17), Android SDK và máy ảo hoặc thiết bị có gỡ lỗi USB. Khởi động máy ảo trước và thay ID bên dưới bằng giá trị trong `flutter devices`.

```powershell
flutter run -d emulator-5554
```

Với iOS, cần macOS, Xcode, CocoaPods và cấu hình ký cho thiết bị. Chạy `flutter pub get`, `cd ios`, `pod install` rồi mở Runner.xcworkspace và chọn Team. Trở về thư mục frontend, chạy `flutter run -d ID`. Chưa nghiệm thu iOS.

## Thử luồng Guest

1. Mở Trang chủ. Không có dữ liệu thì vào thư viện, tìm “pho thit”, chọn Phở thịt.
2. Xem nguồn, chọn 200 g, loại bữa và giờ, lưu. Kiểm tra 154 kcal trong nhật ký, thống kê và trang chủ. Sửa còn 100 g để thấy 77 kcal.
3. Vào Cá nhân, bật lịch sử và tùy chọn lưu ảnh nếu muốn. Quét một ảnh món ăn. Nếu gợi ý sai hoặc thiếu liên kết, tìm đúng món hoặc tạo món riêng với số liệu tham chiếu.
4. Xác nhận khẩu phần và lưu rồi xóa lịch sử. Bữa đã lưu phải còn. Dùng phần xuất CSV để lấy dữ liệu trước khi xóa hồ sơ. CSV hiện không có chức năng nhập lại.

Dữ liệu Web thuộc từng trình duyệt và origin, kể cả cổng. Chạy từ localhost hoặc HTTPS, giữ cùng cổng để xem lại. Nếu xóa dữ liệu trang hoặc đóng cửa sổ riêng tư có thể mất nhật ký. Web cần tải ứng dụng lần đầu. Khi nâng gói SQLite Web, chạy lại `dart run sqflite_common_ffi_web:setup` và kiểm tra phiên bản worker, Wasm, reload và migration cùng nhau.

## Firebase Emulator tùy chọn

Dùng Node.js 22, npm và Java 21 cho bộ emulator. Chỉ dùng tài khoản thử, không dùng dữ liệu riêng. Trong terminal thứ nhất, từ gốc CleanFoodAI chạy

```powershell
npm.cmd ci --prefix backend/functions
.\backend\functions\node_modules\.bin\firebase.cmd emulators:start --project demo-cleanfoodai --only "auth,firestore,functions"
```

Trong terminal thứ hai tại frontend, chọn một trong hai lệnh

```powershell
flutter run -d chrome --dart-define=FIREBASE_EMULATOR=true
flutter run -d emulator-5554 --dart-define=FIREBASE_EMULATOR=true --dart-define=EMULATOR_HOST=10.0.2.2
```

Auth dùng cổng 9099, Firestore 8080 và Functions 5001. Máy ảo Android truy cập máy chủ qua 10.0.2.2. Nếu thiết bị chặn HTTP nội bộ, kiểm tra cấu hình debug riêng. Không mở HTTP cho bản phát hành. Đăng ký, đăng nhập từ Cá nhân và bật đồng bộ trong hồ sơ tài khoản. Hồ sơ Guest vẫn độc lập. Emulator khởi động mới có thể trống. Kiểm tra đủ host, port, cờ build và project trước khi thử lại.

## Kiểm thử

Bắt đầu trong frontend sau khi đã chạy `flutter pub get`. Dòng Set-Location đưa terminal về gốc.

```powershell
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter test integration_test/device_test.dart -d emulator-5554
Set-Location ..
python -B ai/training/test_manifest.py
```

Dùng máy ảo dùng một lần cho integration test. Bài kiểm thử Python cần Pillow. Sau kiểm thử thiết bị phải build lại với `lib/main.dart` để bàn giao APK. Dừng bộ emulator Firebase đang chạy trước khi chạy lệnh sau tại gốc

```powershell
.\backend\functions\node_modules\.bin\firebase.cmd emulators:exec --project demo-cleanfoodai --only "auth,firestore,functions" "node --test backend/functions/tests/backend.test.js"
```

Để chạy thử Web, build và phục vụ theo [hướng dẫn triển khai](DEPLOYMENT.md). Từ gốc dự án trong terminal khác với Google Chrome đã cài

```powershell
npm.cmd install --prefix build/materials playwright-core
$env:NODE_PATH = "$PWD\build\materials\node_modules"
node frontend/tool/web_smoke.cjs
```

Script chỉ chấp nhận localhost hoặc 127.0.0.1. Biến APP_URL cho phép đổi cổng. Thử trong ngữ cảnh Chrome mới. Xem [phạm vi kiểm thử](docs/TEST_REPORT.md) và [quy trình ML](ai/reports/EVALUATION.md).
