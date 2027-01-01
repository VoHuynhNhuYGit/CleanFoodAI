# Kiến trúc và hợp đồng dữ liệu

## Tổ chức mã nguồn

- `frontend/` chứa ứng dụng Flutter, bộ nhớ cục bộ, lớp tích hợp Firebase phía client và model đã đóng gói trong `assets/models/`.
- `database/` là gói phụ thuộc theo đường dẫn. Flutter đóng gói trực tiếp data và migrations khi build. Khi thay schema, thêm migration kế tiếp và cập nhật danh sách trong gói. Giữ các migration đã phát hành để nâng dữ liệu cũ.
- `backend/` chứa Functions và Firestore. Cấu hình [firebase.json](../firebase.json) tại gốc trỏ tới backend và đầu ra Web. Ứng dụng chỉ kết nối khi bật cấu hình Firebase.
- `ai/` chứa mã Python và đánh giá. Khi chuẩn bị model bằng [prepare_model.py](../ai/prepare_model.py), đích ghi là `frontend/assets/models/`. Không đưa bộ dữ liệu huấn luyện vào app.

## Quyết định áp dụng

Một ứng dụng Flutter, mã Dart chung. Thiết kế mới dùng mã màn hình trong [UI_DESIGN](../UI_DESIGN.md). README v2.0 vẫn là đặc tả nghiệp vụ. Tên gói Dart là `cleanfoodai`. Mã ứng dụng phát triển là `vn.cleanfood.cleanfoodai`, cần chốt lại trước phát hành.

- P0 tập trung vào Guest, nhận diện và xác nhận, dinh dưỡng, danh mục, nhật ký và dữ liệu riêng. Không phụ thuộc tài khoản hoặc bản sao cloud.
- P1 đã có các luồng bổ sung trong mã, cần nghiệm thu theo nền tảng. Firebase hoạt động khi được cấu hình riêng. Không sao lưu ảnh hoặc thu dữ liệu huấn luyện từ người dùng.
- P2 gồm nhận diện nhiều vùng, đo khẩu phần, mã vạch và cập nhật model từ xa. Các hạng mục này vẫn ngoài phiên bản hiện tại.

```mermaid
flowchart TD
 View[Flutter và GoRouter] --> VM[JournalModel qua Riverpod]
 View --> Scan[Scanner và RecognitionService]
 Scan --> Native[Mobile TFLite isolate]
 Scan --> Browser[Web MediaPipe chạy tại tab]
 VM --> Domain[Food, Nutrition, Meal, Summary, Period]
 VM --> Repo[JournalRepository]
 Repo --> Local[LocalJournal]
 Local --> DB[(SQLite mobile hoặc Wasm trên IndexedDB)]
 VM --> Sync[Cloud khi có tài khoản và bật sync]
 Sync --> DB
 Sync --> Auth[Firebase Auth]
 Sync --> Fn[Callable Functions]
 Fn --> FS[(Firestore)]
 FS -->|chỉ đọc theo UID| Sync
```

## ERD

```mermaid
erDiagram
 profiles ||--|| settings : has
 profiles ||--o{ foods : custom
 foods ||--|| nutrition_sources : source
 foods ||--|| food_nutrients : current
 profiles ||--o{ meals : owns
 meals ||--|{ meal_items : contains
 foods o|--o{ meal_items : references
 profiles ||--o{ scan_history : owns
 scan_history ||--o{ scan_predictions : ranks
 scan_history o|--o{ meal_items : optional
 profiles ||--o{ favorites : pins
 foods ||--o{ favorites : saved
 profiles ||--o{ daily_goals : sets
 profiles ||--o{ reminders : schedules
 profiles ||--o{ sync_outbox : sends
 profiles ||--o{ revisions : tracks
 profiles ||--o{ tombstones : deletes
 profiles ||--o{ mutation_receipts : retries
```

## Từ điển dữ liệu

