---
name: cleanfood-qa
description: Lập hoặc thực hiện kiểm thử, review tiêu chí nghiệm thu, kiểm tra hồi quy, chuẩn bị demo và bàn giao CleanFoodAI theo TC01–TC35, NFR01–NFR15 và phạm vi đã chọn.
---

# Kiểm thử và nghiệm thu CleanFoodAI

Đọc [README](../../../README.md) §16, §19 và [dòng chức năng cần kiểm tra](../cleanfood-feature/SKILL.md). Khi cần demo hoặc bàn giao, xem thêm §21–23. Phân biệt review đặc tả, kế hoạch thử, kiểm thử đã chạy và nghiệm thu trên thiết bị. Chỉ báo đạt cho kết quả có bằng chứng.

## Chọn ca theo thay đổi

Chọn TC của chức năng và các điểm ảnh hưởng trực tiếp. Ghi cho mỗi ca phiên bản, điều kiện ban đầu, hồ sơ, dữ liệu mẫu, thao tác, kỳ vọng ở UI và kho dữ liệu, kết quả thực, bằng chứng và trạng thái. Dùng dữ liệu tổng hợp hoặc được phép sử dụng. Tách ca bổ sung khỏi mã chính thức.

| Phạm vi | TC trong README | Điều cần quan sát |
| --- | --- | --- |
| F01, F02 | TC01–TC08, TC33 | Camera và picker, EXIF, quyền, hủy, Top-k, mapping, ảnh ngoài lớp, model lỗi, yêu cầu cũ, vòng đời |
| F03 | TC09–TC12 | [Fixture và công thức](../cleanfood-system/references/nutrition.md), giá trị không hợp lệ, null so với 0, đơn vị |
| F05, F06 | TC13 | Có và không dấu, nguồn tự nhập, lọc theo hồ sơ, thêm không cần ảnh |
| F07, F08 | TC14–TC19 | Nhiều món, ghi lặp, rollback, sửa từ snapshot, xóa mục cuối, đổi seed |
| F04, F09, F12 | TC20, TC21, TC32 | Chưa lưu không tăng tổng, xóa scan giữ bữa, tắt ảnh và dọn tệp |
| F11, lưu trữ | TC22, TC34 | Khởi động offline, lưu và mở lại, nâng schema không mất dữ liệu |
| F04, F10, F14 | TC23, TC24 | Ngày ăn qua nửa đêm, không ghi nhận, số mục thiếu, hiệu lực mục tiêu |
| F15, F16, F18 | TC25–TC27 | Yêu thích không trùng, hủy lịch cũ, CSV UTF-8 an toàn và chủ động chia sẻ |
| F19, F20 | TC28–TC31 | Đổi hồ sơ, restart khi pending, retry, xung đột, xóa, kiểm tra quyền theo UID |
| Mọi màn liên quan | TC35 | Chữ lớn, nhãn đọc màn hình, focus và nút chính không bị che |

Bổ sung khi được chọn F13 bỏ qua và xem lại, F17 khôi phục cấu hình sau khởi động, F21 từ chối chia sẻ vẫn sửa nhãn. F14 thử mẫu số khác nhau theo chất và tỷ lệ macro khi tổng bằng 0. Với [F22–F25](../cleanfood-feature/references/research.md), chọn bộ đánh giá riêng cho detection, sai số khối lượng, mã vạch hoặc rollback.

## Chọn tầng kiểm tra và bằng chứng

- **Unit** cho validator, phép tính, tổng từng chất, mapping, hiệu lực mục tiêu và operation ID. **Widget** dùng provider thay thế để phát loading, rỗng, lỗi, thiếu dữ liệu, kết quả muộn và xác nhận xóa. Kiểm tra cả hiệu ứng điều hướng chỉ một lần.
- **Integration** dùng SQLite tạm, phiên bản DB trước, khởi động lại, ảnh thật hợp lệ và thiết bị khi có. Gây lỗi giữa ghi meal và item, sau commit trước khi UI nhận ID. Lần đầu phải rollback, lần sau retry phải tìm đúng ID cũ. Kiểm tra cả nhật ký lẫn dashboard.
- **NFR01, NFR02, NFR03** đo cold/warm, median và p95 riêng cho inference và toàn luồng, phản hồi UI trong profile build, bộ nhớ khi quét ít nhất 20 lần, chuyển nền và mở lại camera.
- **NFR04, NFR05, NFR06** thử F01–F12 ở chế độ máy bay sau cài đặt đầy đủ, kiểm tra FK, migration, dữ liệu trùng, làm tròn sau cộng và dữ liệu thiếu.
- **NFR07, NFR08, NFR15** thử hai hồ sơ bằng dữ liệu giả, kiểm tra quyền, mạng, tệp còn lại và log release. Không dùng nhật ký cá nhân làm minh chứng. Với P1, dùng môi trường kiểm thử cho Auth, Rules và xóa tài khoản.
- **NFR09, NFR10, NFR11, NFR14** quan sát người dùng quét, sửa, nhập gram và lưu. Thử chữ lớn, TalkBack, tương phản, mô tả biểu đồ, tiếng Việt và locale trên Android thật cùng emulator. Kiểm tra iOS riêng nếu có môi trường.
- **NFR12, NFR13** đối chiếu cấu trúc module, DI, lint, tài liệu, split, class order, preprocessing, seed, phiên bản thư viện và model hash với [báo cáo AI](../cleanfood-ml/SKILL.md).

## Chạy và kết luận

Kiểm tra công cụ, `pubspec.yaml`, assets, tệp test và thiết bị trước khi chạy. Khi chỉ có tài liệu, lập ca với đầu vào và kỳ vọng, đánh dấu chưa chạy. Khi có ứng dụng, từ thư mục chứa pubspec, chọn lệnh phù hợp §18.7 như `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test`, `flutter test integration_test` và `flutter run --profile`. Thu hẹp đường dẫn theo tệp có thật. Ghi lệnh, exit code, thiết bị và lỗi chưa xử lý.

**Nghiệm thu P0.** Theo §19.3–19.4, kiểm tra phạm vi đã thống nhất, code review, tình huống lỗi và rỗng, test đạt, tài liệu cập nhật và không hồi quy. Cần bằng chứng bản cài Android thật, AI có báo cáo riêng, CRUD chính xác, không mất hoặc lộ dữ liệu và luồng offline quét → xác nhận → tính → lưu → đóng mở → xem lại. Không dùng test mock làm kết quả chạy thiết bị.

**Khi yêu cầu demo hoặc phát hành.** Đối chiếu checklist §22. Ghi app/build, model, dữ liệu, schema, quyền sử dụng, checksum, cấu hình release, known issues và cách quay lại bản trước. Thử đúng bản cài dùng để demo. Trình diễn Guest, quét, sửa gợi ý, đổi gram, lưu, sửa hoặc xóa, kiểm tra tổng, lặp offline và nêu giới hạn AI. Không đánh dấu đã phát hành từ kết quả build.

Trong báo cáo dùng các trạng thái đạt, không đạt, chưa chạy hoặc ngoài phạm vi. Với lỗi, ghi bước tái hiện, hậu quả, kết quả kỳ vọng và cách xác minh sau sửa. Ghi các mục tiêu chưa đo riêng với số đo thật.
