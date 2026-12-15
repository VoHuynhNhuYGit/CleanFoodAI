# Đồng bộ P1 khi được chọn

README §5.12, §13.3 và §15. Đây là thiết kế tùy chọn. Chỉ cấu hình dịch vụ thật khi yêu cầu công việc bao gồm bước đó. Thiết kế dựa trên SQLite làm nguồn đọc cho UI. Firebase Auth và Firestore là lựa chọn đề xuất.

## Sở hữu và phạm vi

- Định danh hồ sơ local bằng UUID, liên kết UID đã xác thực khi cần. Không dùng email làm khóa. Guest độc lập. Mặc định `sync_enabled` tắt. Chỉ chuyển dữ liệu Guest sau khi nêu rõ mục nào, sang hồ sơ nào và được đồng ý. Tránh ghi đè bản đích khi có trùng.
- Đường dẫn đề xuất dưới `users/{uid}` gồm meals, mealItems, customFoods, goals, favorites, settings/preferences, mutationReceipts và tombstones. Xác định nhóm dữ liệu được bật, quan hệ phụ thuộc của món tự tạo và bữa, ưu tiên snapshot đầy đủ. Không mặc định đồng bộ ảnh, lịch sử quét, phản hồi huấn luyện hay danh mục đóng gói.
- Dùng Security Rules kiểm tra UID, field, kiểu, ràng buộc và revision, kể cả khi client đổi đường dẫn. Không ghi mật khẩu, token hoặc secret vào DB, outbox hay log. Nếu có API bổ sung thì đặc tả xác thực, quyền, payload, giới hạn tần suất và lỗi trước khi coi là khả dụng.

## Trạng thái một thay đổi

1. Trong cùng transaction SQLite, cập nhật entity và chèn `sync_outbox` với mutation ID duy nhất, profile, loại và ID đối tượng, upsert/delete, payload, base revision, trạng thái pending, số lần thử và mã lỗi nếu có. Xóa tạo tombstone có phiên bản. UI báo đã lưu trên máy.
2. Worker xác minh hồ sơ và UID còn hoạt động, nhóm dữ liệu vẫn được phép, có mạng và phiên xác thực hợp lệ. Gửi theo phụ thuộc, tạo bữa trước mục, xóa theo thứ tự bảo toàn quan hệ. Khôi phục công việc dở sau restart. Chọn một cơ chế hàng đợi chủ đạo nếu SDK cũng có offline cache.
3. Giao dịch remote kiểm tra receipt của mutation ID trước khi áp dụng lại. Nếu đã có, trả kết quả trước. Nếu chưa, kiểm tra revision phía server, cập nhật dữ liệu liên quan và ghi receipt nguyên tử. Không quyết định bên thắng bằng đồng hồ điện thoại.
4. Thành công thì cập nhật revision và hoàn tất đúng mutation trong SQLite. Với lỗi tạm thời, giữ pending và thử lại có backoff cùng ID. Lỗi quyền hoặc validation cần xử lý nguyên nhân, không tự lặp. Khi revision khác, giữ cả hai phiên bản, chuyển conflict và hiển thị lựa chọn. Quyết định mới tạo thay đổi dựa trên revision phù hợp.
5. Kéo thay đổi về SQLite trong transaction, tôn trọng pending và tombstone. Không hồi sinh bản xóa bằng retry hay pull cũ. Chỉ dọn tombstone khi có căn cứ thiết bị liên quan đã nhận xóa hoặc có cơ chế đối soát. Sau commit mới làm mới UI.

Khi đăng xuất hoặc tắt đồng bộ, dừng xử lý đúng hồ sơ. Không tự xóa bản sao cloud. Đổi tài khoản thì tách cache, hàng đợi và listener. Xóa tài khoản cần xác nhận, xác thực lại nếu cần, xử lý tài liệu con theo lô có điểm tiếp tục, xác minh và hoàn tất Auth khi còn cơ chế dọn dữ liệu. Xóa tài liệu cha không đủ để xác nhận đã dọn hết.

Thử bằng dữ liệu tổng hợp trên môi trường kiểm thử được phép. Mô phỏng ngắt mạng sau ghi remote trước khi nhận phản hồi, hai thiết bị sửa cùng revision, xóa rồi gửi lại, đổi UID lúc pending và lỗi giữa xóa tài khoản. Kiểm tra TC28–TC31 bằng số bản ghi, trạng thái hàng đợi và nội dung từng hồ sơ.
