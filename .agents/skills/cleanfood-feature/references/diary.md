# Nhật ký và số liệu từ các bữa đã lưu

README §5.4, §5.6, §5.8, §5.10–5.11, §12.5, §13.3–13.6. S03, S13, S19 và S22 đọc dữ liệu cùng hồ sơ từ SQLite. Tách ngày ăn khỏi ngày quét.

## F04

**Trang chủ · BR10–BR12, BR17, BR18.** S03 đặt điều khiển ngày ở đầu, số kcal đã ghi nhận nổi bật, ba macro có đơn vị bên dưới. Hiện số bữa, lối “Quét món”, “Thêm thủ công” và bữa gần đây mở được S14. Nếu có mục tiêu hiệu lực, hiển thị tiến độ trung tính. Không ép tạo mục tiêu.

Truy vấn theo `profile_id` và `local_date`. Đếm bữa riêng với số món. Ngày trống hiện “Chưa ghi nhận bữa nào” và nút thêm. Nếu có món nhưng toàn bộ kcal thiếu, hiện “—” kèm số món thiếu. Nếu biết một phần, ví dụ “440 kcal đã biết · 1 món thiếu năng lượng”. Giá trị 0 đã biết vẫn hiện 0. Dùng cùng nguồn tổng với S13 và cập nhật sau commit.

Thử chụp hôm nay nhưng lưu cho hôm qua, sau đó chuyển sang hôm nay. Hai ngày phải cập nhật đúng. Quét chưa lưu không tham gia tổng.

## F07

**Lưu bữa · BR01, BR08, BR10–BR13.** S09 tóm tắt món, gram, kết quả và trường thiếu. Chọn ngày, giờ, loại bữa, bữa hiện có hoặc tạo mới theo luồng, ghi chú tùy chọn. Cho quay lại sửa khẩu phần. Hỗ trợ nhiều bữa cùng loại trong ngày. Một bữa có nhiều mục độc lập.

Chỉ bật “Lưu vào nhật ký” khi đã xác nhận món, khẩu phần hợp lệ, thời điểm, loại bữa và phần thiếu nếu có. Chuyển `draft → saving → saved/error`. Mỗi lần thêm một mục có một `operation_id`. Trong trạng thái đang ghi, khóa gửi lặp. Khi lỗi giữ dữ liệu và cho thử lại cùng ID. Chỉ sau commit mới báo “Đã lưu vào nhật ký” một lần, cho xem bữa hoặc quét tiếp.

Kiểm tra hai lần bấm nhanh, lỗi giữa ghi meal và item, mất phản hồi sau commit và chủ động thêm cùng món lần nữa. Kỳ vọng lần thử lại trả item cũ, lần thêm có chủ đích tạo item mới. Xem [giao dịch và khóa](../../cleanfood-system/references/storage.md).

## F08

**Xem, sửa và xóa · BR08–BR14.** S13 có lịch, tổng phần biết, nhóm sáng, trưa, tối, phụ, từng bữa và “Thêm món”. S14 mở đúng ID, hiện nguồn và số liệu tại thời điểm lưu. Phân biệt chỉnh cả bữa với chỉnh một món. Nếu chuyển riêng một mục, nêu rõ bữa đích và xử lý bữa nguồn rỗng trong giao dịch.

- Sửa gram dùng tham chiếu trên 100 g trong snapshot. Đổi món yêu cầu xác nhận và lấy snapshot mới. Đổi giờ cập nhật UTC, ngày địa phương và offset. Không tự lấy nguồn mới khi chỉ đổi ghi chú.
- Xóa nêu đúng món hoặc cả bữa, cho xác nhận hoặc hoàn tác phù hợp. Xóa món cuối dọn bữa rỗng trong cùng transaction. Hủy giữ nguyên. Nếu bản ghi đã mất, thông báo và tải lại.
- Khi sửa cả gram và ngày giờ của bữa, hiển thị rõ các món cùng chuyển ngày. Lưu tất cả thay đổi trong một giao dịch. Nếu lỗi trước commit, giữ bản nháp trên S14 và số cũ ở S03, S13. Nếu không rõ kết quả sau khi gửi, [đọc lại trước khi thử sửa](../../cleanfood-system/references/storage.md#f08).
- Sau thành công, làm mới ngày cũ và ngày mới. Thử đổi seed giữa hai lần xem, đổi gram rồi đổi món, xóa mục cuối và khởi động lại. Không có bữa rỗng, dữ liệu đã lưu giữ đúng nguồn.

## F10

**Mục tiêu · BR11, BR17.** S16 cho đặt kcal/ngày, macro tùy chọn, ngày bắt đầu và tắt mục tiêu. Không yêu cầu thông tin cơ thể hay tự tính chỉ tiêu. Kiểm tra từng giá trị có nhập là số hữu hạn dương. Lỗi giữ cấu hình cũ. Không chia cho mục tiêu trống.

Lưu một cấu hình cho mỗi cặp hồ sơ và ngày hiệu lực. Chọn bản mới nhất không sau ngày xem, sau đó xét `enabled`. Nếu đã tắt thì ẩn tiến độ, không quay về bản cũ còn bật. Thử ba ngày trước, đúng và sau mốc tắt, rồi thêm mốc mới. Lịch sử vẫn dùng đúng cấu hình từng ngày.

## F14

**Thống kê P1 · BR10–BR12, BR18.** S19 chọn tuần, tháng hoặc khoảng ngày. Tách số ngày có ghi nhận, số ngày có dữ liệu cho từng chỉ số, tổng đã biết và số mục thiếu. Ghi mẫu số cạnh trung bình. Để khoảng trống trên biểu đồ ở ngày chưa ghi nhận và cung cấp mô tả chữ. Với tỷ lệ năng lượng macro, nêu số mục đủ cả ba chất được tính.

Thử ba ngày, ngày đầu có 440 kcal và một mục thiếu kcal, ngày hai chỉ có protein, ngày ba trống. Kết quả có hai ngày ghi nhận, một ngày có kcal, trung bình 440 kcal trên một ngày có số liệu và hai mục thiếu kcal. Kiểm tra riêng trường hợp toàn bộ macro bằng 0. Xem [quy tắc tổng hợp](../../cleanfood-system/references/nutrition.md).

## F18

**Xuất CSV P1 · BR08, BR11, BR15, BR18.** S22 chọn phạm vi ngày ăn, xem hồ sơ, số bữa và số mục trước khi tạo tệp. Nếu trống, mời đổi khoảng. Cho chọn lưu hoặc chia sẻ chủ động qua hệ điều hành. Hủy thì không gửi, lỗi `EXPORT_FAILED` cho thử lại.

Đọc snapshot trong khoảng đã chọn, có thể xuất mỗi món một dòng với ngày, giờ, loại bữa, tên, gram, kcal, macro (g), nguồn và phiên bản. Mã hóa UTF-8, ghi rõ đơn vị, để trống null và giữ 0. Dùng thư viện CSV cho dấu phẩy, dấu nháy và xuống dòng. Trung hòa tiền tố công thức trong trường văn bản người dùng nhập, kể cả sau khoảng trắng hoặc ký tự điều khiển, trước khi escape CSV. Chỉ biến đổi bản xuất.

Thử tệp có tiếng Việt, tên chứa dấu phẩy, ngoặc kép, ghi chú xuống dòng và chuỗi bắt đầu bằng `=`, `+`, `-`, `@`. Đọc lại bằng parser và ứng dụng bảng tính đích. Xác nhận văn bản hiển thị nguyên nghĩa, không thực thi công thức và không lẫn hồ sơ.
