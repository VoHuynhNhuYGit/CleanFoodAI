# Đóng gói và triển khai

Bản mặc định chạy Guest. Quy trình dưới đây tách bản thử nội bộ khỏi bản kết nối dự án thật. Chưa phát hành store, chưa triển khai Firebase từ workspace này. Xem [SETUP](SETUP.md) để chuẩn bị SDK và chạy kiểm thử.

## Flutter Web trên Vercel

1. Kết nối kho Git với Vercel. Đặt Root Directory ở gốc kho (`.`) để Flutter đọc được cả `frontend/` và `database/`. Chọn Framework Preset **Other** và dùng cấu hình trong [vercel.json](vercel.json).
2. Trong Settings → Environment Variables, thêm `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID` từ Firebase Web App cho Production. Nếu dùng Preview, cấu hình đủ bốn biến ở đó, ưu tiên dự án Firebase thử nghiệm. Để `FIREBASE_EMULATOR` trống (không khai báo) hoặc đặt `false`. Sau khi đổi biến, tạo deployment mới.
3. Push mã nguồn cùng model, nhãn, cấu hình tiền xử lý và thư viện Web tương ứng. Không commit `frontend/.env`. [Script build](vercel-build.cjs) tải Flutter 3.41.9 khi chưa có SDK, kiểm tra dependency theo lockfile và tạo `frontend/build/web`. Build dừng nếu thiếu cấu hình để tránh phát hành nhầm bản chỉ chạy Guest.
4. Chỉ dùng thông tin công khai của Firebase Web App vì các giá trị được biên dịch vào JavaScript. Không truyền khóa service account. Triển khai Firestore Rules, indexes và Functions riêng theo hướng dẫn Firebase bên dưới. Kiểm tra đăng nhập, tải lại trang, đồng bộ và đăng xuất bằng tài khoản thử trên tên miền đã triển khai.

Nếu log vẫn gọi `bash scripts/vercel-build.sh`, kiểm tra mã commit của deployment và tắt Build Command Override cũ trong Vercel. Lệnh hiện tại là `node vercel-build.cjs`. Để thử từ thư mục gốc với Node.js 22, chạy `node --env-file=frontend/.env vercel-build.cjs`.

## Đăng nhập Google

