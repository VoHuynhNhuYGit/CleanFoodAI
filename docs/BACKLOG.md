# Kế hoạch và mức sẵn sàng · 15/12/2026

Các mức dưới đây sắp theo rủi ro đối với bản demo và phát hành. “Có mã” cần thêm bằng chứng trước khi nghiệm thu toàn bộ. Xem [báo cáo kiểm thử](TEST_REPORT.md).

| Ưu tiên | Nhóm | Hiện có | Việc cần hoàn tất và cách nghiệm thu |
| --- | --- | --- | --- |
| P0 | Quét và xác nhận | Ảnh từ tệp hoặc camera, cắt và xoay, gợi ý, sửa tay, cảnh báo điểm thấp | Thử camera thật, từ chối quyền, tệp hỏng, ảnh lớn, thiếu RAM. Bảo đảm hủy an toàn, chọn lại được và không lưu nhầm |
| P0 | Chất lượng nhận diện | Model có sẵn chạy Android và Web, liên kết danh mục còn ít | Thu xếp dữ liệu có quyền sử dụng, đánh giá món Việt và ảnh ngoài tập, hiệu chỉnh ngưỡng, đo thời gian và bộ nhớ. Kiểm tra từng ánh xạ trước khi mở rộng |
| P0 | Nhật ký và dữ liệu | Guest, sửa khẩu phần, nhiều món, snapshot, tổng ngày, lịch sử riêng, SQLite v2 | Đã thử nâng v1 lên v2 với một bữa. Kiểm tra thêm đổi múi giờ, bị ngắt giữa lần lưu, lịch sử dài, xóa ảnh. Kiểm tra không nhân đôi và không mất nhật ký |
| P0 | Thiết bị | Flutter Web và Android debug đã build | Theo dõi bộ nhớ trên Android RAM thấp, kiểm thử camera trên máy thật và build iOS trên macOS trước khi cam kết hỗ trợ |
| P1 | Tài khoản và đồng bộ | Auth, rules, hai callable, outbox, xung đột, xóa tài khoản | Kiểm thử giao diện với emulator và hai thiết bị, offline và đổi tài khoản. Làm rõ việc chuyển Guest có xác nhận và đồng bộ từng nhóm. Tối ưu phân trang, giới hạn chi phí và xử lý bản sao cục bộ sau khi xóa từ xa |
| P1 | Hỗ trợ cá nhân | Mục tiêu, biểu đồ, yêu thích, nhắc hằng ngày, CSV, dark mode | Kiểm tra thông báo sau reboot, đổi múi giờ và xuất CSV nhiều ngày. Xem xét tùy chọn ngày trong tuần, khẩu phần yêu thích, ảnh minh họa từng món có bản quyền sử dụng |
| P1 | Thiết kế và khả năng tiếp cận | Bộ token chung và bố cục thích ứng | So với bản thiết kế gốc khi có, kiểm tra phóng chữ, bàn phím, độ tương phản, trình đọc màn hình và Safari |
| P2 | Nghiên cứu | Chưa đưa vào ứng dụng | Đánh giá riêng nhận diện nhiều món, ước lượng khối lượng từ ảnh, barcode, cập nhật model từ xa sau khi luồng P0 đạt yêu cầu |
