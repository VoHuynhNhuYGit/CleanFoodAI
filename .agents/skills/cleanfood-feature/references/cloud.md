# Tài khoản, đồng bộ và phản hồi P1

Theo README §5.12, §13.3 và §15. Các tính năng độc lập với Guest P0. Phân biệt sự đồng ý chuyển dữ liệu, bật đồng bộ, lưu ảnh và chia sẻ để cải thiện AI.

## F19

**Tài khoản · UC11, UC13, BR15.** S23 cho tiếp tục Guest, đăng ký, xác thực email nếu dùng, đăng nhập hoặc đặt lại mật khẩu. Nếu offline hoặc `AUTH_FAILED`, thông báo an toàn và cho quay về Guest. Không lưu mật khẩu trong SQLite hoặc xuất token ra log.

S24 sau đăng nhập hiển thị hồ sơ đích và phạm vi Guest có thể nhập. Chỉ chuyển dữ liệu được chọn sau đồng ý rõ, xử lý trùng và giữ bản gốc khi thất bại. Không tự gộp tài khoản. Khi đổi hồ sơ, dừng tác vụ cũ, bỏ dữ liệu UI đã cache, kiểm tra chủ sở hữu trước khi nhận kết quả đến muộn. Đăng xuất cho chọn cách xử lý dữ liệu trên máy.

Tách “Đăng xuất” với “Xóa tài khoản”. Nêu phạm vi local và cloud, yêu cầu xác thực lại nếu cần. Giữ quyền thực hiện dọn dữ liệu tới khi đã xử lý tài liệu con, dữ liệu liên quan và xác minh từng bước. Không báo xong khi mất mạng hay còn bước lỗi. Thử Guest → A → Guest → B, từ chối chuyển, xóa dở và thử lại.

## F20

**Đồng bộ · UC11, UC12, BR13, BR15, BR19.** S24 mặc định tắt đồng bộ. Liệt kê các nhóm được chọn như nhật ký, mục tiêu, yêu thích và cài đặt. Ảnh và lịch sử AI không đi theo mặc định. Giải thích khác biệt giữa “Đã lưu trên máy”, “Chờ đồng bộ”, “Đã đồng bộ”, “Lỗi” và “Xung đột”.

Khi có xung đột, cho so sánh hai bản, nêu thay đổi dự kiến khi giữ bản máy hoặc bản đám mây, cho hoãn quyết định. Khi mất mạng, giữ dữ liệu và chờ. Khi tắt, dừng gửi và giải thích trạng thái bản sao hiện có. Áp dụng [quy trình đồng bộ](../../cleanfood-system/references/sync.md).

Thử hai máy cùng sửa một món, sau đó một máy xóa khi máy kia offline. Khi kết nối lại, không ghi đè âm thầm, không tạo lại mục đã xóa do gửi lại. Việc đổi tài khoản khi đang chờ không được chuyển hàng đợi sang UID mới.

## F21

**Phản hồi nhận diện · BR02, BR15, BR16.** Điểm đặt đề xuất là sau khi sửa tên ở S07 hoặc S15, với tùy chọn quản lý ở S18. Luôn cho sửa tên và lưu bữa dù từ chối feedback. Phân biệt bản quét đã cho phép lưu với bản phản hồi phục vụ cải thiện AI.

Nếu người dùng chọn lưu phản hồi trên máy, có thể ghi ID nhãn dự đoán, nhãn sửa, phiên bản model, thời điểm và hồ sơ. Nếu chia sẻ ra ngoài, giải thích dữ liệu nào sẽ gửi, mục đích, nơi nhận và cách quản lý, xin đồng ý riêng theo phạm vi. Tách quyền gửi ảnh. Không mặc định kèm ảnh, thêm vào hàng đợi sync nhật ký hoặc tự huấn luyện lại.

Kiểm tra bổ sung ba tình huống gồm từ chối hoàn toàn, chỉ lưu cục bộ và cho chia sẻ nhãn nhưng không cho gửi ảnh. Quan sát DB và lưu lượng mạng. Khi chưa có dịch vụ nhận hoặc chính sách xử lý được xác định, chỉ thiết kế phần chia sẻ và nêu phần còn thiếu.
