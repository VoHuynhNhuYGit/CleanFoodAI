---
name: cleanfood-ui
description: Thiết kế hoặc sửa UI/UX CleanFoodAI trên Flutter, từ wireframe, Material 3, điều hướng S01–S24 đến widget, nội dung tiếng Việt, lỗi và khả năng tiếp cận.
---

# Thiết kế giao diện CleanFoodAI

Tra [README](../../../README.md) §8, §10.4, §14.4 và §16, rồi mở mục F tương ứng trong [bảng chức năng](../cleanfood-feature/SKILL.md). Khi đã có mã, kiểm tra theme, router, widget và state hiện hành trước khi bổ sung. Ưu tiên trải nghiệm cầm điện thoại Android bằng một tay, nội dung tiếng Việt có dấu.

## Xác định đầu ra

- Khi được yêu cầu thiết kế, thể hiện thứ tự nội dung bằng wireframe hoặc đặc tả bố cục cụ thể. Với từng màn hình, ghi điểm vào, dữ liệu mẫu đã gắn nhãn, nội dung thật trên nút, điều kiện bật, hành vi quay lại, trạng thái lỗi và đích đến. Ví dụ “Xác nhận món” chỉ sang S08 sau khi đã chọn một món hợp lệ.
- Khi triển khai, ánh xạ từng khối sang widget, state đọc và sự kiện gửi cho ViewModel. Tách widget dùng lại khi cùng hành vi, ví dụ hàng giá trị dinh dưỡng và thông báo dữ liệu thiếu. Mẫu giả lập cho preview hoặc widget test phải tách khỏi bản phát hành.
- Khi review, chỉ ra bước tái hiện, màn hình, hậu quả và cách sửa. Ưu tiên lỗi làm người dùng lưu sai bữa, nhầm dữ liệu thiếu, mất bản nháp hoặc cấp quyền ngoài ý muốn.

## Ngôn ngữ thị giác

Dùng định hướng Material 3 của §8.1 làm mặc định khi chưa có theme. Đặt màu và kiểu chữ trong theme dùng chung. Bộ màu dưới đây là đề xuất của README.

| Vai trò | Màu | Cách dùng |
| --- | --- | --- |
| Chính | `#176B45` | Nút có hành động chính, mục đang chọn |
| Phụ | `#79BA85` | Điểm nhấn, nền phụ có chữ tối khi đủ tương phản |
| Nền và bề mặt | `#F4F8F5` và `#FFFFFF` | Nền dịu, vùng nhập và nhóm dữ liệu |
| Chữ | `#192D24` | Tiêu đề, số đo, nhãn quan trọng |
| Chú ý | `#F5AD42` | Đi cùng biểu tượng và lời giải thích, tránh phán xét món ăn |

Dùng font hệ thống hỗ trợ tiếng Việt hoặc Be Vietnam Pro nếu có quyền đóng gói. Đề xuất ban đầu cho màn nhỏ là lề ngang 16 dp, khoảng cách trong nhóm 8 dp, giữa nhóm 16–24 dp, vùng chạm từ 48 dp. Điều chỉnh theo theme và kiểm thử thực tế. Dùng thẻ bo góc khi cần gom thông tin, tránh lồng thẻ cho từng dòng. Chọn một hành động nổi bật cho mỗi bước.

Đặt số và đơn vị cạnh nhau, căn theo cột khi so sánh. Số đo chính dễ nhìn hơn nhãn phụ. Số và ngày dùng locale, ví dụ “14,4 g”. Kiểm tra cả khi bàn phím dùng dấu chấm và khi dùng dấu phẩy. Giữ trường nhập và lỗi nhìn thấy khi bàn phím mở. Trên màn rộng giới hạn chiều rộng form, có thể ghép ảnh và nội dung khi vẫn giữ thứ tự đọc.

## Điều hướng và bố cục

Dùng shell Trang chủ · Nhật ký · Quét · Thống kê · Cá nhân. Làm Quét nổi bật. P0 có thể ẩn Thống kê hoặc dùng tổng quan đã hoạt động. Giữ ngày đang xem khi đổi tab. Khi mở chi tiết hoặc camera, tránh để thanh điều hướng che nút chính. Với các điểm đến P1, chỉ đưa vào luồng được chọn.

