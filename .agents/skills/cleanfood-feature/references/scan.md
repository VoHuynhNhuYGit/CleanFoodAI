# Quét, nhận diện, khẩu phần và lịch sử

README §5.1–5.3, §5.7, UC01 và UC05. Luồng chính S04 → S05 → S06 → S07 → S08 → S09. Đến S09 vẫn là bản nháp. Chỉ F07 mới lưu món.

## F01

**Chụp hoặc chọn ảnh · BR01, BR16.** S04 dùng khung ngắm lớn, hướng dẫn “Chụp rõ một món, đủ sáng”, nút chụp, chọn ảnh và đường sang nhập tay. Chỉ xin quyền lúc mở camera. Khi bị từ chối, giải thích, cho chọn ảnh qua hệ điều hành, mở cài đặt nếu phù hợp hoặc đi S10. Hủy picker trở về trạng thái trước đó.

S05 giữ đúng tỷ lệ ảnh, cho đổi nguồn, chụp lại, xoay nếu hỗ trợ và “Phân tích ảnh”. Kiểm tra khả năng giải mã, kích thước, dung lượng và hướng EXIF. Giảm kích thước an toàn theo cấu hình, thống nhất nơi xử lý hướng để tránh xoay hai lần. Chỉ phân tích ảnh hợp lệ khi đã bấm xác nhận. Ảnh hỏng báo `IMAGE_INVALID` cạnh vùng xem trước.

Khi chuyển nền, dừng và giải phóng camera theo plugin, kiểm tra lại quyền khi trở về. Dọn ảnh tạm do ứng dụng tạo khi không còn tác vụ sử dụng. Không xóa ảnh gốc của người dùng. Thử chụp, chọn ảnh dọc, từ chối quyền, camera bận, hủy và mở lại. Không tình huống nào tự tạo bữa.

## F02

**Nhận diện và xác nhận · BR01–BR03, BR20.** S06 hiện “Đang nhận diện món…” và cho quay lại. Dùng một `requestId` cho mỗi lần phân tích, so với yêu cầu đang hoạt động trước khi phát kết quả. Hủy hiệu lực yêu cầu cũ khi đổi ảnh hoặc rời luồng. Đợi native inference kết thúc trước khi đóng tài nguyên đang dùng.

S07 đặt ảnh đã quét bên trên tối đa ba lựa chọn có tên và điểm mô hình. Cho chọn một, tìm ngoài danh sách qua S10, chụp lại hoặc xác nhận. Nếu điểm thấp hay hai ứng viên gần nhau theo cấu hình đã kiểm chứng, nói “AI chưa phân biệt rõ. Bạn chọn món phù hợp nhé.” Khi chưa có ngưỡng, trình bày là gợi ý. Không suy ra khẩu phần hoặc độ chính xác kcal từ điểm.

Giữ `predictions` và `modelVersion` riêng với `confirmedFoodId`. Nếu lỗi model hoặc quá thời gian, cho thử lại hoặc đi S10, giữ đường nhập tay hoạt động. Nhãn không có food ID thì tìm món, không ghép tên gần giống. Thử ảnh A chậm, ảnh B nhanh và người dùng chọn món C. Kết quả A không thay B, dự đoán gốc của B còn nguyên, chỉ C đi sang S08.

## F03

**Ước lượng · BR04–BR08, BR18.** S08 hiển thị tên và dạng chế biến đã xác nhận, nguồn, giá trị trên 100 g và khẩu phần tham khảo nếu có. Đặt trường “Khối lượng ăn được (g)” trước kết quả. Khi thay gram hợp lệ, cập nhật kcal, protein, carbohydrate và chất béo. Hiển thị chữ “Ước tính”, đơn vị và cách tính. Khi đầu vào sai, ẩn hoặc đánh dấu kết quả cũ đã hết hiệu lực, chặn tiếp tục và báo cạnh trường.

Cho “Đổi món” và “Thêm vào nhật ký”. Nếu thiếu chất, dùng “—” kèm “Chưa có dữ liệu”, giải thích phần nào có thể tính. Cho bổ sung dữ liệu tự nhập, đổi món hoặc tiếp tục khi xác nhận rõ phần thiếu. Không bịa nguồn cho món chưa có tham chiếu. Biểu đồ chỉ hiện nếu đủ macro và năng lượng từ macro dương.

Chuyển tham chiếu cùng kết quả chưa làm tròn sang bản nháp F07. Kiểm tra 400 g → 200 g, null so với 0, đơn vị không đổi được, số âm và không hữu hạn. Xem [cách tính và tổng hợp](../../cleanfood-system/references/nutrition.md).

## F09

**Lịch sử · BR02, BR10, BR13, BR14, BR16.** Từ S17 vào S15, lọc ngày quét và mở chi tiết gồm thời điểm, ảnh nếu còn, điểm, gợi ý, lựa chọn cuối, trạng thái và phiên bản model. Khi trống, mời “Quét món”. Khi thiếu ảnh, hiện thông tin còn lưu. Nếu còn mục nhật ký liên quan thì cho mở đúng mục thuộc hồ sơ.

Chỉ lưu `scan_history` khi cho phép, tách tùy chọn giữ ảnh. Sửa lựa chọn không sửa dự đoán hay snapshot nhật ký. “Ghi nhận thêm” mở bản nháp mới, kiểm tra món còn khả dụng, xác nhận lại gram, thời gian và loại bữa. Chỉ thao tác mới có chủ đích mới cấp `operation_id` mới.

Thử một lần quét liên kết hai mục đã lưu. Xóa lần quét làm cả hai `scan_id` thành null, dọn ảnh hết tham chiếu, giữ nguyên hai mục và tổng. Chỉ mở lại lịch sử thì tổng không đổi.
