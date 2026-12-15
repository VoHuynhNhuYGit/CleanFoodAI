# Kết quả xác minh · 15/12/2026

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