1. Trong Firebase Console của dự án dùng để build, mở **Authentication → Sign-in method → Google**, bật nhà cung cấp, chọn email hỗ trợ và lưu. Giữ Email/Password để người dùng vẫn đăng nhập được bằng mật khẩu.
2. Trên Web, vào **Authentication → Settings → Authorized domains**. Thêm đúng tên miền Vercel đang dùng, tên miền riêng nếu có và `localhost` nếu thử cục bộ. Chỉ nhập tên miền, bỏ giao thức và đường dẫn. Bản Web dùng bốn biến Firebase ở trên và cửa sổ đăng nhập của Firebase. Không thêm OAuth client secret vào ứng dụng.
3. Trên Android, đăng ký ứng dụng `vn.cleanfood.cleanfoodai` trong cùng dự án Firebase, thêm SHA-1 của từng khóa ký dùng để thử hoặc phát hành. Dùng cấu hình Firebase của ứng dụng Android và truyền thêm `GOOGLE_SERVER_CLIENT_ID` trong tệp `--dart-define-from-file`. Giá trị này là mã OAuth loại **Web application** của cùng dự án, kết thúc bằng `.apps.googleusercontent.com`. Khi thiếu mã này, ứng dụng ẩn nút Google trên Android.
4. Nếu build iOS, dùng cấu hình Firebase iOS, truyền thêm cả `GOOGLE_SERVER_CLIENT_ID` và `GOOGLE_IOS_CLIENT_ID`. Đăng ký `REVERSED_CLIENT_ID` của ứng dụng iOS làm URL scheme trong `ios/Runner/Info.plist` theo [hướng dẫn iOS](https://pub.dev/packages/google_sign_in_ios) trước khi bật nút.

Sau khi triển khai, mở **Cá nhân → Đăng nhập hoặc đăng ký → Tiếp tục với Google**. Chọn tài khoản thử, kiểm tra email và UID trong **Authentication → Users**, tải lại rồi đăng xuất. Đăng nhập Google không tự bật đồng bộ hoặc cấp quyền quản trị. Tài khoản có Google sẽ được yêu cầu xác thực lại bằng Google khi xóa. Xem [Firebase Auth cho Flutter](https://firebase.google.com/docs/auth/flutter/federated-auth) và [cấu hình Android](https://pub.dev/packages/google_sign_in_android).

## Web

Bắt đầu tại thư mục gốc với Flutter trong PATH. Cài đặt phụ thuộc theo [SETUP](SETUP.md).

```powershell
Set-Location frontend
flutter build web --release --no-wasm-dry-run --no-web-resources-cdn -t lib/main.dart
python -m http.server 8712 --bind 127.0.0.1 --directory build/web
```

Truy cập [bản chạy tại máy](http://127.0.0.1:8712/). Phục vụ toàn bộ frontend/build/web, bao gồm assets, vision, wasm, worker và model. Dùng HTTPS ngoài localhost. Xác nhận tệp .wasm có MIME application/wasm và các URL JS trả đúng nội dung. Kiểm tra refresh, camera, IndexedDB và khả năng tải tài nguyên qua mạng chậm. Khi nâng phiên bản cần giữ cùng origin và thử dữ liệu phiên bản trước. Lưu một bản build đã kiểm tra để có thể khôi phục khi cần.

## Android

Chạy trong frontend.

```powershell
flutter build apk --debug -t lib/main.dart
```

Tệp thử nghiệm ở `build/app/outputs/flutter-apk/app-debug.apk`. Không phát hành APK debug. Để đưa lên store, chốt applicationId, tăng version trong pubspec, cấu hình khóa ký release riêng trong Gradle qua biến bí mật, xác minh fingerprint và bỏ cấu hình ký debug cho release nếu còn. Không đưa keystore vào kho. Chạy `flutter build appbundle --release -t lib/main.dart` sau khi cấu hình. Thử nâng bản tại chỗ trên thiết bị ARM64, camera, ảnh lớn, nhắc bữa sau khởi động lại và mất mạng. Không hạ version DB khi quay lại bản cũ.

## iOS

Mở dự án trong frontend/ios. Chạy Flutter từ frontend.

Cần macOS. Kiểm tra bundle ID, quyền ảnh và camera, thông báo, phiên bản iOS tối thiểu theo các pod, provisioning và ký ứng dụng. Thử trên iPhone thật, sau đó dùng `flutter build ipa --release` và xác minh archive trong Xcode. Chưa xác minh được build hoặc TFLite iOS trên Windows.

## Kết nối dự án Firebase riêng

1. Tạo dự án thử riêng, đăng ký ứng dụng đúng nền tảng, bật email/mật khẩu, thêm domain được phép, tạo Firestore, kiểm tra vùng Functions và chi phí. Đảm bảo tài khoản triển khai có quyền phù hợp. Chạy bộ test Emulator trước.
2. Lấy thông số client của từng app từ cấu hình Firebase. Tạo `firebase.local.json` trong frontend cho đúng nền tảng. Dùng mẫu dưới đây và thay các giá trị rỗng. Không nhúng tài khoản dịch vụ, khóa riêng hoặc mật khẩu. Mã client có thể đọc được các define.
3. Thêm `--dart-define-from-file=firebase.local.json` vào lệnh run hoặc build. Không kết hợp với FIREBASE_EMULATOR. Kiểm tra khởi tạo Firebase và xác thực trước khi bật sync. Khi thiếu cấu hình, dùng Guest.
4. Khi đã được phép phát hành, chọn rõ project đích. Kiểm tra rules và indexes, triển khai Functions, sau đó Hosting với nội dung frontend/build/web đã kiểm tra. Chạy nhóm lệnh sau từ thư mục gốc CleanFoodAI.

```json
{
  "FIREBASE_PROJECT_ID": "",
  "FIREBASE_API_KEY": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_SENDER_ID": ""
}
```

```powershell
$cli = ".\backend\functions\node_modules\.bin\firebase.cmd"
& $cli login
& $cli deploy --project PROJECT_ID --only "firestore:rules,firestore:indexes,functions"
Push-Location frontend
try {
    flutter build web --no-web-resources-cdn --dart-define-from-file=firebase.local.json
    if ($LASTEXITCODE -ne 0) { throw "Build Web lỗi" }
} finally { Pop-Location }
& $cli deploy --project PROJECT_ID --only hosting
```

Kiểm tra bằng hai tài khoản thử và hai thiết bị. Xác minh mỗi người chỉ đọc được dữ liệu của mình, ghi qua callable, sửa khi offline, nối lại, chọn phiên bản khi xung đột, xóa tài khoản và kiểm tra bản còn trên các máy. Trước khi mở công khai cần chốt App Check, chính sách lưu và xóa, giám sát chi phí, nhật ký đã ẩn thông tin cá nhân, thông báo quyền riêng tư và quy trình khôi phục backend. Không bật upload ảnh. Xem [kiến trúc](docs/ARCHITECTURE.md) và [các việc còn lại](docs/BACKLOG.md).