DDL v1 ở [schema.sql](../database/data/schema.sql). [Gói cleanfood_database](../database/lib/cleanfood_database.dart) áp dụng [migration 002](../database/migrations/002.sql) để thêm bảng metadata và chỉ mục. [Migration 003](../database/migrations/003.sql) gỡ 57 món chung theo mã và nguồn USDA cũ. SQLite xóa liên kết yêu thích tương ứng và đặt khóa món trong bữa, lịch sử quét về null. Bữa cũ vẫn dùng snapshot để sửa khẩu phần. [Repository](../frontend/lib/data/repository.dart) gọi migrateJournal trong giao dịch mở SQLite. Thư viện mới bắt đầu trống.

| Bảng | Khóa và ý nghĩa |
| --- | --- |
| profiles | id UUID local, remote_uid duy nhất. Chuỗi rỗng đại diện Guest. Thông tin xác thực do Firebase Auth quản lý |
| settings | profile_id, JSON tên hiển thị, dark, intro, history, images, sync. Ảnh, lịch sử và sync mặc định tắt |
| foods | id FDC hoặc UUID tự nhập. owner_profile_id null cho danh mục chung. Tên tìm kiếm chuẩn hóa và thông tin chế biến |
| nutrition_sources, food_nutrients | Mỗi món một nguồn và bản hiện hành, lưu phương pháp, ID nguồn và phiên bản |
| meals | UUID, profile, loại bữa, UTC ms, offset phút, ngày ăn tại nơi ghi nhận, ghi chú, revision nội bộ và thời gian tạo/sửa |
| menus | [Migration 004](../database/migrations/004.sql) tạo khóa ghép profile_id và id. Snapshot gồm tên, ngày tùy chọn, loại bữa, món và gram. Ngày trống là mẫu dùng lại, ngày xác định là kế hoạch. Chỉ meals và meal_items tham gia tổng dinh dưỡng đã ăn |
| meal_items | ID, meal_id cascade, food_id và scan_id có thể null, operation_id duy nhất, gram dương, phương thức nhập, snapshot món và bốn kết quả |
| scan_history, scan_predictions | Thời điểm và phiên bản model, lựa chọn cuối và các hàng dự đoán theo hạng. Chỉ giữ thumbnail JPEG rộng 240 px trong DB khi được bật. Ảnh gốc không ghi vào DB |
| favorites, daily_goals, reminders | Khóa ghép profile với món, ngày hiệu lực hoặc loại bữa. targets null là mốc tắt. Giờ nhắc lưu số phút từ đầu ngày |
| sync_outbox | UUID mutation, một bản thay đổi đang chờ cho mỗi cặp profile và entity, payload null nếu xóa, revision cơ sở, trạng thái, số lần thử |
| mutation_receipts | Cặp hồ sơ và operation ID đã commit cục bộ, chống lặp khi lưu lại cùng yêu cầu |
| revisions, tombstones | Phiên bản remote theo cặp hồ sơ và entity, dấu xóa tránh nhận lại bản cũ |
| metadata | Phiên bản danh mục chung và mã các món bị ẩn |

Mảng dinh dưỡng theo thứ tự kcal, protein g, carbohydrate g, chất béo g. Mỗi phần tử có thể null hoặc hữu hạn không âm. Trên 100 g nhân gram ăn được và chia 100. Giá trị null tiếp tục là null. Tham chiếu và kết quả được giữ khi commit, đọc lịch sử từ snapshot. Tổng theo ngày ăn, chỉ lấy mục đã commit. Trung bình từng chất chỉ chia cho số ngày có dữ liệu chất đó. Cơ cấu 4/4/9 chỉ dùng mục đủ ba macro.

## Giao dịch và cloud

### Quản trị

