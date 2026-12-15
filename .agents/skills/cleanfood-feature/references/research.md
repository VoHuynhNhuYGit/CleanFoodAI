# Nghiên cứu P2

README §5.13, §11, §24. Các vị trí UI và ca thử dưới đây là đề xuất. Giữ luồng P0 khả dụng khi thiếu dữ liệu, thiết bị hoặc thử nghiệm không đạt. Khi báo cáo, tách giả thuyết, phép đo, kết quả quan sát và giới hạn.

## F22

**Nhiều món trong ảnh.** Đề xuất chế độ riêng tại S05. S07 đánh số từng vùng trên ảnh và trong danh sách tương ứng. Cho sửa, bỏ vùng trùng, thêm món bị bỏ sót và xác nhận từng món trước khi nhập gram ở S08. Tạo các mục độc lập trong cùng bữa, không cộng các ứng viên Top-k như các món khác nhau.

Cần dữ liệu bounding box hoặc mask có quyền dùng, model detection hoặc segmentation, ánh xạ tọa độ sau crop/resize về ảnh gốc. Đo độ chính xác phát hiện theo vùng và lớp, ví dụ mAP với ngưỡng IoU được công bố, bỏ sót, trùng và độ trễ thiết bị. Thử nhiều món chồng lấp, hai phần cùng loại và ảnh không có món. Nếu không ổn, quay về thêm từng món P0.

## F23

**Khẩu phần từ ảnh.** Hướng dẫn cách đặt vật chuẩn, chụp nhiều góc hoặc dùng cảm biến phù hợp ở S05. S08 hiển thị phương pháp, bất định và ô gram chỉnh được. Khi thiếu chuẩn hoặc điều kiện đo, chuyển nhập gram. Chỉ tính sau xác nhận.

Tách bước ước lượng kích thước, thể tích và quy đổi khối lượng với giả định theo món. Không lấy điểm phân loại làm trọng lượng. Đối chiếu cân thực tế phần ăn được, báo sai số tuyệt đối theo gram, sai số theo nhóm món, tỷ lệ không thể ước lượng và điều kiện thử. Thử mất vật chuẩn, góc nghiêng và trường hợp người dùng sửa giá trị trước lưu.

## F24

**Mã vạch.** Cho đổi từ chụp món sang quét mã tại S04. S11 hiện sản phẩm, quy cách, nguồn, ngày hoặc phiên bản dữ liệu, cơ sở đơn vị và khẩu phần. Cho người dùng đối chiếu nhãn rồi chuyển S08. Không có mã, mất mạng khi cần tra cứu hoặc sai sản phẩm thì cho nhập nhãn thủ công.

Giữ mã dạng chuỗi để bảo toàn số 0 đầu. Kiểm tra giấy phép kho sản phẩm. Phân biệt trên 100 g, trên phần có gram, trên 100 ml và toàn gói. Không tự coi ml bằng g. Kiểm tra mã lặp trong khung hình, mã không tồn tại, một gói nhiều phần và dữ liệu thiếu hệ số quy đổi. Đo tỷ lệ tìm đúng sản phẩm và sai lệch so với nhãn thật.

## F25

**Cập nhật danh mục và AI · BR08, BR20.** Đề xuất S17 cho xem phiên bản hiện dùng và trạng thái lần cập nhật, S01 có thể kiểm tra tính tương thích bản cài. Khi cập nhật thất bại, nêu bản nào còn hoạt động và giữ đường dùng offline. Không ép tải mạng khi mở app.

Quản lý manifest gồm model, checksum, metadata, thứ tự nhãn, mapping food ID, phiên bản danh mục, nguồn và schema hỗ trợ. Chuẩn bị bản mới riêng, kiểm tra đồng bộ cả bộ, chạy parity, đánh giá hồi quy trên tập cố định, kiểm tra nhập seed và snapshot cũ trước khi kích hoạt. Có phương án quay lại bản tương thích trước nếu gián đoạn.

Thử checksum sai, đảo nhãn nhưng số lớp giữ nguyên, ngắt giữa cập nhật và mở lại khi offline. Xác minh model và mapping cùng phiên bản, giá trị cũ vẫn đọc được, chỉ lần chọn món mới dùng nguồn mới.