| Màn hình | Từ trên xuống và hành vi chính |
| --- | --- |
| S01 · Khởi động | Logo, trạng thái chuẩn bị trên máy, thử lại khi khởi tạo lỗi. Nếu chỉ AI lỗi vẫn vào được luồng thủ công. |
| S02 · Hướng dẫn | Mỗi bước minh họa một việc, có Bỏ qua. P0 chỉ cần hướng dẫn ngắn, P1 xem lại từ S17. |
| S03 · Trang chủ | Ngày, tổng và độ đầy đủ, mục tiêu nếu có, Quét món, Thêm thủ công, bữa gần đây. Chọn bữa mở S14. |
| S04 · Máy ảnh | Khung ngắm, hướng dẫn một món, chụp, chọn ảnh, lối sang S10 khi thiếu quyền. |
| S05 · Xem trước | Ảnh đúng hướng, chụp lại hoặc đổi nguồn, Phân tích ảnh sang S06. |
| S06 · Xử lý | Ảnh hiện tại, tiến trình không giả phần trăm, hủy, thử lại hoặc nhập tay. |
| S07 · Nhận diện | Ảnh, cảnh báo khi cần, tối đa ba hàng chọn một có điểm, Tìm món khác, Xác nhận món. |
| S08 · Dinh dưỡng | Món và dạng chế biến, gram, kcal, ba macro, nguồn và ghi chú ước tính. Đổi món hoặc sang S09. |
| S09 · Thêm vào bữa | Tóm tắt, ngày giờ, loại bữa, ghi chú, xác nhận nếu thiếu số liệu, Lưu vào nhật ký. |
| S10 · Tìm món | Ô tìm, kết quả, Tạo món mới. Trả lựa chọn về đúng luồng đã mở tìm kiếm. |
| S11 · Chi tiết món | Tên, dạng chế biến, thông tin trên 100 g, nguồn, khẩu phần, Chọn món. Yêu thích ở P1. |
| S12 · Tạo món | Tên, trường tùy chọn theo 100 g, nhãn tự nhập, Lưu món hoặc Hủy. |
| S13 · Nhật ký | Chọn ngày, tổng phần biết, bốn nhóm bữa, từng món với gram và kcal, thêm vào đúng bữa. |
| S14 · Chi tiết bữa | Snapshot từng món, sửa gram, đổi món, giờ hoặc bữa, thêm và xóa đúng phạm vi. |
| S15 · Lịch sử | Ngày quét, ảnh nếu còn, gợi ý và lựa chọn cuối, liên kết mục đã lưu, ghi nhận thêm hoặc xóa. |
| S16 · Mục tiêu | Chỉ tiêu tùy chọn có đơn vị, ngày hiệu lực, lưu hoặc tắt. |
| S17 · Cá nhân | Lịch sử, mục tiêu, dữ liệu và quyền, trợ giúp, phiên bản nguồn và model. Thêm tùy chỉnh P1 khi có. |
| S18 · Dữ liệu | Lựa chọn lưu lịch sử và ảnh riêng, nhóm thao tác xóa tách biệt và xác nhận đúng phạm vi. |
| S19 · Thống kê | Khoảng ngày, mẫu số, tổng và trung bình, biểu đồ kèm mô tả, số mục thiếu từng chất. |
| S20 · Yêu thích | Danh sách, khẩu phần hay dùng, bỏ yêu thích, chọn lại qua S08. |
| S21 · Nhắc bữa | Giờ, thứ trong tuần, quyền, công tắc và trạng thái lịch thực tế. |
| S22 · Xuất dữ liệu | Chọn khoảng, xem số mục, tạo CSV, chủ động lưu hoặc chia sẻ. |
| S23 · Xác thực | Đăng nhập, đăng ký, xác thực, quên mật khẩu và lối vào Guest. |
| S24 · Tài khoản | Hồ sơ đích, nhập dữ liệu Guest, phạm vi đồng bộ, xử lý xung đột, đăng xuất và xóa tách biệt. |

## Thiết kế trạng thái trước khi nối sự kiện

Chọn các trạng thái có thể xảy ra theo §8.5. Dùng các mẫu câu dưới đây như gợi ý, thay dữ liệu động theo state.

| Tình huống | Phản hồi và hành động |
| --- | --- |
| Trống | “Chưa có bữa ăn trong ngày này” kèm Thêm món. Không vẽ biểu đồ rỗng như đã ăn 0 kcal. |
| Đang xử lý | Phản hồi ngay, ngăn gửi trùng. Cho hủy khi an toàn. Rời S06 rồi thì bỏ qua kết quả cũ. |
| Thành công | “Đã phân tích ảnh” cho S07. Chỉ dùng “Đã lưu vào nhật ký” sau khi S09 nhận ID đã commit. |
| AI chưa chắc | “Bạn kiểm tra lại tên món nhé” kèm lựa chọn khác và đường nhập tay. Không dùng điểm AI làm phần trăm dinh dưỡng. |
| Thiếu chất | “Chất béo — Chưa có dữ liệu”. Giữ 0 nếu nguồn ghi 0. Nêu trường thiếu trước khi xác nhận lưu. |
| Từ chối quyền | Giải thích mục đích, cho chọn ảnh hoặc nhập tay. Chỉ gợi ý mở cài đặt khi phù hợp. |
| Offline | Vẫn cho lưu trên máy. Chỉ báo chờ mạng cạnh chức năng cần mạng. |
| Lỗi lưu | “Chưa lưu được bữa ăn. Thông tin bạn nhập vẫn còn.” Giữ form. Thêm mới thì dùng lại mã thao tác. Khi sửa mà chưa rõ kết quả, đọc lại bản ghi trước khi thử lại. |
| Chờ hoặc xung đột | “Đã lưu trên máy · Chờ đồng bộ” hoặc cho xem hai phiên bản và chọn cách xử lý. |

## Kiểm tra giao diện

Kiểm tra màn hẹp, chữ hệ thống lớn, bàn phím mở, tên món dài, ảnh dọc/ngang và khoảng trống an toàn. Ưu tiên nội dung cuộn, cho hàng macro xuống dòng khi cần. Thử TalkBack, VoiceOver nếu có iOS, nhãn biểu tượng, thứ tự focus, trạng thái chọn và thông báo lỗi. Kiểm tra tương phản thực của các cặp màu. Biểu đồ có mô tả bằng chữ và không phụ thuộc riêng vào màu. Không dùng biểu tượng chứng nhận y tế hay thông điệp đánh giá người ăn.

Khi có Flutter, kiểm tra bằng widget test và thiết bị cho phần đã làm. Khi chỉ có thiết kế, mô tả điều kiện kiểm tra TC35, NFR02, NFR09, NFR10 và NFR14, ghi rõ chưa kiểm thử trên máy.
