# Làm việc với CleanFoodAI

Thư mục làm việc cho Flutter là `frontend/`. Các đường dẫn `lib/`, `test/`, `assets/models/` trong skill tính từ đó. Mã Python ở `ai/`, schema, migration và danh mục ở `database/`. Firebase Functions và Firestore ở `backend/`. Chạy Firebase CLI từ gốc có `firebase.json`. Ưu tiên cấu trúc này khi đọc cây thư mục dự kiến trong đặc tả gốc.

Bản Flutter hiện hành dùng [UI_DESIGN.md](UI_DESIGN.md) cho S01–S25 và [kiến trúc](docs/ARCHITECTURE.md) cho hợp đồng dữ liệu. Số màn hình trong các skill gốc thuộc README v2.0. Tra theo chức năng và dùng bảng mới trước khi sửa giao diện. Xem [báo cáo](docs/TEST_REPORT.md) để biết phạm vi đã kiểm tra.

Trong các skill, mọi tham chiếu “README §…” hoặc “README v2.0” trỏ tới [đặc tả gốc](docs/SPECIFICATION.md). Các mục §1–25 giữ nguyên số thứ tự.

Đọc [README.md](README.md) theo phần liên quan và kiểm tra các tệp thật trước khi thiết kế, sửa code hay nhận xét tiến độ. Dùng bảng sau để chọn hướng dẫn trong dự án. Nếu công cụ không tự nhận skill, mở trực tiếp tệp được liên kết.

| Khi cần | Mở |
| --- | --- |
| Tra chức năng theo tên, F01–F25, luồng người dùng, phạm vi và điều kiện nghiệm thu | [$cleanfood-feature](.agents/skills/cleanfood-feature/SKILL.md) |
| Vẽ luồng màn hình, thiết kế hoặc viết widget Flutter S01–S25 | [$cleanfood-ui](.agents/skills/cleanfood-ui/SKILL.md) |
| Thiết kế module, state, hợp đồng, công thức, SQLite, quyền riêng tư hoặc đồng bộ | [$cleanfood-system](.agents/skills/cleanfood-system/SKILL.md) |
| Chuẩn bị dataset, kiểm tra model và tích hợp nhận diện trên thiết bị | [$cleanfood-ml](.agents/skills/cleanfood-ml/SKILL.md) |
| Viết test, đánh giá hồi quy, nghiệm thu Android, demo hoặc bàn giao | [$cleanfood-qa](.agents/skills/cleanfood-qa/SKILL.md) |

Với yêu cầu liên quan cả giao diện và hệ thống, tra dòng chức năng rồi đọc phần UI và hệ thống tương ứng. Ví dụ với “sửa khối lượng món đã lưu”, tra F08, xem S16–S17 và quy tắc snapshot, sau đó kiểm tra ảnh hưởng lên tổng ngày F04. Giữ công việc trong phạm vi người dùng yêu cầu.

- README v2.0 §25.2 chốt CleanFoodAI, Flutter/Dart và F01–F03. P0 theo kế hoạch gồm F01–F12. P1 chọn từng phần, P2 cần đánh giá riêng. Tách quyết định mới, giả định thiết kế và kết quả đã kiểm chứng. Khi đặc tả thay đổi, đối chiếu lại các mã liên quan thay vì dùng bảng tra cũ một cách máy móc.
- Mặc định thiết kế mobile tiếng Việt, ưu tiên Android. Guest dùng P0 ngay cả khi mất mạng. AI gợi ý một món, người dùng xác nhận món và khẩu phần, chỉ lần lưu thành công mới đổi tổng ngày.
- Với yêu cầu thiết kế, bàn giao bản thiết kế và ca kiểm tra có kết quả mong đợi. Với yêu cầu lập trình, dùng cấu trúc hiện có nếu có, ghi rõ kiểm tra đã chạy và phần chưa xác minh. Các ví dụ trong README không chứng minh đã có ứng dụng, dataset, model, số đo hay dịch vụ.

## Ví dụ giao việc

- `$cleanfood-ui Thiết kế S10 khi hai món có điểm gần nhau. Viết nội dung tiếng Việt và mô tả cách chọn món khác.`
- `$cleanfood-feature $cleanfood-system Thiết kế F07 từ S15 tới SQLite. Mô tả trường hợp mất phản hồi sau khi đã lưu.`
- `$cleanfood-ml Kiểm tra các điều kiện cần để đưa model F02 vào Flutter.`
- `$cleanfood-qa Lập kịch bản thử F09 và F12 khi xóa ảnh đã liên kết với nhật ký.`
