# SQLite, hồ sơ và dữ liệu cục bộ

Đọc README §13 và §14. Mẫu DDL §13.4 thiếu các bảng phụ thuộc. Đối chiếu data dictionary với schema hiện có, xác định khóa, hành động khi xóa, migration và dữ liệu cũ trước khi viết SQL.

## Mở DB và nhập danh mục

- Bật foreign keys trên từng kết nối trước transaction. Dùng schema version, `onCreate` và `onUpgrade`, rollback khi lỗi. Không xóa DB để chữa lỗi nâng cấp. Tạo Guest UUID và settings mặc định một lần. Mỗi tài khoản có hồ sơ riêng.
- Kiểm tra `assets/data/nutrition.json` và `catalog_metadata.json`. Chặn thiếu ID, mapping sai, số không hợp lệ, nguồn hoặc phiên bản không rõ. Dữ liệu minh họa §14.1 chỉ dùng trong test.
- Import nguồn, món và phiên bản dinh dưỡng trong cùng giao dịch, theo ID và phiên bản để chạy lại không tạo trùng. Duy trì một `is_current` trên mỗi món có tham chiếu hiện hành, bằng unique index có điều kiện khi được hỗ trợ hoặc cơ chế tương đương. Chỉ chuyển bản hiện hành khi dữ liệu mới hợp lệ. Sau import, UI đọc SQLite.
- Bảng `foods` có `owner_profile_id` null cho danh mục chung, còn món riêng phải khớp hồ sơ. Tìm món mới lọc `is_active`. Không xóa snapshot khi ẩn món. Với truy vấn cá nhân, dùng tham số và lọc hồ sơ ở cả đọc, sửa, xóa, tổng hợp và xuất. Không tin mỗi ID do UI gửi.

## Lưu một mục F07

Bốn loại bữa là `breakfast`, `lunch`, `dinner`, `snack`. Không đặt unique cho ngày và loại bữa. `eaten_at_ms` lưu UTC, `local_date` dạng `YYYY-MM-DD` theo giờ người dùng xác nhận và `tz_offset_min` tại lúc ăn. Sửa giờ tính lại cả ba trường. Ví dụ 00 giờ 15 ngày 02/05 ở UTC+7 thuộc ngày 02/05 dù UTC là ngày 01/05.

1. Xác thực draft, hồ sơ, món, gram và thời gian trước khi gửi. Cấp `operation_id` ổn định cho một thao tác thêm mục. Giữ lại khi thử lại kể cả khi mất phản hồi.
2. Trong transaction, tìm `meal_items.operation_id` duy nhất trước khi tạo bữa. Nếu có, kiểm tra chủ sở hữu qua `meals` và cùng ý định lưu, trả ID đã có cho retry hợp lệ. Không trả dữ liệu của hồ sơ khác. Không dùng cùng mã cho một hành động mới.
3. Kiểm tra bữa đích thuộc hồ sơ, món chung hoặc thuộc hồ sơ và scan tùy chọn cùng hồ sơ. FK đơn lẻ không kiểm tra quan hệ sở hữu xuyên bảng. Nếu chưa có bữa đích, tạo `meals`, rồi chèn `meal_items` với khóa duy nhất. Không dùng REPLACE để che lỗi trùng.
4. Lưu `food_name_snapshot`, `weight_g`, bốn giá trị trên 100 g, bốn kết quả chưa làm tròn, `source_snapshot_json` có nguồn, method, phiên bản dữ liệu, ghi chú và trạng thái thiếu nếu cần. Giữ null. Ghi `input_method` thuộc scan, library hoặc manual và mốc audit. Nếu sync được bật và thuộc phạm vi, ghi outbox cùng giao dịch.
5. Commit rồi mới phát ID và làm mới provider. Nếu tranh chấp unique, rollback toàn bộ lần ghi thua trước khi đọc lại mục đã commit theo cùng mã và chủ sở hữu. Lỗi giữa chừng không được để bữa mồ côi. Giữ draft và trả lỗi có kiểu khi chưa xác nhận kết quả.

