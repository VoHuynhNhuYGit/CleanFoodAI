# Khởi động, dữ liệu trên máy và cài đặt

README §5.9–5.11, §13, §15.1, §18.6. S17 có phần trợ giúp và quyền riêng tư từ P0. Chỉ hiện tiện ích P1 khi có luồng hoạt động.

## F11

**Ngoại tuyến · BR10, BR15, BR20.** S01 hiển thị logo trong khi mở SQLite, kiểm tra migration, nhập seed theo phiên bản, khôi phục hoặc tạo hồ sơ Guest và kiểm tra metadata model. Khởi động từ tài nguyên cục bộ, không chờ mạng, Firebase hay đăng nhập. Mở S03 hoặc hướng dẫn ngắn có thể bỏ qua.

Tách lỗi theo khả năng còn dùng. Nếu DB không mở được, báo lỗi có thể thử lại và bảo toàn DB. Nếu model lỗi nhưng DB hoạt động, cho vào S10 và nhật ký. Nếu thiếu nguồn, chuyển sang F06 với thông tin rõ ràng. Với tài khoản P1 offline, chỉ hiện dữ liệu đã có trên máy và trạng thái chờ của thao tác cloud.

Thử cài đủ assets, bật chế độ máy bay **trước lần mở**, quét → sửa nhãn → tính → lưu → đóng hẳn → mở lại. So sánh ID, snapshot, tổng ngày, rồi thử thêm thủ công, sửa, xóa, lịch sử, mục tiêu và quyền riêng tư khi vẫn offline. Kiểm tra riêng model thiếu.

## F12

**Quản lý dữ liệu · BR14–BR16.** Từ S17 mở S18. Tách lựa chọn lưu lịch sử với lưu ảnh, mặc định tắt lưu ảnh. Giải thích ảnh tạm, quyền camera, nguồn dữ liệu và giới hạn AI. Nếu chỉ lưu lịch sử thì đường dẫn ảnh trống. Nếu thiết kế cho giữ ảnh khi tắt lịch sử, xác định nơi quản lý và cách xóa trước khi bật tổ hợp này.

Đặt các thao tác xóa ảnh, lịch sử quét, nhật ký và toàn bộ hồ sơ cục bộ thành lựa chọn riêng. Nêu phạm vi, dữ liệu còn lại, ảnh hưởng đến bản sao cloud nếu có và yêu cầu xác nhận đúng thao tác. Tắt lưu ảnh chỉ điều chỉnh lựa chọn lưu, không mặc nhiên xác nhận xóa kho ảnh cũ. Tắt đồng bộ không xóa bản sao cloud.

Lọc đúng hồ sơ. Xóa ảnh thì xóa liên kết ảnh, giữ thông tin quét khi được phép. Xóa scan giữ nhật ký. Xóa nhật ký giữ danh mục. Xóa hồ sơ không tác động seed hoặc hồ sơ khác. Dọn tệp riêng và báo phần còn sót nếu lỗi. Thử hủy ở từng phạm vi, xóa ảnh khi còn liên kết, kiểm tra DB, tệp, log và mạng sau khởi động lại.

## F13

**Hướng dẫn P1.** S02 trình bày ngắn từng việc với hình minh họa nếu có quyền dùng. Giới thiệu “Chụp rõ một món”, “Kiểm tra gợi ý và số gram”, “Bạn quyết định khi nào lưu”. Nêu ảnh được xử lý trên máy, kết quả là ước tính. Có “Bỏ qua” và “Bắt đầu”, cả hai dẫn về S03. Xin quyền khi mở tính năng tương ứng.

Lưu trạng thái `onboarding_done` theo hồ sơ và cho xem lại từ trợ giúp S17. Kiểm tra bổ sung bằng lần đầu bỏ qua, khởi động lại và xem lại hướng dẫn. Không phát sinh prompt camera hay thông báo trong lúc giới thiệu.

## F16

**Nhắc bữa P1 · UC09.** S21 chọn bữa, giờ địa phương, ngày trong tuần, bật/tắt và hiển thị lần nhắc kế tiếp nếu biết. Chỉ xin quyền khi người dùng chọn bật. Khi từ chối, thông báo “Chưa bật nhắc bữa”, cho mở cài đặt nếu phù hợp. Không dùng lượng kcal còn lại làm nội dung nhắc.

Xác thực giờ và ngày, lưu ID thông báo theo hồ sơ, đối chiếu với lịch hệ điều hành. Chỉnh hoặc tắt thì hủy lịch cũ, tính lại theo múi giờ khi thay đổi. Nếu lập lịch mới thất bại, hiển thị trạng thái thực và cho thử lại. Khi đổi hồ sơ, tránh nhắc từ hồ sơ trước. Thử chỉnh giờ hai lần, đổi múi giờ rồi tắt, không để thông báo trùng.

## F17

**Hồ sơ và tùy chỉnh P1 · BR15, BR17.** S17 nhóm tên hiển thị tùy chọn, giao diện sáng/tối, định dạng, ngôn ngữ nếu hỗ trợ, trợ giúp và thông tin phiên bản. Liên kết S15, S16, S18. Bổ sung các điểm đến P1 đã triển khai. Không bắt nhập tên thật, chiều cao hay cân nặng.

Đọc và lưu cấu hình theo hồ sơ. Dùng locale khi trình bày số, ngày và đơn vị, giữ ID nghiệp vụ và giá trị lưu ổn định. Nếu ghi lỗi, cho biết cấu hình nào chưa lưu. Thử đổi theme, bỏ trống tên, đóng hẳn rồi mở lại ứng dụng, rồi đổi hồ sơ. Kiểm tra bổ sung độ tương phản và cài đặt đúng từng người.
