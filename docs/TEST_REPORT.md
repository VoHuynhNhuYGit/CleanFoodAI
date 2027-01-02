# Kết quả xác minh

## Đăng nhập Google · 03/01/2027

- Chrome 390 × 850, Web debug và Firebase Emulator. [Kiểm thử Google](../frontend/tool/google_auth_smoke.cjs) đã qua các bước hủy rồi đăng nhập lại, khôi phục phiên khi tải lại, kiểm tra hộp thoại xóa tài khoản dùng Google, đăng xuất và đăng nhập lại ở trang quản trị. Tài khoản thường bị từ chối quyền quản trị. Không thực hiện xóa tài khoản.
- Dùng bản debug khi chạy `admin-demo.cmd`. Với bản release kết nối Emulator, sau khi tải lại trang, cửa sổ đăng nhập tiếp theo có thể mở nhầm tên miền Firebase của dự án demo. FlutterFire khôi phục địa chỉ Auth Emulator trên localhost trong chế độ debug.
- Kiểm thử email với hai tài khoản và đồng bộ qua Emulator đạt. Flutter analyze không báo lỗi, 13/13 bài kiểm thử đạt. Đã build APK debug. Chưa xác minh OAuth bằng tài khoản Google thật trên Vercel, Android hoặc iOS.

## Đăng nhập và thực đơn riêng · 01/01/2027

- Windows, Flutter Web và SQLite v4. `flutter analyze --no-pub` không báo lỗi. `flutter test --no-pub` đạt 13/13. [Kiểm thử tài khoản](../frontend/test/account_menu_test.dart) chuyển qua khách và hai tài khoản, kiểm tra kết quả ghi đến muộn, tách món, nhật ký, thực đơn, kế hoạch và hàng đợi đồng bộ. [Kiểm thử giao diện](../frontend/test/ui_test.dart) kiểm tra kế hoạch ngày mai và mở khẩu phần 200 g từ thực đơn đã lưu mà chưa ghi bữa.
- Firebase Emulator đạt 5/5 kiểm thử Node với Auth, Firestore Rules và Functions. Đã kiểm tra từ chối UID khác, kiểm tra dữ liệu thực đơn, ngày sai, khẩu phần sai, xóa và xung đột. Node cục bộ là 24, runtime đích là 22.
- [Kiểm thử Chrome](../frontend/tool/account_smoke.cjs) với Emulator đã đăng ký hai tài khoản, lưu bữa và kế hoạch, đổi tài khoản, xác nhận thư viện riêng, đăng nhập lại, tải lại trang và đồng bộ sang ngữ cảnh trình duyệt mới.
- Build Web với cấu hình client trong `frontend/.env` thành công. Kiểm tra nút đăng nhập ở kích thước 390 × 850. Chưa thử tài khoản thật, chưa triển khai backend hoặc kiểm tra Android và iOS cho thay đổi này.

## Bỏ danh mục cài sẵn · 01/01/2027

- Trên Windows, `flutter test --no-pub` đạt 11/11 và `flutter analyze --no-pub` không báo lỗi. [Kiểm thử SQLite](../frontend/test/sync_test.dart) nâng dữ liệu cũ lên v3, giữ món tự nhập trùng tên, lịch sử quét và bữa đã lưu. Sửa khẩu phần từ 200 g xuống 100 g rồi mở lại cho kết quả 77 kcal thay vì 154 kcal.
- Chạy [migration 003](../database/migrations/003.sql) trên SQLite tạm chứa toàn bộ danh mục cũ đã gỡ đủ 57 món, nguồn và số liệu liên quan.
- Build Web thành công. [Kiểm thử Chrome](../frontend/tool/web_smoke.cjs) bắt đầu với thư viện trống, quét ảnh, tạo món, lưu 200 g và kiểm tra 154 kcal trong nhật ký, thống kê và sau khi tải lại.
- Chưa chạy bản cập nhật trên Android, iOS hoặc Firebase thật.

## Trang quản trị · 22/12/2026

