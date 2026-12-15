---
name: cleanfood-system
description: Thiết kế kiến trúc hoặc triển khai logic hệ thống CleanFoodAI bằng Flutter/Dart, Riverpod, MVVM, repository, hợp đồng nghiệp vụ, SQLite, lưu trữ thiết bị, quyền riêng tư và đồng bộ P1.
---

# Thiết kế hệ thống CleanFoodAI

Đọc [README](../../../README.md) §9–10, §14, §17–18 và mục F trong [bảng chức năng](../cleanfood-feature/SKILL.md). Xác định đầu vào, chủ sở hữu, điều kiện thay đổi dữ liệu và kết quả người dùng quan sát được. Đối chiếu cây thư mục, cấu hình, mã và test đang có. README mô tả phương án dự kiến, các interface và SQL mẫu cần hoàn thiện trước khi chạy.

## Chọn phần cần thiết

| Khi thay đổi | Hướng dẫn chi tiết |
| --- | --- |
| Đơn vị, nguồn, khẩu phần, biểu đồ, mục tiêu hoặc tổng ngày | [Dinh dưỡng và tổng hợp](references/nutrition.md) |
| Model dữ liệu, hồ sơ, seed, SQLite, giao dịch, thời gian hoặc xóa ảnh | [Lưu trữ cục bộ](references/storage.md) |
| P1 đăng nhập, đồng bộ hai chiều, xung đột hoặc xóa tài khoản | [Tài khoản và đồng bộ](references/sync.md) |
| Hợp đồng giữa ảnh, nhãn, model và danh mục | [Nhận diện](../cleanfood-ml/SKILL.md) |

## Kiến trúc mặc định của thiết kế

Ứng dụng Flutter/Dart, package `cleanfoodai`. Ưu tiên Android. Thiết kế P0 theo MVVM, Riverpod, go_router, Repository và SQLite trên máy. P0 cần hoạt động với Guest khi không có mạng. Dùng Python cho pipeline ML riêng. Không ràng buộc luồng P0 vào backend, đăng nhập, Firebase hay dịch vụ phân tích ảnh từ xa.

- **View** trong `lib/features/<feature>/views` hiển thị state, chuyển hành động và điều hướng. Tách widget theo nhu cầu thực. Đặt theme, route và mã lỗi dùng chung dưới `lib/core`.
- **ViewModel** quản lý state bất biến hoặc `AsyncValue`, validation nhập liệu, request đang chạy, khóa gửi lặp và hiệu ứng điều hướng một lần. Inject dependency qua provider để thay thế khi test.
- **Use case và domain** xử lý xác nhận, phép tính, tổng hợp, tạo draft và quy tắc lưu. Đặt entity, validator và interface dùng chung trong `lib/domain`. Giữ độc lập với widget, `BuildContext`, SQL và plugin.
- **Repository** triển khai hợp đồng trong `lib/data/repositories`, kiểm tra hồ sơ, ánh xạ DTO, điều phối giao dịch và trả dữ liệu đã commit. SQLite cung cấp dữ liệu hoạt động cho UI.
- **Data source và service** cô lập DAO, migration, tài nguyên đóng gói, tệp riêng, camera, TFLite và tích hợp hệ điều hành. Chỉ thêm remote khi chọn P1. Không tự lưu bữa trong service nhận diện.

Tổ chức theo feature §10.3 và §17. Không tạo sẵn module rỗng cho giai đoạn sau. Khi khởi tạo theo yêu cầu lập trình, bảo toàn tài liệu hiện có, kiểm tra `pubspec.yaml` trước để tránh tạo app lồng hoặc ghi đè. Kiểm tra Flutter, Android SDK, JDK, plugin và thiết bị theo §18 trước khi lựa chọn phiên bản. Gộp đường dẫn tài nguyên có thật vào khóa `flutter` hiện có. Không suy đoán minimum SDK.

## Hợp đồng giữa các bước