- Tuyến `/admin` dùng chung Firebase Auth. UI đọc claim `admin`, các callable quản trị kiểm tra cả token và bản ghi Auth hiện tại. Chỉ CLI đặc quyền được cấp hoặc thu hồi vai trò. Khóa tài khoản tắt đăng nhập, thu hồi refresh token và lưu cờ `blocked` cho Firestore Rules và Functions. Hồ sơ đã tải về máy vẫn còn. Quyền quản trị không cho đọc trực tiếp nhật ký người khác.
- `adminUsers` duyệt Auth theo lô rồi trả tối đa 10 kết quả mỗi trang, phù hợp quy mô đồ án. Tìm theo tên trong Auth, email hoặc UID. Tên cá nhân lưu trong SQLite có thể khác tên trong Auth. `adminStats` dùng phép đếm Firestore. Chỉ bữa được ghi đồng bộ bằng phiên bản có `hasScan` và có mục `method=scan` mới được tính vào nhóm có ghi nhận quét. Không thu thập tổng lượt quét trên thiết bị.
- `adminPublishFood` ghi bản thay đổi có revision tại `public/catalog`. Client chỉ có quyền get tài liệu này. Khi có mạng ứng dụng áp dụng thay đổi trong giao dịch SQLite, lưu revision và dấu ẩn trong metadata. Giới hạn 700.000 byte cho phần thay đổi. Cần chuyển sang phân trang và có chỉ mục tìm kiếm trước khi mở rộng quy mô.
- `reportPrediction` ghi hoặc rút một phản hồi tại `users/{uid}/aiReports/latest` sau xác nhận riêng. Dữ liệu gồm nhãn đầu, tên sửa, phiên bản model và giờ nhận. Không tự gửi lịch sử. `adminReports` trả các trường đó, bỏ UID. Xóa tài khoản cũng dọn phản hồi.

### Nhật ký

- Lưu mới, sửa và xóa món dùng giao dịch SQLite. Khi sửa, kiểm tra revision bữa và chủ sở hữu trước khi thay tập mục. Lỗi rollback, yêu cầu lưu có receipt. Xóa món cuối xóa cả bữa. Xóa scan chỉ gỡ liên kết. Đổi tài khoản mở hồ sơ riêng, dữ liệu Guest vẫn nằm ở Guest.
- Firebase Auth phát thay đổi UID để mở lại đúng hồ sơ, đóng biểu mẫu đang mở và bỏ qua kết quả tải muộn của phiên cũ. Hồ sơ khách dùng UID rỗng. Ứng dụng không tự gộp dữ liệu khách.
- Cloud lưu theo `users/{uid}`. Mỗi tài liệu `meals/{id}` nhúng các mục và snapshot để thay đổi một bữa nguyên tử. Không ghi scan ID. `menus/{id}` lưu riêng thực đơn và kế hoạch. Các nhóm còn lại là customFoods, favorites, goals và settings/preferences. Client mới gửi thêm UID dự kiến trong trường `owner` để Functions từ chối ghi nếu phiên đã thay đổi. UID đã xác thực quyết định đường dẫn.
- Client chỉ đọc theo UID. Firestore Rules chặn mọi ghi trực tiếp. Callable `mutate` lấy UID từ phiên xác thực, kiểm tra trường và kiểu ở `validate.js`. Dữ liệu gồm id UUID, key dạng nhóm_id, base là revision đã biết và value là dữ liệu hoặc null. Cùng mutation ID và nội dung trả revision cũ. Khác base trả conflict. Xóa ghi tombstone. Giới hạn 120 thay đổi mới mỗi phút theo tài khoản. Receipt và cập nhật cùng giao dịch.
- Outbox lưu cả khi offline nếu bật đồng bộ. Thử lại tối đa 5 lần tự động theo backoff, có nút đồng bộ lại. Thay đổi có xung đột cần chọn bản máy hoặc cloud. Hiện client đọc toàn bộ từng nhóm khi đồng bộ, phù hợp dữ liệu đồ án nhỏ. Cần phân trang, giới hạn tải, quản lý thời hạn receipt và đo chi phí trước triển khai lớn.
- Callable `eraseAccount` yêu cầu xác thực gần đây, khóa ghi, xóa đệ quy các collection, kiểm tra phần còn lại, xóa Auth rồi tài liệu gốc. Sau thành công client dọn hồ sơ trên máy hiện tại. Máy khác có thể còn bản cục bộ. Tắt đồng bộ không xóa bản sao đã tải lên.
- Không có REST API riêng. Model được tải từ bộ tài nguyên ứng dụng. Không chuyển ảnh sang endpoint suy luận.