Đã kiểm tra bản Web kết nối `demo-cleanfoodai` trên Windows. Xem [hướng dẫn chạy](../SETUP.md#trang-quản-trị).

| Phạm vi | Kết quả | Nội dung |
| --- | --- | --- |
| Flutter | Đạt | Phân tích tĩnh không báo vấn đề, build Web thành công, 8/8 bài qua. [Kiểm thử quản trị](../frontend/test/admin_test.dart) gồm 360, 390, 768, 920, 1280 px, tìm kiếm, hủy, khóa, mở khóa và bảo toàn bữa đã lưu khi danh mục đổi. |
| Firebase Emulator | 4/4 đạt | Kiểm tra quyền truy cập, từ chối quyền đã thu hồi, chặn tài khoản bị khóa, bảo vệ quản trị viên, kiểm tra revision danh mục, gửi và rút phản hồi, hồi quy đồng bộ và xóa tài khoản. |
| Chrome | Đạt | [Playwright](../frontend/tool/admin_smoke.cjs) đăng nhập từ /admin, kiểm tra người dùng mẫu, mở danh mục và xem tab phản hồi trống. |

Máy dùng Node.js 24, runtime đích là 22. Chưa triển khai lên Firebase thật, chưa thử script phân quyền với tài khoản thật hay kiểm thử thay đổi quản trị trên Android. Kiểm thử các thao tác ghi dùng widget và Emulator riêng.

## Bản trước · 15/12/2026

Bản 1.0.0+1 phát triển trên Windows với Flutter 3.41.9, Dart 3.11.5. Các bài chạy sau kiểm tra từng phạm vi riêng. Xem [cách chạy lại](../SETUP.md).

| Phạm vi | Kết quả | Đã quan sát hoặc kiểm tra |
| --- | --- | --- |
| Phân tích tĩnh | Đạt | `flutter analyze --no-pub` không báo vấn đề |
| Unit, repository, widget | 6/6 đạt | Tính theo gram, giữ null, chuẩn hóa tìm kiếm, xếp hạng, cô lập hai hồ sơ, rollback, phiên bản, thử lại, [nâng v1 lên v2 với bữa đã lưu và xử lý xung đột cục bộ](../frontend/test/sync_test.dart), bố cục 360, 390, 768, 1024, 1440, 1920 px và các tuyến chính |
| Web release | Đạt | Flutter build Web, phục vụ frontend/build/web qua HTTP tại localhost |
| Chrome | 1/1 đạt | [Playwright](../frontend/tool/web_smoke.cjs) mở bộ chọn tệp, đưa ảnh tổng hợp qua nhận diện, tìm “pho thit”, chọn Phở thịt 200 g, kiểm tra 154 kcal trong nhật ký, thống kê và sau tải lại |
| Android tích hợp | 1/1 đạt trên AVD 4 GB | [Bài kiểm thử](../frontend/integration_test/device_test.dart) gọi TFLite với ảnh tổng hợp, xác nhận lại món, lưu lặp một yêu cầu, mở lại SQLite, kiểm tra 154 kcal, ảnh bị tắt, xóa scan vẫn còn bữa, xóa bữa |
| Android debug | Build và cài đạt | Build lại từ frontend/lib/main.dart sau integration test. ADB báo quá thời gian chờ khởi chạy ban đầu. Kiểm tra sau đó thấy tiến trình còn chạy, MainActivity có focus và [ảnh trang chủ](screens/android.png) hiển thị ứng dụng |
| Auth, Firestore, Functions | 3/3 đạt | [Kiểm thử Node](../backend/functions/tests/backend.test.js) trên demo-cleanfoodai kiểm tra quyền truy cập, payload, mutation, thử lại, xung đột, xóa và đối chiếu tài khoản Auth cùng dữ liệu phía server |
| Chuẩn bị dữ liệu ML | 1/1 đạt | [Kiểm thử manifest](../ai/training/test_manifest.py) với ảnh sinh để thử mã xử lý dataset |
| Suy luận | Đã thực thi | Model có sẵn chạy được trên Chrome và Android. Ảnh tổng hợp dùng để thử đường đi dữ liệu. Chưa có tập đánh giá độ chính xác |

## Kiểm tra sau khi tách thư mục

Chạy lại từ cấu trúc mới vào 15/12/2026. Flutter analyze trong frontend và dart analyze lib trong database không báo lỗi. Sáu bài Flutter, ba bài trên Firebase Emulator và một bài Python đều qua. Tái tạo danh mục và ánh xạ từ hai tệp nguồn trong thư mục thử riêng cho kết quả trùng với dữ liệu đã đóng gói.

Đã build lại Web, Android debug và chạy lại Playwright với Web ở localhost. Bài tích hợp trên AVD và ảnh chụp Android trong bảng trên thuộc lần kiểm tra trước khi tách. Chưa chạy lại ứng dụng Android mới trên thiết bị.

## Hạn chế đã quan sát

- AVD 2 GB bị hệ thống kết thúc tiến trình vì thiếu bộ nhớ. Bài tích hợp chạy qua sau khi tạo AVD tạm 4 GB. Lần mở APK debug trên AVD 4 GB có hiện tượng bỏ khung hình. Cần đo cold start, bộ nhớ, độ trễ trong profile hoặc release trên máy thật. Chưa xác nhận đã giải quyết giới hạn RAM thấp.
- Firebase Emulator chạy với Node cục bộ 24 và cảnh báo khác runtime đích 22. Cần chạy lại trên đúng phiên bản trước khi triển khai. Chưa kiểm tra luồng tài khoản qua UI trên hai thiết bị, gửi email thật hoặc dự án cloud thật.
- Chưa chạy iOS, thiết bị vật lý, luồng quyền camera thật, nhắc bữa nền, kiểm thử toàn bộ CSV và khả năng tiếp cận. Chưa đo độ trễ p50/p95, kiểm thử tải hoặc đối chiếu với ảnh prototype gốc.
- Bản chạy phát triển chưa được ký phát hành. Danh sách việc tiếp theo nằm ở [P0–P2](BACKLOG.md).