## F08

**Sửa bữa và món cùng lúc.** Nếu người dùng đổi gram của một mục và chuyển thời gian cả bữa, đề xuất một use case nhận ID hồ sơ, bữa, mục, thay đổi mong muốn và phiên bản gốc của cả hai bản ghi. Mở một transaction, xác minh quyền và quan hệ giữa các ID, kiểm tra phiên bản, tính lại từ snapshot rồi ghi cả mục và bữa. Các món khác cùng bữa đổi ngày theo bữa, giữ nguyên khẩu phần. Nếu một bước thất bại, rollback tất cả. Không ghép hai thao tác commit độc lập.

**Đề xuất xử lý khi chưa biết lần sửa đã commit hay chưa.** Đọc lại mục và bữa trong đúng hồ sơ. Nếu trạng thái đã khớp đầy đủ với thay đổi mong muốn, làm mới UI một lần mà không ghi lại. Nếu vẫn là phiên bản gốc, thử lại bằng phép gán giá trị đích, kiểm tra lại phiên bản trong transaction. Nếu đã bị xóa hoặc có sửa đổi khác, giữ bản nháp và cho tải lại hoặc đối chiếu. Không tự ghi đè. Có thể dùng bộ đếm phiên bản cục bộ và biên nhận riêng cho lần sửa khi cần chống lặp tác dụng phụ. Đây là phần mở rộng hợp đồng §14.3, không tái sử dụng `operation_id` của lần tạo mục F07.

**Ca bổ sung.** Thử sửa 400 g thành 200 g và đổi ngày ăn qua nửa đêm. Giả lập lỗi trước commit, sau commit nhưng mất phản hồi và trường hợp một lần sửa khác xen vào. Kiểm tra hai ngày, số mục, giá trị null và thông báo thành công. Chỉ mục được chọn thay đổi khối lượng.

## Tổng hợp và xóa

- Sửa gram đọc tham chiếu snapshot. Đổi món mới thay nguồn sau xác nhận. Xóa bữa cascade các mục. Xóa hoặc chuyển mục cuối dọn bữa rỗng trong transaction. Nếu đã bật sync, ghi cả thay đổi của bữa liên quan.
- Lập chỉ mục `meals(profile_id, local_date)` và `meal_items(meal_id)`. JOIN từ bữa tới mục, nhóm ngày, dùng SUM và đếm null độc lập theo chất như §13.5. COUNT mục khác COUNT DISTINCT bữa. Không thêm ngày trống bằng giá trị 0. Khi sửa ngày, cập nhật cả hai khoảng bị ảnh hưởng.
- `scan_history` giữ `predictions_json`, lựa chọn và tên đã xác nhận, model version, trạng thái, thời điểm và đường dẫn ảnh tương đối nếu cho phép. Xóa scan đặt `meal_items.scan_id` về null. Xóa món tham chiếu giữ snapshot. Không lấy tổng từ scan.
- Lưu tệp trong thư mục riêng của ứng dụng. Khi xóa, xác định tệp và tham chiếu còn lại trong phạm vi hồ sơ. Ghi nhận việc cần dọn để có thể thử lại nếu ứng dụng dừng giữa chừng. Sau commit, chỉ xóa tệp riêng hết tham chiếu, báo phần chưa xử lý nếu I/O thất bại. Không coi rollback SQLite là khôi phục được tệp đã xóa. Xóa hồ sơ giữ seed chung.

Kiểm tra với DB tạm cho từng ca. Nâng schema cũ có dữ liệu, import seed hai lần, thử lỗi giữa giao dịch, kiểm tra `PRAGMA foreign_key_check`, thử hai hồ sơ, mở lại DB và so sánh snapshot, số bữa, tổng và tệp liên quan. Xem TC14–TC24, TC32, TC34.
