# Tra cứu và nhập món

README §5.5, §5.11, §12–14, UC02 và UC08. Cả ba đường vào đều dùng lại S08 → S09 thay vì xây thêm phép tính hoặc cơ chế ghi nhật ký.

## F05

**Thư viện · BR05–BR07, BR15.** S10 có ô tìm theo tên hoặc tên khác, xóa truy vấn, kết quả và nút tạo món. Giữ từ khóa khi quay lại. Phân biệt đang tìm, không có kết quả và không đọc được danh mục. Khi trống gợi ý chỉnh từ khóa hoặc mở S12.

Chuẩn hóa truy vấn và chỉ mục cùng cách, gồm chữ hoa/thường, dấu tiếng Việt, Đ/đ và khoảng trắng. Giữ tên gốc để hiển thị. Tìm trên danh mục chung đang hoạt động và món của hồ sơ hiện tại. Thiết kế nơi lưu tên thay thế nếu schema chưa có. Có thể ưu tiên khớp toàn bộ rồi đến tiền tố. Loại kết quả đến trễ của truy vấn trước.

S11 hiển thị tên, cách chế biến, mô tả, ảnh có quyền nếu có, dinh dưỡng trên 100 g, nguồn và khẩu phần gợi ý. “Chọn món” chuyển food ID sang S08, hoặc trả về luồng sửa nhãn đang mở. Thử “Đậu hũ” và “dau hu”, trùng tên khác dạng chế biến và món riêng của hồ sơ khác. Không cần camera hay model.

## F06

**Nhập thủ công · BR04–BR09.** Từ “Thêm thủ công” mở S10. Nếu đã có món thì chọn qua S11. Nếu chưa có, S12 yêu cầu tên sau khi bỏ khoảng trắng và cho nhập kcal, protein, carbohydrate, chất béo **trên 100 g**. Chỉ rõ đơn vị từng ô và “Để trống nếu chưa biết”. Cho lưu món hoặc hủy. Lưu danh mục chưa làm đổi nhật ký.

Lưu `owner_profile_id`, ID ổn định, tên tìm kiếm và nguồn `user_entered`. Chấp nhận số 0 đã biết, từ chối âm, NaN, vô cực và chuỗi sai định dạng. Quay về S08 để nhập gram và xác nhận phần thiếu. S09 chọn ngày, giờ và bữa, ghi phương thức `manual` cho món nhập tay hoặc `library` cho luồng chọn thư viện tương ứng.

Thử chỉ nhập tên và kcal. Các macro còn thiếu ở S08, S13 và CSV nếu có. Sau khi sửa hoặc ẩn món tự tạo, bữa đã lưu vẫn hiện tên và số cũ. Nếu chưa đủ nguồn tính, cho lưu phần thiếu sau xác nhận theo UC01 A4.

## F15

**Yêu thích P1 · BR07, BR13, BR15.** S11 có nút đổi trạng thái kèm nhãn đọc được. S20 liệt kê món và gram thường dùng, có lối đến S10 nếu trống. Khi chọn, điền trước khẩu phần để người dùng chỉnh và xác nhận. Không lưu bữa khi chỉ đánh dấu sao.

Dùng khóa `(profile_id, food_id)`, kiểm tra quyền sở hữu và gram gợi ý hữu hạn dương nếu có. Nếu món bị ẩn, nêu rõ lý do không chọn được và cho bỏ yêu thích. Thử bật hai lần, đổi hồ sơ, ẩn món rồi bỏ yêu thích. Nhật ký và danh mục gốc giữ nguyên.
