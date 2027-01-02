# Chạy CleanFoodAI từ mã nguồn

Mở PowerShell tại gốc CleanFoodAI. Lệnh Flutter chạy trong frontend, lệnh Firebase và Python chạy tại gốc. Giữ nguyên các thư mục cùng cấp vì frontend khai báo gói nội bộ `../database`. Bản Guest đã có model, phông chữ, WebAssembly và worker trong kho mã. Không cần tải dataset hoặc đăng nhập để thử luồng chính.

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

## Tài khoản cá nhân

Dùng cấu hình Firebase Web trong `frontend/.env`. Nếu chưa có tệp này, sao chép `frontend/.env.example` và điền bốn giá trị client theo [hướng dẫn Firebase](DEPLOYMENT.md#kết-nối-dự-án-firebase-riêng). Bật Email/Password trong Firebase Authentication. Chỉ dùng thông số client cho đúng nền tảng, giữ khóa dịch vụ và mật khẩu ngoài tệp này.

Trên Windows chạy `.\run-web.cmd` từ gốc rồi mở [http://localhost:8712](http://localhost:8712) trong cùng trình duyệt để giữ dữ liệu cục bộ qua các lần khởi động. Có thể chạy trực tiếp trong `frontend/` bằng lệnh sau.

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=8712 --dart-define-from-file=.env
```

Chọn **Cá nhân → Đăng nhập hoặc đăng ký**. Khi đăng xuất, ứng dụng quay về hồ sơ khách và giữ dữ liệu tài khoản trên thiết bị. Lưu trên máy là mặc định. Nếu cần dùng nhiều thiết bị, bật **Đồng bộ dữ liệu** trong tài khoản trên từng thiết bị. Đợi báo **Đã đồng bộ** trước khi chuyển máy. Nhật ký, thực đơn đã lưu và kế hoạch sẽ đi theo tài khoản. Lịch sử quét và ảnh chỉ lưu cục bộ khi được bật.

Để dùng **Tiếp tục với Google**, xem [cấu hình Google theo nền tảng](DEPLOYMENT.md#đăng-nhập-google). Đồng bộ cần triển khai bản Functions và Firestore Rules tương ứng trong kho mã trước khi cập nhật client. Phiên bản mới kiểm tra UID của yêu cầu ghi và hỗ trợ nhóm `menus`. Khi thử với Emulator, dùng [cấu hình thử nghiệm](#firebase-emulator-tùy-chọn) riêng.

## Thử luồng Guest

1. Từ Trang chủ, chọn **Thêm món → Tạo món**. Nhập tên món thử và các giá trị trên 100 g gồm 77 kcal, 5 g protein, 8 g carbohydrate và 3 g chất béo. Chọn **Lưu món**.
2. Xem nguồn, chọn 200 g, loại bữa và giờ, lưu. Kiểm tra 154 kcal trong nhật ký, thống kê và trang chủ. Sửa còn 100 g để thấy 77 kcal.
3. Vào Cá nhân, bật lịch sử và tùy chọn lưu ảnh nếu muốn. Quét một ảnh món ăn. Nếu gợi ý sai hoặc thiếu liên kết, tìm đúng món hoặc tạo món riêng với số liệu tham chiếu.
4. Xác nhận khẩu phần và lưu rồi xóa lịch sử. Bữa đã lưu phải còn. Dùng phần xuất CSV để lấy dữ liệu trước khi xóa hồ sơ. CSV hiện không có chức năng nhập lại.

Dữ liệu Web thuộc từng trình duyệt và origin, kể cả cổng. Chạy từ localhost hoặc HTTPS, giữ cùng cổng để xem lại. Nếu xóa dữ liệu trang hoặc đóng cửa sổ riêng tư có thể mất nhật ký. Web cần tải ứng dụng lần đầu. Khi nâng gói SQLite Web, chạy lại `dart run sqflite_common_ffi_web:setup` và kiểm tra phiên bản worker, Wasm, reload và migration cùng nhau.

## Trang quản trị

Dùng Flutter, Node.js 22, npm và Java 21. Chạy từ PowerShell tại gốc dự án trên Windows khi chưa mở Emulator. Lệnh đầu có thể mất vài phút để tải thư viện, biên dịch Flutter Web và khởi động dịch vụ.

```powershell
Set-Location D:\CleanFoodAI
.\admin-demo.cmd
```

1. Chờ Terminal in mật khẩu dùng thử. Mở [trang quản trị](http://127.0.0.1:5000/admin) và đăng nhập bằng `admin@example.test` cùng mật khẩu đó. Flutter chuyển sang `/#/admin`. Tài khoản đã đăng nhập có quyền cũng có thể vào **Cá nhân → Trang quản trị**.
2. Khi khởi động Emulator trống, danh sách chỉ có quản trị viên. Để thử khóa và mở lại tài khoản, đăng ký một người dùng trong cửa sổ riêng tư trên cùng Emulator. Không thể khóa quản trị viên.
3. Trong **Món ăn**, sửa món chung hoặc thêm món có nguồn và số liệu cho 100 g. Ứng dụng kết nối Firebase tải danh mục khi khởi động. Bữa đã ghi giữ nguyên giá trị. Khi gỡ món, thư viện ẩn món đó.
4. Để gửi phản hồi, đăng nhập, quét món, chọn **Báo gợi ý chưa đúng**, chọn món đúng và xác nhận. Chỉ phản hồi gần nhất của tài khoản được giữ. Vào **Cá nhân → Rút phản hồi AI đã gửi** để xóa. Quản trị viên xem tối đa 100 phản hồi gần nhất, không có ảnh hoặc email đính kèm.

Dừng bằng Ctrl+C. Tài khoản và dữ liệu Emulator chỉ tồn tại trong phiên chạy. SQLite trong trình duyệt vẫn có thể giữ dữ liệu cũ. Dùng cửa sổ riêng tư mới để thử lại từ đầu. Nếu đã mở Emulator theo cách thủ công, chạy `node backend/functions/scripts/demo-admin.js` tại gốc trong Terminal thứ hai để tạo quản trị viên hoặc cấp lại mật khẩu demo. Chỉ dùng dữ liệu giả lập. Không triển khai bản build có `FIREBASE_EMULATOR=true` lên Hosting thật.

Với dự án riêng, làm theo [hướng dẫn triển khai](DEPLOYMENT.md) gồm cả Functions, Firestore Rules và indexes. Trên máy quản trị đã cấu hình Application Default Credentials, kiểm tra project và UID của tài khoản đã xác minh email trong Firebase Authentication rồi chạy lệnh phù hợp. Thay PROJECT_ID và UID bằng giá trị thật. Không đưa khóa dịch vụ vào ứng dụng.

```powershell
node backend/functions/scripts/set-role.js PROJECT_ID UID grant
```

Dùng `revoke` thay cho `grant` khi cần thu hồi. Sau khi cấp quyền hãy đăng nhập lại. Xem [Firebase Admin SDK và custom claims](https://firebase.google.com/docs/auth/admin/custom-claims).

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
.\backend\functions\node_modules\.bin\firebase.cmd emulators:exec --project demo-cleanfoodai --only "auth,firestore,functions" "npm.cmd --prefix backend/functions test"
```

Để chạy thử Web, build và phục vụ theo [hướng dẫn triển khai](DEPLOYMENT.md). Từ gốc dự án trong terminal khác với Google Chrome đã cài

```powershell
npm.cmd install --prefix build/materials playwright-core
$env:NODE_PATH = "$PWD\build\materials\node_modules"
node frontend/tool/web_smoke.cjs
```

Script chỉ chấp nhận localhost hoặc 127.0.0.1. Biến APP_URL cho phép đổi cổng. Thử trong ngữ cảnh Chrome mới. Xem [phạm vi kiểm thử](docs/TEST_REPORT.md) và [quy trình ML](ai/reports/EVALUATION.md).

Để kiểm tra hai tài khoản và đồng bộ trên Chrome, chạy `.\admin-demo.cmd` để mở bản Web kết nối Emulator. Tại Terminal khác ở gốc dự án, sau khi cài Playwright như trên, chạy

```powershell
$env:NODE_PATH = "$PWD\build\materials\node_modules"
$env:APP_URL = "http://127.0.0.1:5000/"
node frontend/tool/account_smoke.cjs
node frontend/tool/google_auth_smoke.cjs
Remove-Item Env:APP_URL
```

Để kiểm tra trang quản trị khi `admin-demo.cmd` đang chạy, dùng cùng cấu hình NODE_PATH ở trên. Chỉ nhập mật khẩu mẫu do Emulator tạo.

```powershell
$env:DEMO_PASSWORD = Read-Host 'Mật khẩu demo'
node frontend/tool/admin_smoke.cjs
Remove-Item Env:DEMO_PASSWORD
```
