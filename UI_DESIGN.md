# CleanFoodAI · Giao diện Web và Mobile

Bản triển khai theo yêu cầu Friendly Minimalism ngày 15/12/2026. Khi khởi tạo chỉ có README v2.0 và bộ skill. Không có prototype hoặc ảnh tham chiếu để so khớp từng pixel. Bảng dưới dùng số màn hình trong yêu cầu mới, còn F và BR giữ nghĩa trong README.

## Trang quản trị bổ sung

Mở `/admin` trên Web hoặc chọn **Cá nhân → Trang quản trị** khi đã có quyền. Tuyến này độc lập với thanh điều hướng S01–S25. Người chưa đăng nhập thấy biểu mẫu đăng nhập. Tài khoản thường thấy thông báo cần quyền và có thể trở về ứng dụng.

Phía trên là số tài khoản, tài khoản đã khóa, bữa đã đồng bộ và phản hồi AI. Bên dưới có ba tab **Người dùng**, **Món ăn** và **Phản hồi AI**. Chọn dòng tài khoản để xem chi tiết. Nút khóa và mở khóa luôn yêu cầu xác nhận. Trên màn hình hẹp, vai trò và trạng thái nằm dưới email. Nút **Tải lại** cập nhật số liệu từ máy chủ.

## Điều hướng

| Mã mới | Điểm vào | Hành vi và nguồn trạng thái |
| --- | --- | --- |
| S01 | Mở ứng dụng | Thương hiệu, tiến độ khởi tạo, thử lại khi mở DB lỗi |
| S02 | Trang chủ lần đầu hoặc Cá nhân → Hướng dẫn | Giới thiệu có thể bỏ qua, tùy chọn đặt mục tiêu. Không xin quyền trong lúc hướng dẫn |
| S03–S05 | Cá nhân → Đăng nhập hoặc đăng ký | Tiếp tục với Google hoặc dùng email và mật khẩu. Ẩn nút Google khi đặt lại mật khẩu. Nếu hủy chọn tài khoản, giữ nguyên biểu mẫu và hồ sơ khách. |
| S06 | Trang chủ / | Ngày chọn, quét hoặc nhập, kcal và macro đã lưu, mục tiêu, bữa gần đây, phím tắt |
| S07–S10 | /scan | Chọn ảnh hoặc mở camera → xem trước, xoay, cắt vuông → phân tích trên máy → chọn gợi ý hoặc tìm tay. Hủy bỏ qua kết quả cũ |
| S11, S15, S17 | Hộp thoại dùng chung từ nhận diện, thư viện, lịch sử hoặc nhật ký | Nhập g, xem số liệu thay đổi tức thì, chọn bữa và thời điểm, ghi chú, xác nhận dữ liệu thiếu. Sửa giờ của bữa ảnh hưởng tất cả món của bữa |
| S12–S14 | /foods | Tìm không dấu, lọc danh mục, chi tiết trên 100 g, đánh dấu yêu thích và tạo món tự nhập |
| S16 | /diary | Lịch, tổng ngày, các bữa, món, thêm vào bữa, sửa và xác nhận xóa |
| Thực đơn | /menus từ Trang chủ, Nhật ký hoặc Cá nhân | Lịch sử ăn uống theo ngày, thực đơn đã lưu và kế hoạch. Chọn từng món để xác nhận ghi vào nhật ký. Thực đơn tương lai chỉ dùng để chuẩn bị bữa |
| S18 | /history | Tìm và lọc ngày, ảnh thu nhỏ nếu cho phép, gợi ý và lựa chọn cuối riêng, liên kết bữa đã lưu |
| S19 | /stats | Ngày, tuần từ thứ hai, tháng dương lịch. Cột hoặc đường cho năng lượng, vòng tròn cho tỷ lệ năng lượng từ macro đủ dữ liệu |
| S20 | /stars | Tìm và chọn từ các món đã lưu yêu thích |
| S21 | Trang chủ hoặc Cá nhân | Mục tiêu tùy chọn, có ngày hiệu lực và thao tác tắt |
| S22 | Cá nhân → Nhắc bữa ăn | Lịch hằng ngày cho sáng, trưa, tối. Web yêu cầu tab mở và quyền thông báo |
| S23–S24 | /profile | Tên hiển thị, giao diện tối, tùy chọn đồng bộ, xuất CSV, trợ giúp và nguồn |
| S25 | Cá nhân → Dữ liệu và quyền riêng tư | Lưu lịch sử và ảnh tách biệt. Xác nhận riêng cho xóa ảnh, lịch sử, nhật ký, hồ sơ |

## Hệ thống thiết kế

- Màu chính `#286547`, phụ `#95C8A3`, mặt nhấn `#E6F3E9`, nền `#F6F8F3`, thẻ `#FFFFFF`, chữ `#23352A` và `#59695F`. Protein xanh lam `#6597CC`, carbohydrate vàng `#E9B65B`, chất béo xanh lá `#95C8A3`.
- Material 3 trong `frontend/lib/core/theme.dart`. Web ưu tiên Segoe UI và Arial, có Roboto đi kèm. Tiêu đề trang 25/31, nhóm 19, thân bài 15. Thẻ bo 22, nút chính cao tối thiểu 50. Hình bát thức ăn vẽ bằng CustomPainter. Biểu tượng món trong danh mục chỉ mang tính minh họa.
- Dưới 720 px có 5 đích dưới màn hình. Từ 720 px dùng thanh biểu tượng. Từ 1024 px hiện sidebar đầy đủ. Nội dung giới hạn 1240 px, số cột theo không gian còn lại. Nhóm bộ lọc cuộn ngang trong vùng riêng.
- Trống có lối thêm, lỗi có hướng thử lại hoặc nhập tay. Giá trị thiếu hiển thị “—”, có đếm số mục thiếu. Không sinh mục tiêu khi chưa thiết lập. Thanh tiến độ dùng mục tiêu thực, màu không biểu thị tốt hoặc xấu.
- Kiểm thử hồi quy với `frontend/test/ui_test.dart`, sau đó kiểm tra thêm thiết bị thật, bàn phím, chữ phóng lớn, TalkBack và VoiceOver trước phát hành.
