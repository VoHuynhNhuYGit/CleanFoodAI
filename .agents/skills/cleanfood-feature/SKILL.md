---
name: cleanfood-feature
description: Thiết kế, triển khai hoặc rà soát một chức năng CleanFoodAI theo F01–F25, use case hoặc luồng liên màn hình. Dùng khi cần nối hành vi người dùng với quy tắc, thay đổi dữ liệu và tiêu chí nghiệm thu.
---

# Thiết kế theo chức năng CleanFoodAI

Dùng [README gốc](../../../README.md) §4–7 và §25.2 để xác định điều người dùng muốn làm. Tìm theo tên hoặc mã dưới đây. Mở đúng tài liệu ở cột cuối và đọc mục F tương ứng. Khi chức năng chạm nhiều màn hình, lần theo dữ liệu qua các bước, kể cả hủy, quay lại và thử lại.

## Bảng tra chức năng

| Mã | Chức năng | Màn hình liên quan | Luồng | Kiểm thử README §19.2 | Hướng dẫn |
| --- | --- | --- | --- | --- | --- |
| F01 | Chụp hoặc chọn ảnh | S04, S05 | UC01 | TC01–TC04, TC33 | [Quét](references/scan.md#f01) |
| F02 | Phân loại, sửa và xác nhận | S06, S07, S10 | UC01 | TC05–TC08 | [Nhận diện](references/scan.md#f02) |
| F03 | Ước lượng theo khẩu phần | S08, S09 | UC01, UC02 | TC09–TC12 | [Tính dinh dưỡng](references/scan.md#f03) |
| F04 | Tổng quan ngày | S03 | UC06 | TC20, TC23 | [Trang chủ](references/diary.md#f04) |
| F05 | Tra cứu món | S10, S11 | UC02 | TC13 | [Thư viện](references/foods.md#f05) |
| F06 | Nhập thủ công | S10–S12, S08, S09 | UC02 | TC13 | [Món tự tạo](references/foods.md#f06) |
| F07 | Lưu món vào bữa | S09, S13, S14 | UC01, UC02 | TC14–TC16 | [Ghi nhật ký](references/diary.md#f07) |
| F08 | Sửa, chuyển, xóa | S13, S14 | UC03, UC04 | TC17–TC19 | [Sửa nhật ký](references/diary.md#f08) |
| F09 | Xem và dùng lại lần quét | S15, S07, S08 | UC05 | TC20, TC21 | [Lịch sử](references/scan.md#f09) |
| F10 | Mục tiêu theo ngày | S16, S03 | UC07 | TC24 | [Mục tiêu](references/diary.md#f10) |
| F11 | Khởi động và dùng offline | S01 và toàn P0 | UC01–UC07 cục bộ | TC22, TC34 | [Offline](references/local.md#f11) |
| F12 | Quản lý ảnh và dữ liệu | S17, S18 | UC13 | TC21, TC32 | [Riêng tư](references/local.md#f12) |
| F13 | Hướng dẫn ban đầu | S02, S17 | §5.10 | Bổ sung | [Hướng dẫn](references/local.md#f13) |
| F14 | Thống kê theo kỳ | S19 | UC06 | TC23 và bổ sung | [Thống kê](references/diary.md#f14) |
| F15 | Món yêu thích | S11, S20, S08 | UC08 | TC25 | [Yêu thích](references/foods.md#f15) |
| F16 | Nhắc bữa | S21 | UC09 | TC26 | [Nhắc nhở](references/local.md#f16) |
| F17 | Hồ sơ và cài đặt | S17 | §5.11 | Bổ sung | [Cá nhân](references/local.md#f17) |
| F18 | Xuất CSV | S22 | UC10 | TC27 | [Xuất tệp](references/diary.md#f18) |
| F19 | Tài khoản | S23, S24 | UC11, UC13 | TC28, TC31 | [Xác thực](references/cloud.md#f19) |
| F20 | Sao lưu và đồng bộ | S24 | UC11, UC12 | TC28–TC31 | [Đồng bộ](references/cloud.md#f20) |
| F21 | Phản hồi AI | Gợi ý S07, S15, S18 | §5.12 | Bổ sung | [Đồng ý chia sẻ](references/cloud.md#f21) |
| F22 | Nhiều món trong ảnh | Gợi ý S05, S07 | §5.13 | Thực nghiệm | [Vùng món](references/research.md#f22) |
| F23 | Ước lượng khối lượng | Gợi ý S05, S08 | §5.13 | Thực nghiệm | [Khối lượng](references/research.md#f23) |
| F24 | Mã vạch | Gợi ý S04, S11 | §5.13 | Thực nghiệm | [Tra mã](references/research.md#f24) |
| F25 | Cập nhật model và danh mục | Gợi ý S01, S17 | §5.13 | Hồi quy | [Phiên bản](references/research.md#f25) |

F01–F12 thuộc P0 dự kiến, trong đó ba chức năng đầu đã xác định. F13–F21 thuộc P1 tùy chọn. F22–F25 thuộc P2. Các dòng “Gợi ý” là phương án gắn vào UI hiện có. Khi chưa có UC hoặc TC riêng, dùng tình huống bổ sung trong tài liệu và ghi rõ là đề xuất. TC35 áp dụng xuyên màn hình.

## Từ yêu cầu đến kết quả có thể kiểm tra

1. Chọn điểm bắt đầu, hồ sơ, dữ liệu đã có và thay đổi người dùng mong đợi. Đọc §5 tương ứng, các BR ở §7, rồi đối chiếu luồng thay thế §6. Chỉ lấy các phần có ảnh hưởng.
2. Với mỗi thao tác quan trọng, ghép **người dùng thấy gì → điều kiện cho phép → sự kiện → dữ liệu đọc/ghi → trạng thái hoặc màn hình tiếp theo**. Ghi rõ những gì vẫn giữ nguyên nếu hủy, mất mạng hay lỗi. Tách việc phân tích ảnh, xác nhận, lưu bữa và đồng bộ.
3. Nếu cần chi tiết chuyên môn, xem [giao diện](../cleanfood-ui/SKILL.md), [hệ thống](../cleanfood-system/SKILL.md), [nhận diện](../cleanfood-ml/SKILL.md) hoặc [nghiệm thu](../cleanfood-qa/SKILL.md). Với yêu cầu thiết kế xuyên tầng, trình bày cùng một tình huống từ UI đến tác động lên dữ liệu.
4. Bàn giao đúng loại kết quả được hỏi. Với đặc tả, kèm đường đi giữa các màn hình, quy tắc dữ liệu, nhánh lỗi và ca kiểm tra có đầu vào, hành động, kết quả quan sát được. Với code, xác minh bằng test phù hợp và chỉ ra giới hạn thực tế.

**Ví dụ** — Người dùng đổi từ 400 g sang 200 g ở S14 sau khi nguồn đã cập nhật. Nếu snapshot lúc lưu có 110 kcal/100 g, bản xem trước là 220 kcal. Trước khi commit, S03 vẫn tính 440 kcal cho mục đó. Lưu thành công thì S13 và S03 cùng phản ánh 220 kcal, số mục giữ nguyên. Nếu hủy, số cũ còn nguyên. Đây là dữ liệu kiểm thử F08, BR09 và TC17–TC19.