| Sự kiện | Xử lý | Kết quả hoặc điều kiện dừng |
| --- | --- | --- |
| Xác nhận ảnh | `capture` bàn giao ảnh đã kiểm tra, `recognition` gắn request hiện tại và gọi `RecognitionService.recognize` | `RecognitionResult` giữ phiên bản và ứng viên. Chỉ áp dụng cho ảnh và hồ sơ đang hoạt động. |
| Chọn nhãn hoặc tìm tay | `FoodRepository.search` và `getCurrentNutrition(foodId, profileId)` | Món có ID hợp lệ, nguồn tương ứng hoặc trạng thái thiếu. Không có mapping thì mở thư viện. |
| Xác nhận gram | `NutritionCalculator.estimate(reference, weightG)` | `NutritionEstimate` giữ từng số nullable, `missingFields` và snapshot. Nếu thiếu toàn bộ tham chiếu, đi nhánh bổ sung hoặc xác nhận thiếu trước khi tạo draft, không truyền null vào tham số bắt buộc. |
| Xác nhận lưu | Tạo `MealDraft` mang profile, meal/scan tùy chọn, food, nguồn, gram, thời gian, bữa và operation ID. Gọi `MealRepository.saveItem` | Trả item ID đã commit hoặc ID cũ của lần thử lại. Giữ draft khi lỗi. |
| Sửa hoặc xóa | `updateItem` hoặc `deleteItem` kiểm tra hồ sơ và bản ghi gốc. Đổi cả món và thời điểm bữa thì dùng giao dịch chung theo [F08](references/storage.md#f08) | Sau commit cập nhật các ngày bị tác động và chi tiết bữa. |
| Đọc tổng | `getSummaries(profileId, fromDate, toDate)` | `DailySummary` cho S03, S13, S19. Phân biệt số mục và số bữa, bổ sung truy vấn danh sách bữa nếu cần. |

Giữ riêng `requestId` của một lần phân tích, `scan_id` của lịch sử tùy chọn, `operation_id` của một lần thêm món và `mutationId` của một thay đổi cloud. Mỗi ID có vòng đời riêng. Không dùng ID ảnh hay food ID để chống lưu lặp.

## Vòng đời và lỗi

Scanner đi qua `idle → selecting/capturing → preview → processing → recognized → confirmed`, có đường trở về khi lỗi hoặc hủy. Kiểm tra mounted và nhận dạng yêu cầu trước khi phát state sau await. Khi đổi hồ sơ, bỏ kết quả cũ và hủy subscription liên quan. Khi kết thúc tác vụ, giải phóng camera, buffer và interpreter theo vòng đời an toàn.

Ánh xạ lỗi sang `AppFailure(errorCode, safeMessage, retryable)` theo §14.4. Không hiển thị exception native hay ghi ảnh, bữa ăn, mật khẩu hoặc token vào log.

- `CAMERA_PERMISSION_DENIED`, `IMAGE_INVALID` → chọn nguồn khác. `MODEL_UNAVAILABLE`, `INFERENCE_FAILED` → thử lại nếu phù hợp hoặc thêm tay. `FOOD_NOT_FOUND` → S10.
- `INVALID_PORTION` → sửa trường và chặn lưu. `NUTRITION_MISSING` → nêu phần thiếu và lựa chọn tiếp tục có xác nhận.
- `DATABASE_WRITE_FAILED` → giữ draft và thử lại. `PROFILE_MISMATCH` → chặn và tải lại hồ sơ đúng.
- P1 có `AUTH_FAILED`, `SYNC_OFFLINE`, `SYNC_CONFLICT` và `EXPORT_FAILED`. Lỗi cloud không hoàn tác bản ghi đã commit trên máy.

Khi bàn giao thiết kế, chỉ rõ đường gọi, input/output nullable và đơn vị, bảng hoặc tệp bị tác động, ranh giới transaction, lỗi và kiểm thử cho thay đổi. Khi lập trình, kiểm tra cùng luồng với dependency giả lập và tích hợp thật khi có môi trường. Ghi rõ quyết định còn mở theo §25.2.
