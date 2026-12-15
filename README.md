# CleanFoodAI

## Chạy bản phát triển 1.0.0+1 · 15/12/2026

CleanFoodAI đã có mã Flutter cho Android, iOS và Web. Android debug và Web đã build trên Windows. Chưa build iOS. Bản thử mặc định mở thẳng chế độ khách, dùng dữ liệu cục bộ. Đăng nhập và đồng bộ cần cấu hình Firebase riêng.

```powershell
if (Test-Path .tooling/flutter/bin/flutter.bat) { $env:Path = "$PWD\.tooling\flutter\bin;$env:Path" }
Set-Location frontend
flutter pub get
flutter run -d chrome
```

### Cấu trúc mã nguồn

| Thư mục | Phạm vi | Điểm bắt đầu |
| --- | --- | --- |
| [frontend](frontend/) | Flutter Android, iOS, Web, nghiệp vụ phía máy và suy luận cục bộ | [lib/main.dart](frontend/lib/main.dart) và [pubspec.yaml](frontend/pubspec.yaml) |
| [backend](backend/) | Cloud Functions Node.js, quy tắc và chỉ mục Firestore | [functions/index.js](backend/functions/index.js) và [firestore.rules](backend/firestore.rules) |
| [ai](ai/) | Chuẩn bị model, huấn luyện và đánh giá bằng Python | [training/train.py](ai/training/train.py) |
| [database](database/) | Gói Flutter nội bộ chứa schema SQLite, migration, dữ liệu và công cụ tạo danh mục | [schema.sql](database/data/schema.sql) và [migration v2](database/migrations/002.sql) |
| [docs](docs/) | Sơ đồ, kiểm thử và kế hoạch | [Kiến trúc](docs/ARCHITECTURE.md) |

Chạy lệnh Flutter từ `frontend/`. Giữ `database/` cạnh `frontend/` khi sao chép dự án. Firebase CLI chạy tại gốc, nơi [firebase.json](firebase.json) kết nối Hosting với `frontend/build/web` và Functions với `backend/functions`. Bản Guest hoạt động độc lập với backend.

**Thử nhanh** · Vào Thêm món, tìm “pho thit”, chọn Phở thịt, đổi sang 200 g và lưu. Mở Nhật ký rồi Thống kê để kiểm tra kết quả 154 kcal theo bản ghi tham chiếu. Với ảnh, vào Quét món, chọn ảnh, kiểm tra gợi ý, chọn lại món nếu cần và nhập khối lượng trước khi lưu. Bật lưu lịch sử trong Cá nhân nếu muốn xem lại.

| Tài liệu | Nội dung |
| --- | --- |
| [SETUP](SETUP.md) · [DEPLOYMENT](DEPLOYMENT.md) | Cài SDK, chạy Guest và Firebase Emulator, kiểm thử, đóng gói |
| [UI_DESIGN](UI_DESIGN.md) | Hệ thống thiết kế và luồng S01–S25 hiện tại |
| [Kiến trúc và ERD](docs/ARCHITECTURE.md) | Sơ đồ, DDL, migration, hợp đồng dữ liệu và đồng bộ |
| [Đánh giá model](ai/reports/EVALUATION.md) | Nguồn model, giới hạn, nguồn dinh dưỡng và cách chạy huấn luyện |
| [Kiểm thử](docs/TEST_REPORT.md) · [P0, P1, P2](docs/BACKLOG.md) | Bằng chứng đã chạy và các mục cần nghiệm thu |
| [CHANGELOG](CHANGELOG.md) · [Hướng dẫn AI](AGENTS.md) | Thay đổi và bộ 5 skill trong .agents/skills |

Model Google AIY có sẵn chạy trên thiết bị. Danh mục có 57 bản ghi tham chiếu USDA và cho phép thêm món riêng. Chưa có kết quả đánh giá trên tập món Việt. Không suy ra khối lượng từ ảnh. Gợi ý cần người dùng xác nhận.

## Đặc tả gốc v2.0

Phần từ đây giữ lại yêu cầu và kế hoạch ban đầu. Khi đối chiếu triển khai thực tế, xem tài liệu ở bảng trên. Các số màn hình cũ có thể khác bản thiết kế hiện hành. Các chỉ tiêu trong đặc tả là mục tiêu cần kiểm chứng.

> **Scan Food. Know Your Nutrition.**
>
> Ứng dụng di động nhận diện món ăn, ước lượng dinh dưỡng và quản lý nhật ký ăn uống cá nhân bằng trí tuệ nhân tạo.

| Thông tin | Nội dung |
| --- | --- |
| Tên dự án | **CleanFoodAI** |
| Tên package Dart | `cleanfoodai` |
| Môn học | Lập trình trên thiết bị di động |
| Loại sản phẩm | Mobile AI – Food Recognition & Nutrition Tracker |
| Nền tảng | Android (ưu tiên); iOS (mở rộng và kiểm thử riêng) |
| Công nghệ chính | Flutter · Dart · TensorFlow Lite · SQLite |
| Kiến trúc | MVVM + Repository Pattern + Local-first |
| Ngôn ngữ giao diện | Tiếng Việt; tiếng Anh là tùy chọn mở rộng |
| Phiên bản tài liệu | 2.0 – Đặc tả thiết kế và kế hoạch triển khai |
| Trạng thái | Đề xuất phát triển; chưa xác nhận mã nguồn, model, dataset hoặc bản phát hành đã hoàn thành |

> **Cách đọc tài liệu:** README này vừa giới thiệu sản phẩm, vừa làm đặc tả yêu cầu và hướng dẫn triển khai dự án. Mọi tính năng, ngưỡng đánh giá, mốc thời gian, cấu trúc thư mục và công nghệ bổ sung dưới đây là thiết kế dự kiến, trừ ba chức năng cốt lõi và yêu cầu Flutter/Dart đã được xác định. Không đánh dấu hoàn thành khi chưa có mã nguồn và kiểm thử tương ứng.

## Mục lục

- [1. Tổng quan dự án](#1-tổng-quan-dự-án)
- [2. Mục tiêu và phạm vi](#2-mục-tiêu-và-phạm-vi)
- [3. Đối tượng và tác nhân](#3-đối-tượng-và-tác-nhân)
- [4. Danh sách yêu cầu chức năng](#4-danh-sách-yêu-cầu-chức-năng)
- [5. Đặc tả chi tiết chức năng](#5-đặc-tả-chi-tiết-chức-năng)
- [6. Use case và luồng nghiệp vụ](#6-use-case-và-luồng-nghiệp-vụ)
- [7. Quy tắc nghiệp vụ](#7-quy-tắc-nghiệp-vụ)
- [8. Thiết kế giao diện và trải nghiệm](#8-thiết-kế-giao-diện-và-trải-nghiệm)
- [9. Công nghệ sử dụng](#9-công-nghệ-sử-dụng)
- [10. Kiến trúc hệ thống](#10-kiến-trúc-hệ-thống)
- [11. Thiết kế AI nhận diện món ăn](#11-thiết-kế-ai-nhận-diện-món-ăn)
- [12. Ước lượng thành phần dinh dưỡng](#12-ước-lượng-thành-phần-dinh-dưỡng)
- [13. Thiết kế cơ sở dữ liệu](#13-thiết-kế-cơ-sở-dữ-liệu)
- [14. Hợp đồng dữ liệu và dịch vụ](#14-hợp-đồng-dữ-liệu-và-dịch-vụ)
- [15. Offline, tài khoản và đồng bộ](#15-offline-tài-khoản-và-đồng-bộ)
- [16. Yêu cầu phi chức năng](#16-yêu-cầu-phi-chức-năng)
- [17. Cấu trúc thư mục](#17-cấu-trúc-thư-mục)
- [18. Cài đặt và cấu hình](#18-cài-đặt-và-cấu-hình)
- [19. Kiểm thử và nghiệm thu](#19-kiểm-thử-và-nghiệm-thu)
- [20. Kế hoạch phát triển và quản lý dự án](#20-kế-hoạch-phát-triển-và-quản-lý-dự-án)
- [21. Rủi ro và phương án xử lý](#21-rủi-ro-và-phương-án-xử-lý)
- [22. Bàn giao và phát hành](#22-bàn-giao-và-phát-hành)
- [23. Hướng dẫn sử dụng và demo](#23-hướng-dẫn-sử-dụng-và-demo)
- [24. Giới hạn và hướng phát triển](#24-giới-hạn-và-hướng-phát-triển)
- [25. Checklist và tài liệu tham khảo](#25-checklist-và-tài-liệu-tham-khảo)

---

## 1. Tổng quan dự án

### 1.1. Bối cảnh và vấn đề

Việc theo dõi thành phần dinh dưỡng của bữa ăn thường đòi hỏi người dùng biết tên món, tra cứu thực phẩm và nhập từng thông số thủ công. Đối với món ăn Việt Nam, công thức chế biến, nguyên liệu, nước dùng, nước sốt và khẩu phần rất đa dạng; tên gọi món ăn không đủ để xác định chính xác lượng dinh dưỡng của mọi phần ăn.

Những vấn đề dự án hướng tới giải quyết:

- Người dùng mất thời gian tìm kiếm thông tin món ăn và nhập lại dữ liệu bữa ăn mỗi ngày.
- Người dùng có thể không biết tên món hoặc khó chọn đúng loại thực phẩm trong danh mục.
- Kết quả nhận diện tự động có thể sai và dữ liệu dinh dưỡng của món ăn hỗn hợp có thể thiếu hoặc không đồng nhất.
- Khi chỉ có một lần phân tích ảnh mà không lưu nhật ký, người dùng khó theo dõi xu hướng ăn uống lâu dài.
- Các tính năng cần Internet liên tục gây bất tiện khi ăn ở nơi kết nối yếu.

### 1.2. Giải pháp đề xuất

**CleanFoodAI** là ứng dụng di động sử dụng Computer Vision để phân loại ảnh món ăn. Người dùng chụp ảnh hoặc chọn ảnh, nhận các gợi ý tên món, xác nhận kết quả, nhập hoặc chọn khẩu phần tham khảo và xem thành phần dinh dưỡng ước tính.

Ứng dụng liên kết kết quả với thư viện món ăn, nhật ký theo ngày, thống kê, mục tiêu tự thiết lập và món yêu thích. Các chức năng chính được thiết kế hoạt động cục bộ trên điện thoại. Người dùng có thể sử dụng mà không phải đăng ký tài khoản; đăng nhập, sao lưu và đồng bộ là tính năng bổ sung của phiên bản hoàn thiện.

### 1.3. Giá trị của sản phẩm

| Giá trị | Biểu hiện cụ thể |
| --- | --- |
| Tiết kiệm thao tác | AI gợi ý tên món thay vì buộc người dùng tìm từ đầu. |
| Có khả năng hiệu chỉnh | Người dùng luôn có thể sửa tên món và khẩu phần. |
| Minh bạch | Hiển thị nguồn dinh dưỡng, đơn vị, giả định và giới hạn ước lượng. |
| Sử dụng hằng ngày | Nhật ký, thư viện, dashboard, thống kê, món yêu thích và nhắc nhở. |
| Riêng tư và linh hoạt | Xử lý ảnh tại thiết bị; lưu dữ liệu cục bộ và chỉ đồng bộ khi có lựa chọn rõ ràng. |
| Phù hợp đồ án | Thể hiện camera, lifecycle, state management, điều hướng, CRUD, lưu trữ, AI inference, biểu đồ và kiểm thử mobile. |

### 1.4. Luồng giá trị chính

```mermaid
flowchart LR
    A[Chup hoac chon anh] --> B[AI goi y ten mon]
    B --> C[Xac nhan mon va khau phan]
    C --> D[Uoc luong dinh duong]
    D --> E[Luu bua an]
    E --> F[Dashboard va thong ke]
    F --> A
```

### 1.5. Định vị và nguyên tắc sản phẩm

CleanFoodAI là công cụ **hỗ trợ ghi nhận và tìm hiểu dinh dưỡng**, không phải thiết bị đo calo, ứng dụng chẩn đoán bệnh hoặc dịch vụ tư vấn dinh dưỡng điều trị. AI nhận diện loại món; dữ liệu tham chiếu và khẩu phần người dùng xác nhận là cơ sở của phép tính. Không dùng điểm tin cậy của AI để biểu thị độ chính xác của lượng calo.

---

## 2. Mục tiêu và phạm vi

### 2.1. Mục tiêu nghiệp vụ

- Rút ngắn quy trình ghi nhận một món ăn từ ảnh đến nhật ký.
- Cung cấp thông tin năng lượng (kcal), protein, carbohydrate và chất béo có nguồn tham chiếu.
- Cho phép theo dõi tổng dinh dưỡng theo ngày, tuần, tháng; chỉnh sửa và xóa bản ghi đã lưu.
- Hỗ trợ tìm món và ghi nhận thủ công khi AI không nhận diện được hoặc không có ảnh.
- Bảo đảm các thao tác cốt lõi không phụ thuộc vào tài khoản hoặc kết nối mạng.

### 2.2. Mục tiêu kỹ thuật và học tập

- Phát triển ứng dụng bằng Flutter và Dart; quản lý trạng thái với Riverpod.
- Tích hợp camera, thư viện ảnh, quyền hệ điều hành và vòng đời ứng dụng.
- Huấn luyện MobileNetV2 bằng Transfer Learning; đóng gói mô hình TensorFlow Lite cho suy luận tại thiết bị.
- Tách View, ViewModel, Repository và Service; viết unit test cho logic dinh dưỡng độc lập với UI.
- Thiết kế SQLite có khóa ngoại, migration, transaction và khả năng truy vấn tổng hợp.
- Xử lý lỗi, trạng thái tải, trạng thái rỗng, thiếu dữ liệu, mất mạng và dự đoán không chắc chắn.

### 2.3. Phạm vi theo phiên bản

| Phiên bản | Phạm vi | Điều kiện hoàn thành |
| --- | --- | --- |
| P0 – MVP sử dụng được | Chụp/chọn ảnh, phân loại một món, xác nhận, dinh dưỡng, thư viện, nhập thủ công, lưu/sửa/xóa nhật ký, dashboard ngày, lịch sử quét, thiết lập mục tiêu tùy chọn, offline và quản lý dữ liệu cục bộ. | Luồng từ chụp ảnh đến lưu bữa ăn hoạt động trên thiết bị Android thật, kể cả khi ngắt mạng. |
| P1 – Sản phẩm hoàn thiện | Onboarding nâng cao, thống kê tuần/tháng, món yêu thích, nhắc nhở, hồ sơ, cài đặt, xuất CSV, tài khoản và đồng bộ nếu đủ nguồn lực. | Các tính năng mở rộng có kiểm thử, không làm hỏng luồng P0. |
| P2 – Nghiên cứu nâng cao | Nhận diện nhiều món, ước lượng khẩu phần từ ảnh có phương pháp đo phù hợp, mã vạch, mở rộng danh mục và model, hỗ trợ đa ngôn ngữ. | Có dữ liệu, đánh giá thực nghiệm và giao diện thể hiện giới hạn rõ ràng. |

P0 không có backend bắt buộc. P1 có thể được triển khai từng phần; không coi Firebase hoặc tài khoản là điều kiện để sử dụng ứng dụng. P2 không nằm trong tiêu chí bắt buộc bảo vệ đồ án.

### 2.4. Ngoài phạm vi hiện tại

- Chẩn đoán bệnh, nhận diện dị ứng từ ảnh hoặc khuyến cáo điều trị.
- Cam kết đo chính xác khối lượng, lượng dầu, đường, muối hay mọi nguyên liệu bằng một ảnh RGB.
- Mạng xã hội, thương mại điện tử, thanh toán, quảng cáo và đặt món.
- Hệ thống quản trị web riêng hoặc backend huấn luyện AI thời gian thực.

---

## 3. Đối tượng và tác nhân

### 3.1. Đối tượng sử dụng

| Đối tượng | Nhu cầu chính |
| --- | --- |
| Sinh viên, người đi làm | Ghi nhận bữa ăn nhanh, tra cứu món phổ biến. |
| Người quan tâm đến dinh dưỡng | Xem thành phần dinh dưỡng và xu hướng ghi nhận theo thời gian. |
| Người không có kết nối ổn định | Chụp, nhận diện, tra cứu và lưu lịch sử offline. |
| Nhóm phát triển đồ án | Huấn luyện, kiểm thử, tích hợp và trình diễn sản phẩm mobile AI. |

### 3.2. Tác nhân và quyền truy cập

| Tác nhân | Quyền và trách nhiệm |
| --- | --- |
| Người dùng cục bộ (Guest) | Dùng đầy đủ P0, lưu dữ liệu riêng trên thiết bị, xuất hoặc xóa dữ liệu theo phạm vi hỗ trợ. Không cần Internet. |
| Người dùng có tài khoản (P1) | Có quyền như Guest; thêm sao lưu, đồng bộ, quản lý và xóa tài khoản. Chỉ truy cập dữ liệu của chính mình. |
| Camera / thư viện hệ điều hành | Cung cấp ảnh theo quyền hoặc lựa chọn của người dùng; không phải tài khoản ứng dụng. |
| AI inference engine | Nhận tensor và trả dự đoán; không xác nhận sự thật về món hoặc dinh dưỡng. |
| Kho dữ liệu dinh dưỡng | Cung cấp bản ghi có nguồn, đơn vị và phiên bản dữ liệu; có thể trả về thiếu dữ liệu. |
| Dịch vụ xác thực và cloud (P1) | Xác thực người dùng, lưu và đồng bộ bản ghi thuộc tài khoản đã xác thực. |
| Nhóm phát triển | Chuẩn bị dataset, model, danh mục và migration; không mặc nhiên được truy cập nhật ký riêng tư. |

Không xây dựng vai trò admin dành cho người dùng cuối trong P0. Việc cập nhật danh mục ban đầu được thực hiện thông qua dữ liệu đóng gói có phiên bản và quy trình phát hành.

---

## 4. Danh sách yêu cầu chức năng

Ký hiệu: **P0** bắt buộc cho bản sử dụng được; **P1** hoàn thiện sản phẩm; **P2** nghiên cứu nâng cao. F01–F03 giữ nguyên ba chức năng chính trong README gốc.

| Mã | Chức năng | Ưu tiên | Kết quả cần đạt |
| --- | --- | --- | --- |
| F01 | Chụp ảnh (Food Capture) | P0 | Camera, thư viện, xem trước, chụp lại và kiểm tra ảnh. |
| F02 | Nhận diện món ăn (Food Recognition) | P0 | Top-k, điểm dự đoán, xử lý độ tin cậy thấp, xác nhận hoặc sửa món. |
| F03 | Ước lượng dinh dưỡng (Nutrition Estimation) | P0 | Tính kcal và macro theo khẩu phần xác nhận, hiển thị nguồn và dữ liệu thiếu. |
| F04 | Trang chủ (Dashboard) | P0 | Tổng dinh dưỡng theo ngày, bữa ăn đã lưu, thao tác quét/thêm món nhanh. |
| F05 | Thư viện món ăn (Food Library) | P0 | Tìm kiếm, xem chi tiết và chọn món mà không cần quét ảnh. |
| F06 | Ghi nhận thủ công | P0 | Thêm món đã có trong thư viện hoặc món tùy chỉnh có dữ liệu do người dùng nhập. |
| F07 | Nhật ký ăn uống (Meal Diary) | P0 | Tạo bữa ăn theo ngày và loại bữa, thêm nhiều món độc lập. |
| F08 | Quản lý nhật ký (CRUD) | P0 | Xem, sửa khẩu phần, thời điểm, chuyển loại bữa hoặc xóa mục. |
| F09 | Lịch sử nhận diện (Scan History) | P0 | Xem, sửa lựa chọn, lưu lại thành bữa ăn hoặc xóa lịch sử. |
| F10 | Mục tiêu cá nhân (Goals) | P0 | Thiết lập hoặc tắt mục tiêu tự chọn, hiển thị tiến độ nếu có. |
| F11 | Chế độ offline | P0 | Nhận diện, tra cứu, tính dinh dưỡng và CRUD không cần Internet. |
| F12 | Quản lý dữ liệu và quyền riêng tư | P0 | Xóa ảnh/lịch sử/nhật ký, quản lý lựa chọn lưu ảnh, thông báo quyền và nguồn. |
| F13 | Onboarding và hướng dẫn | P1 | Giới thiệu, giải thích AI, khẩu phần, quyền và luồng sử dụng; cho phép bỏ qua. |
| F14 | Thống kê dinh dưỡng (Analytics) | P1 | Tổng/trung bình theo tuần, tháng, ngày có ghi nhận và tỷ lệ macro có dữ liệu. |
| F15 | Món ăn yêu thích (Favorites) | P1 | Lưu, bỏ lưu và sử dụng lại nhanh món/khẩu phần tham khảo. |
| F16 | Nhắc nhở bữa ăn | P1 | Hẹn thông báo cục bộ do người dùng chọn, có thể chỉnh hoặc tắt. |
| F17 | Hồ sơ và tùy chỉnh | P1 | Tên hiển thị tùy chọn, giao diện sáng/tối, định dạng, ngôn ngữ nếu hỗ trợ. |
| F18 | Xuất dữ liệu | P1 | Xuất CSV nhật ký theo khoảng ngày bằng thao tác chủ động. |
| F19 | Đăng ký, đăng nhập | P1 | Tạo tài khoản, đăng nhập, đặt lại mật khẩu, đăng xuất và xóa tài khoản. |
| F20 | Sao lưu và đồng bộ (Cloud Sync) | P1 | Đồng bộ bản ghi được chọn giữa các thiết bị, xử lý lỗi/xung đột. |
| F21 | Phản hồi kết quả AI | P1 | Ghi lại việc người dùng sửa nhãn ở thiết bị; chia sẻ dữ liệu huấn luyện chỉ khi đồng ý riêng. |
| F22 | Nhận diện nhiều món trong ảnh | P2 | Phát hiện vùng chứa từng món và xác nhận từng kết quả trước khi tính. |
| F23 | Ước lượng khẩu phần tự động | P2 | Ước lượng có vật tham chiếu/cảm biến/phương pháp phù hợp và hiển thị bất định. |
| F24 | Quét mã vạch thực phẩm | P2 | Tra cứu thực phẩm đóng gói và thông tin theo nhãn có nguồn. |
| F25 | Mở rộng danh mục và cập nhật AI | P2 | Cập nhật dataset, nhãn, model, nguồn dinh dưỡng có phiên bản và kiểm thử hồi quy. |

---

## 5. Đặc tả chi tiết chức năng

### 5.1. F01 – Chụp ảnh món ăn

**Đầu vào:** camera hoặc ảnh người dùng chọn. **Đầu ra:** ảnh hợp lệ cho bước nhận diện, không phải bản ghi bữa ăn.

- Hiển thị khung hướng dẫn: chụp rõ một món, đủ ánh sáng và hạn chế che khuất.
- Xin quyền camera khi bắt đầu dùng camera; dùng trình chọn ảnh hệ điều hành khi phù hợp, không yêu cầu quyền đọc toàn bộ thư viện nếu không cần.
- Cho phép xem trước ảnh, đổi nguồn, chụp lại, xoay ảnh nếu cần và xác nhận phân tích.
- Kiểm tra khả năng giải mã ảnh, hướng EXIF, kích thước và dung lượng theo cấu hình; xử lý ảnh quá lớn bằng phương pháp giảm kích thước an toàn.
- Tránh giữ bitmap/tensor không cần thiết; giải phóng camera controller khi thoát màn hình hoặc theo lifecycle của nền tảng.
- Ảnh tạm được xóa khi không còn dùng; ảnh chỉ được lưu lâu dài nếu người dùng chọn lưu ảnh hoặc tính năng đó được bật rõ ràng.

**Ngoại lệ:** hủy trình chọn ảnh, từ chối quyền, camera bận, ảnh lỗi, ứng dụng chuyển nền. Cho phép quay lại hoặc dùng thư viện/thêm món thủ công; không tạo bản ghi lỗi trong nhật ký.

**Nghiệm thu:** chụp và chọn ảnh đều dẫn đến preview; hủy và từ chối quyền không crash; chỉ chạy nhận diện khi có ảnh hợp lệ đã xác nhận.

### 5.2. F02 – Nhận diện món ăn

**Đầu vào:** ảnh hợp lệ và model metadata. **Đầu ra:** danh sách dự đoán gồm nhãn, tên món, điểm dự đoán, phiên bản model và trạng thái.

- Load model một lần theo vòng đời phù hợp; kiểm tra danh sách nhãn, tensor shape, dtype và phiên bản tương thích.
- Tiền xử lý ảnh đúng quy trình huấn luyện; chạy TensorFlow Lite trong worker/isolate phù hợp nếu cần để tránh chặn UI.
- Hiển thị tối đa ba gợi ý hàng đầu (hoặc ít hơn nếu số lớp ít), điểm dự đoán và ảnh đã phân tích.
- Khi điểm thấp hoặc các nhãn cạnh tranh quá gần nhau, hiển thị thông báo chưa chắc chắn; đề nghị chụp lại hoặc tìm món thủ công.
- Người dùng xác nhận một món; được phép chọn kết quả thay thế hoặc tìm một món khác ngoài danh sách AI.
- Không tự động tính/lưu bữa ăn chỉ vì AI trả nhãn; cần xác nhận món và khẩu phần.
- Ghi lịch sử dự đoán nếu tính năng được bật; lưu riêng kết quả AI và lựa chọn cuối cùng.

**Ngoại lệ:** không tải được model, thiếu metadata, tensor không hợp lệ, thời gian xử lý quá dài, người dùng rời màn hình. Trả lỗi có thể xử lý, cho phép thử lại hoặc chuyển sang thủ công. Kết quả đến muộn của yêu cầu cũ không được ghi đè ảnh mới.

**Nghiệm thu:** nhãn hiển thị khớp mapping; có luồng sửa và xác nhận; lỗi AI không chặn ghi nhận thủ công; không phát sinh upload ảnh ngầm.

### 5.3. F03 – Ước lượng dinh dưỡng

**Đầu vào:** món đã xác nhận, dữ liệu dinh dưỡng theo 100 g (hoặc quy đổi hợp lệ), khối lượng ăn được tính bằng gram. **Đầu ra:** năng lượng, protein, carbohydrate, chất béo và dữ liệu bổ sung nếu có.

- Tìm bản ghi dinh dưỡng tương ứng với món và dạng chế biến.
- Hiển thị khẩu phần tham khảo có nguồn (nếu có) và cho phép nhập số gram thực tế. Khẩu phần tham khảo không phải số đo từ ảnh.
- Tính từng chất theo công thức tại mục 12; cập nhật ngay khi thay đổi khối lượng hợp lệ.
- Hiển thị kcal, gram từng macro, nguồn dữ liệu và mức độ đầy đủ; cho biết giá trị là ước tính.
- Nếu dữ liệu chỉ có năng lượng và thiếu một số macro, hiển thị thiếu dữ liệu thay vì điền 0; biểu đồ chỉ xuất hiện khi đủ dữ liệu để diễn giải đúng.
- Lưu snapshot của nguồn, dinh dưỡng trên 100 g, khối lượng và tổng dinh dưỡng tại thời điểm ghi nhận.

**Ngoại lệ:** thiếu nguồn, chưa có món, khối lượng âm/0/không hữu hạn, đơn vị không quy đổi được. Không tạo số liệu giả; cho phép chọn món khác hoặc nhập thông tin tùy chỉnh có ghi nhãn.

**Nghiệm thu:** với dữ liệu 110 kcal/100 g và 400 g, kết quả là 440 kcal; khi sửa thành 200 g, kết quả là 220 kcal. Đây là fixture kiểm thử, không phải thông tin của món thật.

### 5.4. F04 – Trang chủ (Dashboard)

- Hiển thị ngày đang chọn, tổng kcal và các macro đã ghi nhận, số bữa ăn, danh sách bữa gần đây.
- Có nút quét nổi bật và lối tắt thêm món thủ công.
- Nếu có mục tiêu cá nhân, hiển thị tiến độ dưới dạng trung tính, không phán xét thực phẩm hay người dùng; nếu không có mục tiêu, chỉ hiển thị số đã ghi nhận.
- Khi thêm/sửa/xóa mục nhật ký, cập nhật dashboard từ dữ liệu lưu trữ; không cộng trực tiếp từ lịch sử quét chưa lưu.
- Phân biệt chưa có bản ghi với ngày có bản ghi nhưng thiếu dinh dưỡng.

**Nghiệm thu:** tổng khớp nhật ký của ngày theo múi giờ đã chọn; empty state có nút thêm món; thay đổi nhật ký phản ánh đúng trên dashboard.

### 5.5. F05–F06 – Thư viện và ghi nhận thủ công

- Tìm theo tên tiếng Việt, tên thay thế và tên không dấu; sắp xếp kết quả phù hợp.
- Chi tiết món gồm ảnh minh họa nếu có quyền sử dụng, mô tả ngắn, dạng chế biến, dinh dưỡng/100 g, nguồn và khẩu phần tham khảo.
- Chọn món trong thư viện rồi nhập khẩu phần, ngày và loại bữa; không cần chạy AI.
- Món tùy chỉnh cần tên; cho phép nhập các giá trị dinh dưỡng thực sự biết, ghi rõ theo 100 g. Giá trị không biết để trống, không suy diễn.
- Món do người dùng tạo được đánh dấu `user_entered`, tách khỏi danh mục có nguồn kiểm chứng; có thể sửa/xóa nếu không làm hỏng snapshot nhật ký.

**Nghiệm thu:** tìm và lưu món không cần ảnh; khi thiếu thông tin có cảnh báo; bản ghi cũ không đổi do chỉnh danh mục.

### 5.6. F07–F08 – Nhật ký ăn uống và CRUD

- Phân loại bữa: sáng (`breakfast`), trưa (`lunch`), tối (`dinner`), phụ (`snack`). Cho phép nhiều bữa/món cùng loại trong ngày.
- Mỗi bữa có thời điểm ăn, loại bữa, ghi chú tùy chọn và một hoặc nhiều món. Mỗi món có khối lượng và snapshot dinh dưỡng riêng.
- Ghi nhận từ kết quả quét, thư viện hoặc nhập thủ công. Người dùng xác nhận ngày, bữa và khẩu phần trước khi lưu.
- Xem chi tiết theo lịch; sửa khẩu phần sẽ tính lại từ snapshot tham chiếu đã lưu, sửa món sẽ lấy snapshot mới.
- Có xác nhận hoặc hoàn tác phù hợp khi xóa. Xóa món cuối cùng thì xóa bữa rỗng trong cùng transaction.
- Chặn lưu lặp do nhấn nhiều lần bằng `operation_id` duy nhất; sau khi lưu thành công chỉ mở màn hình kết quả một lần.

**Nghiệm thu:** CRUD hoạt động khi không có mạng; không có bản ghi mồ côi sau khi xóa; quét một ảnh chưa lưu không làm tăng tổng ngày; thêm món lần nữa bằng thao tác mới là hợp lệ.

### 5.7. F09 – Lịch sử nhận diện

- Hiển thị thời gian quét, gợi ý AI, lựa chọn đã xác nhận (nếu có), điểm dự đoán, trạng thái và model version.
- Cho phép xem lại và bắt đầu một phiên ghi nhận mới. Không mặc định tính lại hoặc ghi vào nhật ký.
- Khi một bản quét đã được sử dụng, hiển thị liên kết bản ghi liên quan nếu còn tồn tại; người dùng có thể ghi nhận thêm một bữa khác bằng xác nhận rõ ràng.
- Cho phép xóa lịch sử và ảnh liên quan nếu không còn được tham chiếu; không xóa bữa ăn chỉ vì xóa lịch sử quét.
- Khi lưu ảnh bị tắt, lưu metadata quét nếu được phép, không giữ đường dẫn ảnh tạm đã xóa.

### 5.8. F10 – Mục tiêu cá nhân

- Cho phép nhập mục tiêu kcal/ngày và tùy chọn mục tiêu macro; không bắt buộc.
- Mục tiêu do người dùng tự đặt hoặc lấy từ hướng dẫn chuyên môn của họ; P0 không tự tính chế độ ăn giảm cân hay khuyến cáo điều trị.
- Mỗi lần thay đổi mục tiêu có ngày hiệu lực; thống kê lịch sử sử dụng mục tiêu có hiệu lực tại ngày tương ứng nếu so sánh.
- Có thể tắt hiển thị mục tiêu và biểu đồ tiến độ. Không sử dụng màu, thông báo hoặc điểm số để lên án việc ăn uống.

### 5.9. F11–F12 – Offline và quyền riêng tư

- Toàn bộ model, nhãn và dữ liệu danh mục P0 được đóng gói hoặc chuẩn bị trước; SQLite là nơi đọc/ghi nhật ký.
- Không cần Internet để khởi động sau cài đặt đầy đủ hoặc thực hiện luồng cốt lõi.
- Có trang dữ liệu cá nhân để xóa lịch sử quét, ảnh, nhật ký hoặc toàn bộ hồ sơ cục bộ sau khi xác nhận phạm vi.
- Cung cấp thông tin về nguồn dữ liệu, quyền camera, cách lưu ảnh và giới hạn AI trong phần trợ giúp.
- Khi P1 sync chưa bật, không gửi ảnh hoặc nhật ký tới server. Tắt sync khác với xóa dữ liệu đã sao lưu; giao diện giải thích rõ hai thao tác.

### 5.10. F13–F14 – Onboarding và thống kê

Onboarding gồm giới thiệu, hướng dẫn chụp ảnh, giải thích khẩu phần và lưu dữ liệu. Có thể bỏ qua; quyền chỉ xin khi cần. Hiển thị lại hướng dẫn qua Cài đặt.

Thống kê cho phép chọn tuần/tháng hoặc khoảng ngày, tổng hợp năng lượng và macro, hiển thị ngày có ghi nhận và số mục thiếu dữ liệu. Trung bình theo **ngày có ghi nhận** phải ghi rõ mẫu số; không coi ngày không ghi nhận là đã ăn 0 kcal. Biểu đồ cơ cấu năng lượng chỉ dùng dữ liệu macro đầy đủ và nêu phạm vi bản ghi được tính.

### 5.11. F15–F18 – Yêu thích, nhắc nhở, hồ sơ, xuất dữ liệu

| Chức năng | Luồng chính | Ngoại lệ và tiêu chí nghiệm thu |
| --- | --- | --- |
| F15 – Favorites | Đánh dấu món yêu thích → mở danh sách → chọn nhanh món và khẩu phần tham khảo → xác nhận lưu. | Không trùng món yêu thích trong cùng hồ sơ; món bị ẩn được xử lý rõ ràng. |
| F16 – Notifications | Chọn giờ, ngày trong tuần, bật/tắt → xin quyền nếu cần → lập lịch local notification. | Từ chối quyền vẫn dùng app; chỉnh/xóa phải hủy lịch cũ; đổi múi giờ phải tính lại lịch phù hợp; không nhắc theo lượng calo còn lại. |
| F17 – Profile & Settings | Sửa tên hiển thị tùy chọn, theme, cài đặt lưu ảnh, quyền riêng tư, trợ giúp. | Không buộc nhập chiều cao/cân nặng; lưu cấu hình sau khởi động lại. |
| F18 – Export | Chọn khoảng ngày → tạo CSV → xem phạm vi → lưu hoặc chia sẻ chủ động. | File UTF-8, tiêu đề rõ đơn vị, ô thiếu để trống, escape CSV đúng, ngăn công thức spreadsheet từ trường do người dùng nhập; không tự động chia sẻ. |

### 5.12. F19–F21 – Tài khoản, đồng bộ và phản hồi AI

- Tài khoản email/mật khẩu với xác thực email hoặc phương thức đăng nhập được nhóm chọn; dùng Firebase Authentication nếu triển khai. Không lưu mật khẩu trong SQLite.
- Cho phép quên mật khẩu và đăng xuất; khi đổi tài khoản phải tách dữ liệu từng hồ sơ, tránh lộ dữ liệu của tài khoản trước.
- Chuyển dữ liệu Guest sang tài khoản chỉ khi có sự đồng ý và thông báo phạm vi dữ liệu. Không tự động hợp nhất hai tài khoản.
- Đồng bộ journal, mục tiêu, yêu thích và cài đặt được chọn; ảnh và lịch sử AI không đồng bộ mặc định.
- Có trạng thái đã đồng bộ, chờ đồng bộ, lỗi, xung đột; giữ dữ liệu cục bộ để không mất thao tác offline.
- Lưu việc sửa nhãn như feedback cục bộ nếu người dùng đồng ý; chia sẻ ảnh/dữ liệu phục vụ cải thiện AI là một opt-in riêng, không tự retrain trên thiết bị.
- Xóa tài khoản cần xác thực phù hợp, xóa dữ liệu cloud theo phạm vi cam kết và thông báo trạng thái thành công/thất bại; không xem việc đăng xuất là xóa tài khoản.

### 5.13. F22–F25 – Mở rộng nghiên cứu

| Hạng mục | Cách tiếp cận dự kiến | Điều kiện triển khai |
| --- | --- | --- |
| Multi-food Detection | Mô hình Object Detection hoặc segmentation có dữ liệu bounding box/mask; nhận diện từng vùng. | Có dataset gán nhãn phù hợp, metric detection và đánh giá trên thiết bị. |
| Portion Estimation | Kết hợp vật chuẩn kích thước, nhiều góc chụp, độ sâu hoặc phương pháp đo khác; người dùng vẫn xác nhận. | Đánh giá sai số khối lượng so với cân thực tế; không suy ra từ confidence phân loại. |
| Barcode Scanner | Quét mã, tra cứu kho thực phẩm đóng gói, cho phép nhập nhãn thủ công. | Kiểm tra nguồn, giấy phép, đơn vị theo 100 g/khẩu phần và trường hợp mã không có dữ liệu. |
| Model & Catalog Updates | Phiên bản hóa metadata, nhãn và dữ liệu, kiểm tra tương thích, hỗ trợ rollback bản phát hành. | Không thay đổi ngầm snapshot nhật ký đã lưu; có regression test. |

---

## 6. Use case và luồng nghiệp vụ

### 6.1. Sơ đồ use case tổng quan

```mermaid
flowchart LR
    U[Guest / Nguoi dung] --> C[Chup hoac chon anh]
    U --> R[Nhan dien va xac nhan mon]
    U --> N[Uoc luong dinh duong]
    U --> L[Tim mon / Nhap thu cong]
    U --> D[Quan ly nhat ky]
    U --> H[Lich su quet]
    U --> S[Dashboard / Thong ke]
    U --> G[Muc tieu / Cai dat]
    U --> P[Quan ly du lieu]
    A[Nguoi dung co tai khoan P1] --> U
    A --> CL[Dang nhap / Dong bo / Xoa tai khoan]
    C --> R
    R --> N
    L --> N
    N --> D
    D --> S
```

### 6.2. UC01 – Quét ảnh và ghi nhận món ăn

| Thuộc tính | Đặc tả |
| --- | --- |
| Tác nhân | Guest hoặc người dùng có tài khoản |
| Liên kết yêu cầu | F01, F02, F03, F07, F09, F11 |
| Tiền điều kiện | Ứng dụng có model và danh mục đã cấu hình; có ảnh hợp lệ hoặc camera được cấp quyền. |
| Kích hoạt | Người dùng chọn Quét món. |
| Hậu điều kiện thành công | Có bản ghi nhật ký với snapshot dinh dưỡng và đúng loại bữa/thời điểm; dashboard được cập nhật. |
| Hậu điều kiện khi hủy | Không có mục nhật ký mới; ảnh tạm được dọn theo chính sách lưu ảnh. |

**Luồng chính:**

1. Người dùng mở scanner, chụp hoặc chọn ảnh.
2. Xem trước và xác nhận phân tích.
3. Ứng dụng tiền xử lý, chạy model và trả Top-k.
4. Người dùng xác nhận hoặc sửa tên món.
5. Ứng dụng tra cứu dinh dưỡng có nguồn và hiển thị khẩu phần tham khảo nếu có.
6. Người dùng xác nhận khối lượng; ứng dụng tính các thành phần có dữ liệu.
7. Người dùng chọn ngày, giờ và loại bữa.
8. Người dùng nhấn Lưu; repository tạo bữa/món trong transaction và trả ID.
9. Ứng dụng hiển thị thành công và cho phép xem nhật ký hoặc quét món tiếp theo.

**Luồng thay thế:**

- A1: Không cấp quyền camera → chọn ảnh hệ điều hành hoặc thêm thủ công.
- A2: Ảnh lỗi → thông báo và quay lại bước chọn ảnh.
- A3: AI không chắc chắn hoặc không khởi tạo được → tìm món trong thư viện, không khẳng định nhãn.
- A4: Thiếu dinh dưỡng → hiển thị trường thiếu; cho phép nhập dữ liệu có nguồn do người dùng cung cấp hoặc lưu bản ghi thiếu nếu được xác nhận rõ.
- A5: Khẩu phần không hợp lệ → báo lỗi cạnh trường nhập, chưa cho lưu.
- A6: Lỗi lưu DB → giữ draft, thử lại với cùng operation ID; không thông báo thành công giả.
- A7: Nhấn Lưu nhiều lần → chỉ tạo một bản ghi cho cùng operation ID.

### 6.3. Các use case bổ sung

| UC | Tác nhân / yêu cầu | Tiền điều kiện | Luồng và hậu điều kiện | Ngoại lệ |
| --- | --- | --- | --- | --- |
| UC02 – Tìm món và thêm thủ công | Guest/Account; F05–F07 | Danh mục sẵn sàng hoặc có dữ liệu tự nhập. | Tìm/chọn/tạo món → xác nhận khẩu phần → lưu → dashboard cập nhật. | Không có kết quả: tạo món tùy chỉnh hoặc quay lại. |
| UC03 – Sửa bữa ăn | Guest/Account; F08 | Bản ghi thuộc hồ sơ hiện tại tồn tại. | Mở chi tiết → sửa món/khối lượng/thời điểm → tính lại → lưu transaction. | Bản ghi đã xóa hoặc dữ liệu không hợp lệ: thông báo và tải lại. |
| UC04 – Xóa bữa/món | Guest/Account; F08 | Có mục đã lưu. | Chọn xóa → xác nhận → xóa mục, bữa rỗng nếu cần → cập nhật tổng. | Hủy: giữ dữ liệu; lỗi DB: giữ trạng thái trước. |
| UC05 – Xem lịch sử quét | Guest/Account; F09 | Có bản quét hoặc trạng thái rỗng. | Chọn ngày/quét → xem gợi ý và xác nhận → tùy chọn ghi nhận lại/xóa. | Ảnh không còn: vẫn xem metadata còn lưu. |
| UC06 – Xem tổng quan | Guest/Account; F04, F14 | Có ngày/khoảng ngày được chọn. | Đọc nhật ký → tổng hợp → hiển thị số liệu và độ đầy đủ. | Không có dữ liệu: empty state; thiếu macro: không hiển thị số 0 thay thế. |
| UC07 – Quản lý mục tiêu | Guest/Account; F10 | Không yêu cầu đăng nhập. | Nhập hoặc tắt mục tiêu → lưu ngày hiệu lực → cập nhật dashboard. | Giá trị không hợp lệ: giữ cấu hình cũ. |
| UC08 – Món yêu thích | Guest/Account; F15 | Có món hợp lệ. | Bật/tắt yêu thích → truy vấn danh sách → dùng lại khi thêm món. | Món bị ẩn: thông báo và cho phép bỏ yêu thích. |
| UC09 – Nhắc nhở | Guest/Account; F16 | Có quyền thông báo nếu nền tảng yêu cầu. | Chọn lịch → xác nhận → lập lịch local → hiển thị trạng thái. | Từ chối quyền hoặc lập lịch thất bại: không báo đã bật thành công. |
| UC10 – Xuất CSV | Guest/Account; F18 | Người dùng chọn khoảng ngày. | Đọc snapshot → sinh file → người dùng chọn nơi lưu/chia sẻ. | Hủy: không chia sẻ; lỗi file: thông báo. |
| UC11 – Đăng nhập và chuyển dữ liệu | Guest; F19–F20 | Có mạng và dịch vụ Auth sẵn sàng. | Xác thực → chọn có nhập dữ liệu Guest hay không → mở hồ sơ tài khoản → sync nếu bật. | Auth lỗi hoặc dữ liệu trùng: không xóa bản local; hiển thị cách xử lý. |
| UC12 – Đồng bộ | Account; F20 | Đăng nhập đúng tài khoản, sync bật. | Đọc outbox → gửi thay đổi → xử lý phiên bản → nhận dữ liệu → lưu local. | Mất mạng/xung đột: giữ pending, cho phép retry hoặc giải quyết. |
| UC13 – Xóa dữ liệu/tài khoản | Guest/Account; F12, F19 | Người dùng xác nhận phạm vi; xác thực lại nếu cần. | Xóa local hoặc yêu cầu xóa cloud → báo kết quả → cập nhật giao diện. | Không hoàn tất: nêu rõ phần chưa xóa; không báo thành công. |

### 6.4. Activity diagram – nhận diện và tính dinh dưỡng

```mermaid
flowchart TD
    A[Mo CleanFoodAI] --> B{Nguon them mon}
    B -->|Camera| C[Chup anh]
    B -->|Thu vien anh| D[Chon anh]
    B -->|Thu cong| K[Tim va chon mon]
    C --> E[Xem truoc]
    D --> E
    E --> F{Anh hop le?}
    F -->|Khong| B
    F -->|Co| G[Tien xu ly va AI inference]
    G --> H{Ket qua su dung duoc?}
    H -->|Khong| K
    H -->|Co| I[Top-k va do tin cay]
    I --> J{Xac nhan nhan?}
    J -->|Sua| K
    J -->|Xac nhan| L[Tra cuu dinh duong]
    K --> L
    L --> M[Nhap va xac nhan khau phan]
    M --> N{Khau phan hop le?}
    N -->|Khong| M
    N -->|Co| O[Tinh cac gia tri co du lieu]
    O --> P[Hien thi ket qua va nguon]
    P -->|Doi khau phan| M
    P -->|Luu| Q[Chon ngay va loai bua]
    P -->|Huy| X[Khong them nhat ky]
    Q --> R[Luu transaction]
    R --> S{Thanh cong?}
    S -->|Khong| T[Giu draft va thu lai]
    T --> R
    S -->|Co| U[Cap nhat dashboard]
```

---

## 7. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR01 | Một lần phân loại P0 xử lý một món chính. Bữa có nhiều món được thêm bằng nhiều mục độc lập. |
| BR02 | Tên AI dự đoán và món người dùng xác nhận là hai trường riêng; không thay thế kết quả AI khi sửa nhãn. |
| BR03 | Confidence là điểm mô hình, không phải xác suất bảo đảm món đúng hay độ chính xác dinh dưỡng. |
| BR04 | Chỉ tính dinh dưỡng sau khi có món xác nhận và khối lượng hữu hạn lớn hơn 0. |
| BR05 | Đơn vị chuẩn là g cho khẩu phần/macro, kcal cho năng lượng; giá trị theo ml/chén/phần chỉ quy đổi khi có hệ số phù hợp. |
| BR06 | Giá trị dinh dưỡng thiếu là `null`, khác với giá trị 0 có dữ liệu. Giá trị âm hoặc không hữu hạn bị từ chối. |
| BR07 | Khẩu phần gợi ý là tham khảo có nguồn, không tự nhận là khối lượng đo từ ảnh. |
| BR08 | Mỗi món đã lưu giữ snapshot nguồn, bản dữ liệu, khối lượng và giá trị dinh dưỡng. Cập nhật danh mục không làm thay đổi lịch sử. |
| BR09 | Sửa khối lượng tính lại từ snapshot; thay món lấy dữ liệu tham chiếu của món mới và yêu cầu xác nhận. |
| BR10 | Chỉ mục nhật ký đã commit mới tham gia tổng ngày; lịch sử quét, ảnh và draft không phải bữa ăn. |
| BR11 | Tổng hợp theo ngày ăn (không phải ngày quét) và múi giờ của bản ghi. Không coi ngày không ghi nhận là ngày tiêu thụ 0 kcal. |
| BR12 | Khi có mục thiếu dinh dưỡng, tổng là tổng phần đã biết và phải kèm số mục thiếu; không gọi là tổng đầy đủ. |
| BR13 | Lưu lặp cùng `operation_id` không tạo mục mới; ghi nhận bữa khác cần thao tác chủ động mới. |
| BR14 | Xóa mục cuối trong bữa thì xóa bữa rỗng; xóa lịch sử scan không xóa nhật ký. |
| BR15 | Guest và tài khoản là hồ sơ dữ liệu riêng; thao tác sao chép/hợp nhất cần đồng ý rõ ràng. |
| BR16 | Ảnh được xử lý tại thiết bị mặc định; việc giữ ảnh hoặc gửi ra ngoài cần lựa chọn riêng. |
| BR17 | Không tự đặt mục tiêu dinh dưỡng cá nhân hoặc đưa ra kết luận y tế từ ảnh món ăn. |
| BR18 | Làm tròn để hiển thị, lưu số liệu gốc ở độ chính xác phù hợp và tính tổng trước khi làm tròn. |
| BR19 | Nếu dùng đồng bộ, bản ghi xóa được biểu diễn bằng tombstone cho đến khi đồng bộ xác nhận; không hồi sinh bản ghi đã xóa do retry. |
| BR20 | Dữ liệu nguồn, model, mapping và schema đều có phiên bản; thay đổi phải kiểm tra tương thích. |

---

## 8. Thiết kế giao diện và trải nghiệm

### 8.1. Design system đề xuất

| Thành phần | Định hướng |
| --- | --- |
| Brand | CleanFoodAI; kết hợp hình ảnh quét và thực phẩm, không dùng biểu tượng ngụ ý chứng nhận y tế. |
| Primary | `#176B45` – xanh đậm; dùng cho hành động chính. |
| Secondary | `#79BA85` – xanh dịu; dùng cho điểm nhấn phụ. |
| Background | `#F4F8F5` – nền sáng; hỗ trợ dark theme ở P1. |
| Surface | `#FFFFFF` – thẻ nội dung, kết quả và form. |
| Text | `#192D24` – chữ chính; kiểm tra tương phản thực tế. |
| Accent | `#F5AD42` – nhấn thông tin cần chú ý, không dùng để đánh giá đạo đức món ăn. |
| Typography | Font hỗ trợ tiếng Việt, ví dụ Be Vietnam Pro hoặc font hệ thống; kiểm tra license nếu đóng gói font. |
| UI | Material Design 3, thẻ bo góc, khoảng cách nhất quán, nút chính rõ ràng. |
| Accessibility | Hỗ trợ cỡ chữ hệ thống, label cho icon, vùng chạm đủ lớn, nội dung biểu đồ có mô tả văn bản. |

### 8.2. Điều hướng

Bottom Navigation: Trang chủ – Nhật ký – Quét – Thống kê – Cá nhân. Quét là thao tác nổi bật. P0 chưa có thống kê nâng cao có thể ẩn tab hoặc dùng màn tổng quan đơn giản, không để nút chết.

```mermaid
flowchart TB
    A[Splash] --> B{Lan dau?}
    B -->|Co| C[Onboarding hoac bo qua]
    B -->|Khong| D[Main Shell]
    C --> D
    D --> H[Trang chu]
    D --> J[Nhat ky]
    D --> S[Quet mon]
    D --> T[Thong ke P1]
    D --> P[Ca nhan / Cai dat]
    H --> L[Thu vien mon]
    L --> FD[Chi tiet mon]
    S --> V[Preview]
    V --> R[Processing / Recognition]
    R --> N[Nutrition detail]
    FD --> N
    N --> M[Them vao bua an]
    M --> J
    J --> E[Chi tiet / Sua bua]
    P --> G[Muc tieu]
    P --> SH[Lich su quet]
    P --> PV[Quyen rieng tu]
    P --> AC[Tai khoan P1]
```

### 8.3. Danh sách màn hình và nội dung

| Mã | Màn hình | Thành phần và hành động chính | Phạm vi |
| --- | --- | --- | --- |
| S01 | Splash | Logo, khởi tạo local DB/model metadata; lỗi có lựa chọn thử lại. | P0 |
| S02 | Onboarding | Giới thiệu, giới hạn AI, hướng dẫn ảnh, bỏ qua. | P1 (hướng dẫn ngắn P0) |
| S03 | Home | Ngày, tổng đã ghi nhận, nút quét/thêm thủ công, bữa gần đây. | P0 |
| S04 | Camera | Preview camera, chụp, thư viện, hướng dẫn và xử lý quyền. | P0 |
| S05 | Image Preview | Ảnh, chụp lại, xoay nếu hỗ trợ, xác nhận. | P0 |
| S06 | AI Processing | Trạng thái tải, hủy/quay lại, lỗi/thử lại. | P0 |
| S07 | Recognition Result | Top-k, điểm, cảnh báo, tìm/chọn tên khác. | P0 |
| S08 | Nutrition Detail | Món, nguồn, khẩu phần, kcal và macro, biểu đồ nếu đủ dữ liệu. | P0 |
| S09 | Add to Meal | Ngày/giờ, loại bữa, ghi chú, xác nhận lưu. | P0 |
| S10 | Food Library | Tìm kiếm, kết quả, món tự tạo. | P0 |
| S11 | Food Detail | Dữ liệu trên 100 g, nguồn, thêm món, yêu thích (P1). | P0 |
| S12 | Create Custom Food | Tên, dinh dưỡng trên 100 g, nguồn tự nhập, lưu/hủy. | P0 |
| S13 | Meal Diary | Lịch, nhóm bữa, danh sách món, tổng đã biết. | P0 |
| S14 | Meal Detail/Edit | Chi tiết snapshot, sửa/xóa/thêm món, cập nhật. | P0 |
| S15 | Scan History | Danh sách quét, chi tiết, xóa, ghi nhận lại. | P0 |
| S16 | Goals | Mục tiêu tùy chọn, ngày hiệu lực, tắt mục tiêu. | P0 |
| S17 | Profile/Settings | Cài đặt, lưu ảnh, trợ giúp, thông tin model và dữ liệu. | P0/P1 |
| S18 | Privacy/Data | Quản lý lưu ảnh, xóa dữ liệu và thông tin nguồn. | P0 |
| S19 | Analytics | Tuần/tháng, biểu đồ, ngày ghi nhận, dữ liệu thiếu. | P1 |
| S20 | Favorites | Danh sách yêu thích, chọn và thêm nhanh. | P1 |
| S21 | Reminder | Giờ nhắc, ngày trong tuần, công tắc, trạng thái quyền. | P1 |
| S22 | Export | Khoảng ngày, xem phạm vi, lưu/chia sẻ CSV. | P1 |
| S23 | Authentication | Đăng ký, đăng nhập, xác thực, đặt lại mật khẩu. | P1 |
| S24 | Sync & Account | Trạng thái, chuyển dữ liệu, bật/tắt sync, đăng xuất/xóa. | P1 |

### 8.4. Wireframe mô tả (không phải ảnh UI đã triển khai)

```text
HOME                                 RECOGNITION RESULT
┌───────────────────────────────┐    ┌───────────────────────────────┐
│ CleanFoodAI           Cài đặt │    │ ‹ Kết quả nhận diện           │
│ Hôm nay                  ‹ ›  │    │                               │
│ Tổng đã ghi nhận              │    │          Ảnh món ăn            │
│  [kcal]    [Mục tiêu nếu có]   │    │                               │
│ Protein    Carb       Fat     │    │ Gợi ý: Món A     [điểm AI]    │
│ [ Quét món ] [ Thêm thủ công ]│    │ Món B / Món C                  │
│ Bữa sáng • Bữa trưa           │    │ [Tìm món khác]                 │
│ Bữa tối  • Bữa phụ            │    │ [Xác nhận món]                 │
│ Home Diary Scan Stats Profile │    └───────────────────────────────┘
└───────────────────────────────┘

NUTRITION DETAIL                     MEAL DIARY
┌───────────────────────────────┐    ┌───────────────────────────────┐
│ ‹ Dinh dưỡng                  │    │ ‹ Nhật ký         [Chọn ngày] │
│ Tên món đã xác nhận           │    │ Tổng đã ghi nhận              │
│ Khẩu phần [____] g             │    │ Bữa sáng                 [+]  │
│ Năng lượng: [kcal]            │    │   Món A    [g]     [kcal]     │
│ Protein | Carb | Fat          │    │ Bữa trưa                 [+]  │
│ Nguồn / Giá trị ước tính      │    │   Chưa có món                  │
│ [Đổi món]                     │    │ Bữa tối / Bữa phụ             │
│ [Thêm vào nhật ký]            │    │ [Thêm món]                     │
└───────────────────────────────┘    └───────────────────────────────┘
```

### 8.5. Trạng thái giao diện bắt buộc

| Trạng thái | Hành vi |
| --- | --- |
| Initial/Empty | Hiển thị hướng dẫn và CTA phù hợp; không báo lỗi chỉ vì chưa có nhật ký. |
| Loading | Thể hiện đang xử lý; chặn gửi trùng nhưng cho phép hủy nếu an toàn. |
| Success | Hiển thị kết quả đã lưu/đã phân tích tương ứng, không nhầm lẫn. |
| Low confidence | Giải thích chưa chắc chắn, cho phép sửa hoặc nhập thủ công. |
| Missing nutrition | Hiển thị dữ liệu thiếu, nguồn và lựa chọn tiếp tục hoặc bổ sung. |
| Permission denied | Giải thích lý do, có đường dẫn cài đặt khi phù hợp và lựa chọn thay thế. |
| Offline | Chức năng local vẫn dùng được; cloud hiển thị chờ mạng, không chặn toàn bộ app. |
| Error | Thông báo dễ hiểu, cho phép retry/quay lại; không hiển thị stack trace hoặc token. |
| Pending sync/conflict | Hiển thị trạng thái, bảo toàn dữ liệu local, cho phép xử lý. |

---
## 9. Công nghệ sử dụng

| Thành phần | Công nghệ đề xuất | Vai trò |
| --- | --- | --- |
| Mobile framework | Flutter | Xây dựng ứng dụng Android/iOS từ một codebase. |
| Ngôn ngữ mobile | Dart | UI, logic nghiệp vụ, lưu trữ, xử lý và tích hợp model. |
| UI | Material Design 3 | Theme, component, responsive và accessibility. |
| State management | `flutter_riverpod` | Cung cấp dependency, state và async state theo feature. |
| Navigation | `go_router` | Route, shell và điều hướng từ notification nếu triển khai. |
| Architecture | MVVM + Repository Pattern | Phân tách UI, nghiệp vụ và dữ liệu. |
| Camera / Gallery | `camera`, `image_picker` | Preview camera và chọn ảnh hệ điều hành; quản lý quyền/lifecycle. |
| Image processing | `image` | Decode, xử lý hướng, resize, chuyển pixel sang tensor. |
| AI training | Python, TensorFlow, Keras | Chuẩn bị dữ liệu, huấn luyện và đánh giá. |
| AI model | MobileNetV2 + Transfer Learning | Phân loại món ăn; EfficientNetB0 là phương án so sánh tùy chọn. |
| Mobile inference | TensorFlow Lite, `tflite_flutter` | Chạy model `.tflite` tại thiết bị. |
| Local database | SQLite, `sqflite`, `path` | Danh mục, nhật ký, lịch sử, mục tiêu, cấu hình. |
| App-private files | `path_provider` | Quản lý tệp ảnh được lưu và tệp tạm. |
| Utilities | `uuid`, `intl` | ID, operation ID, định dạng số/ngày theo locale. |
| Charts | `fl_chart` | Biểu đồ thống kê và macro khi đủ dữ liệu. |
| Settings | SQLite hoặc `shared_preferences` cho cài đặt UI không nhạy cảm | Lưu theme, onboarding; không lưu mật khẩu/token tại đây. |
| Notifications (P1) | `flutter_local_notifications`, `timezone` | Lịch nhắc cục bộ và múi giờ. |
| Export (P1) | `csv`, `share_plus` hoặc trình lưu/chia sẻ hệ điều hành | Tạo và chia sẻ CSV theo yêu cầu. |
| Authentication (P1) | Firebase Authentication | Xác thực người dùng khi bật tài khoản. |
| Cloud DB (P1) | Cloud Firestore | Lưu bản ghi theo UID; cần Security Rules và xử lý sync. |
| Cloud operations (P1, nếu cần) | Cloud Functions hoặc dịch vụ tin cậy tương đương | Xử lý xóa tài khoản/dữ liệu nhiều collection; chỉ bổ sung khi cần. |
| Testing | `flutter_test`, `integration_test` | Unit, widget và integration test. |
| Source control | Git, GitHub | Branch, pull request, review và issue tracking. |

Phiên bản package cụ thể và minimum SDK phải được xác nhận sau khi thiết lập project thực tế. Không chọn phiên bản theo suy đoán; kiểm tra khả năng tương thích của plugin, Android Gradle/JDK, iOS deployment target và Flutter SDK trước khi commit `pubspec.lock`. Python chỉ phục vụ AI, không thay thế Flutter/Dart ở tầng ứng dụng.

---

## 10. Kiến trúc hệ thống

### 10.1. Kiến trúc tổng thể

CleanFoodAI sử dụng **MVVM + Repository Pattern**, tổ chức theo feature. Nguyên tắc Local-first: SQLite cung cấp dữ liệu cho UI; đồng bộ là một quy trình bổ sung, không phải điều kiện để đọc hoặc ghi nhật ký.

```mermaid
flowchart TB
    subgraph Mobile[Flutter - Dart Mobile App]
        UI[Views and Widgets] --> VM[ViewModels / Riverpod]
        VM --> UC[Application Use Cases]
        UC --> RECOG[Recognition Service]
        UC --> CALC[Nutrition Calculator]
        UC --> REPO[Repository Interfaces]
        RECOG --> PREP[Image Preprocessing]
        PREP --> TFL[TFLite Model and Labels]
        REPO --> LOCAL[Local Data Sources]
        LOCAL --> DB[(SQLite)]
        LOCAL --> FILES[App-private Files]
        LOCAL --> SEED[Versioned Nutrition Assets]
        REPO --> SYNC[Sync Service P1]
        VM --> REM[Reminder Service P1]
    end
    SYNC --> AUTH[Firebase Authentication P1]
    SYNC --> CLOUD[(Cloud Firestore P1)]
    REM --> OS[OS Notifications]
```

### 10.2. Trách nhiệm từng lớp

| Tầng | Trách nhiệm | Không nên thực hiện |
| --- | --- | --- |
| View | Render state, thu nhận tương tác, hiển thị lỗi và điều hướng. | Viết SQL, trực tiếp chạy model, tính tổng nghiệp vụ. |
| ViewModel | Điều phối use case, kiểm tra input ở mức UI, quản lý `loading/data/error`, chống thao tác lặp. | Tự lưu dữ liệu bằng raw SQL hoặc gọi Firebase tùy tiện. |
| Domain/Use case | Quy tắc lưu nhật ký, tính dinh dưỡng, tổng hợp và thao tác dữ liệu. | Phụ thuộc `BuildContext` hoặc widget. |
| Repository | API ổn định cho domain; ánh xạ DTO/entity, chọn data source và quản lý transaction. | Tự điều hướng màn hình hoặc render thông báo. |
| Data source | SQLite, assets, tệp ảnh và cloud (P1); thao tác I/O và mapping thấp tầng. | Đưa ra quyết định UX hoặc quy tắc dinh dưỡng. |
| Service | Model inference, camera/file, notification và sync. | Ghi nhật ký khi chưa có use case xác nhận. |

### 10.3. Các module

| Module | Thành phần | Phụ thuộc nghiệp vụ |
| --- | --- | --- |
| `capture` | Camera controller adapter, image picker, preview. | Media storage, permissions. |
| `recognition` | Preprocessor, interpreter, label mapping, predictions. | Model metadata và food catalog. |
| `nutrition` | Calculator, portion validator, estimation view model. | Food repository, nutrition snapshot. |
| `food_library` | Search, details, custom food. | Food repository. |
| `diary` | Meal use cases, CRUD, grouping, draft. | Meal repository, calculator. |
| `home` | Daily overview và quick actions. | Diary queries, goal repository. |
| `scan_history` | Lịch sử, corrections, image retention. | Scan repository, media service. |
| `analytics` | Range aggregation, chart mapping. | Diary queries, goals. |
| `profile` / `settings` | Hồ sơ cục bộ, mục tiêu, theme, privacy. | Profile/settings repositories. |
| `favorites` / `reminders` | Món lưu nhanh và thông báo. | Food/notification repositories. |
| `auth` / `sync` | Auth, ownership, outbox, remote revisions. | Local DB, auth/cloud services. |
| `export` | Chuyển nhật ký snapshot thành CSV. | Diary queries, file service. |

### 10.4. State management và vòng đời

- State bất biến; `AsyncValue` hoặc state class rõ ràng cho các tác vụ async.
- Scanner state: `idle → selecting/capturing → preview → processing → recognized → confirmed`; trạng thái `error/cancelled` có đường quay lại phù hợp.
- Nutrition state: món đã xác nhận, tham chiếu, khẩu phần, kết quả tính và validation.
- Save state: `draft → saving → saved/error`; thao tác retry giữ nguyên operation ID nếu cùng yêu cầu.
- Home và Diary lấy từ repository/provider, invalidate hoặc phát sự kiện thay đổi sau khi transaction thành công.
- Giải phóng camera và buffer; xử lý lifecycle khi background/resume. Không giữ `BuildContext` qua tác vụ async mà không kiểm tra widget còn mounted.
- Nếu người dùng đổi ảnh giữa lúc xử lý, dùng request ID để loại kết quả stale. Hủy logic UI không nhất thiết hủy được native inference; không giải phóng interpreter đang dùng cho một inference còn chạy.

### 10.5. Sequence diagram – từ ảnh đến nhật ký

```mermaid
sequenceDiagram
    actor U as Nguoi dung
    participant V as Flutter View
    participant VM as ViewModel
    participant AI as Recognition Service
    participant FR as Food Repository
    participant NC as Nutrition Calculator
    participant MR as Meal Repository
    participant DB as SQLite
    U->>V: Xac nhan anh
    V->>VM: analyze(image, requestId)
    VM->>AI: preprocess + infer
    AI-->>VM: Top-k / modelVersion
    VM-->>V: Hien thi du doan
    U->>V: Xac nhan mon va gram
    V->>VM: estimate(foodId, weightG)
    VM->>FR: getFood(foodId)
    FR->>DB: Query catalog
    DB-->>FR: Food nutrition reference
    FR-->>VM: Food reference
    VM->>NC: calculate(reference, weightG)
    NC-->>VM: Estimate + missing fields
    VM-->>V: Hien thi dinh duong
    U->>V: Xac nhan luu bua an
    V->>VM: saveMeal(draft, operationId)
    VM->>MR: saveItem(draft, operationId)
    MR->>DB: Transaction insert meal/item
    DB-->>MR: Commit / existing item on retry
    MR-->>VM: Saved item ID
    VM-->>V: Success + refresh diary
```

### 10.6. Backend và phạm vi trách nhiệm

P0 không cần REST API, server AI, đăng nhập hoặc server dinh dưỡng. P1 có thể dùng Firebase làm backend-as-a-service. Nếu triển khai API hoặc Cloud Functions bổ sung, phải đặc tả authentication, authorization, payload validation, rate limits và mã lỗi riêng trước khi đưa vào sản phẩm; không ghi trong README rằng endpoint tồn tại khi chưa triển khai.

---

## 11. Thiết kế AI nhận diện món ăn

### 11.1. Định nghĩa bài toán

Food Image Classification: đầu vào là một ảnh RGB chứa một món ăn chính; đầu ra là danh sách điểm cho K lớp món đã được huấn luyện. Không dự đoán calo trực tiếp từ logits. Không áp dụng classification như object detection trong trường hợp nhiều món.

- Mô hình chính: MobileNetV2, transfer learning từ pretrained weights phù hợp giấy phép.
- Mô hình so sánh tùy chọn: EfficientNetB0 trên cùng split, nhãn và cách đánh giá.
- Phạm vi dự kiến: khoảng 10–21 lớp món ăn Việt Nam, tùy dữ liệu thực tế.
- Định dạng triển khai: `.tflite` và metadata/labels đi kèm.

### 11.2. Dataset và chuẩn bị dữ liệu

Đề xuất giữ **VinaFood21** từ README gốc làm nguồn hình ảnh khởi đầu: [VinaFood21 Dataset](https://github.com/mucithane-uyz/uit-together-dataset/blob/main/VinaFood21.md). Đây là nguồn cần kiểm tra quyền truy cập, giấy phép, nhãn chính thức và split trước khi tải hoặc huấn luyện. Không khẳng định đã có dữ liệu, model pretrained hay quyền tái phân phối.

| Bước | Nội dung | Đầu ra |
| --- | --- | --- |
| 1 | Kiểm tra giấy phép, điều kiện truy cập, provenance, nhãn và chất lượng ảnh. | Dataset manifest, danh sách nhãn hợp lệ. |
| 2 | Lọc ảnh hỏng, ảnh không đúng nhãn, trùng hoặc gần trùng; lưu quy tắc loại bỏ. | Dataset sạch và báo cáo số mẫu/lớp. |
| 3 | Ưu tiên split chính thức; nếu không có, chia stratified 70/15/15 và group ảnh cùng nguồn/đối tượng để giảm leakage. | Train/validation/test manifest cố định. |
| 4 | Chuẩn hóa và resize theo model; augmentation hợp lý chỉ áp dụng trên train. | Pipeline tái lập được. |
| 5 | Kiểm tra mất cân bằng lớp, ảnh thật khác phân bố train, ảnh không có món hoặc món ngoài tập. | Thống kê và tập đánh giá bổ sung ngoài phạm vi. |

Không dùng tập test để chọn ngưỡng, tinh chỉnh model hoặc augmentation. Các ảnh augment từ cùng ảnh gốc không được phân bổ sang tập khác. Ghi lại random seed, dataset version, class mapping và mọi thay đổi split.

### 11.3. Pipeline huấn luyện

```mermaid
flowchart TD
    A[Dataset va manifest] --> B[Lam sach va chia tap]
    B --> T[Train + augmentation]
    B --> V[Validation]
    B --> X[Test giu doc lap]
    T --> C[MobileNetV2 backbone]
    C --> D[Train classification head]
    D --> E[Fine-tune neu can]
    V --> D
    V --> E
    E --> F[Chot model va nguong tren validation]
    F --> G[Danh gia tren test]
    X --> G
    G --> H[Export TensorFlow Lite]
    H --> I[Kiem tra parity va benchmark]
    I --> J[Dong goi Flutter assets]
```

Cấu hình khởi đầu để thử nghiệm, **không phải hyperparameter đã được tối ưu**:

| Tham số | Đề xuất |
| --- | --- |
| Input image | 224 × 224 × 3 nếu dùng cấu hình MobileNetV2 tương ứng. |
| Output | K điểm, softmax nếu head thiết kế theo phân loại đa lớp đơn nhãn. |
| Loss | Sparse categorical cross-entropy nếu nhãn là số nguyên; cấu hình `from_logits` đúng head. |
| Optimizer | Adam, điều chỉnh learning rate theo validation. |
| Batch size | Thử 16 hoặc 32 theo tài nguyên GPU/RAM. |
| Early stopping | Theo metric/loss validation; lưu best checkpoint. |
| Fine-tuning | Unfreeze một phần backbone sau khi train head; dùng learning rate thấp hơn. |
| Augmentation | Thay đổi sáng, crop/rotate nhẹ, flip nếu không làm sai ý nghĩa lớp. |

### 11.4. Đánh giá và so sánh model

| Metric | Mục đích |
| --- | --- |
| Accuracy | Tỷ lệ dự đoán đúng nhãn Top-1 trên tập test. |
| Top-3 Accuracy | Tỷ lệ nhãn đúng xuất hiện trong ba gợi ý, phù hợp luồng xác nhận. |
| Precision/Recall/F1 theo lớp | Phát hiện lớp dễ nhầm, lớp ít mẫu. |
| Macro F1 | Trung bình F1 không trọng số giữa các lớp; hạn chế che lấp lớp yếu. |
| Confusion Matrix | Xác định cặp món có hình dạng gần nhau để điều chỉnh dữ liệu và UX. |
| Model size | Dung lượng file `.tflite` thực tế. |
| Inference latency | Đo warm-up, median/p95, số lần thử và cấu hình điện thoại. |
| End-to-end latency | Thời gian từ xác nhận ảnh đến khi có gợi ý, gồm tiền xử lý và UI. |
| Out-of-distribution evaluation | Thử ảnh không phải món ăn, món mới, ảnh nhiều món; đánh giá lỗi chấp nhận và từ chối theo ngưỡng. |

Mục tiêu kỹ thuật tham khảo: Accuracy và Macro F1 từ 0,80 trở lên; median thời gian suy luận dưới 2 giây trên thiết bị Android đại diện. Đây không phải kết quả đã đạt. Nếu không đạt, báo cáo chỉ số thực tế, hạn chế lớp, cải thiện dữ liệu hoặc điều chỉnh phạm vi một cách minh bạch, không thay đổi split để làm đẹp kết quả.

Mọi model so sánh phải dùng cùng nhãn, tập test, quy trình đánh giá và thiết bị khi đo tốc độ. Chỉ chọn model cuối khi cân bằng được độ chính xác, kích thước và hiệu năng trên mobile.

### 11.5. Model export và hợp đồng inference

Các tệp cần cung cấp:

```text
assets/models/food_model.tflite
assets/models/labels.txt
assets/models/model_metadata.json
```

Ví dụ cấu trúc metadata (giá trị minh họa, phải đồng bộ với model xuất thực tế):

```json
{
  "model_version": "0.1.0-proposed",
  "architecture": "MobileNetV2",
  "input_shape": [1, 224, 224, 3],
  "input_dtype": "float32",
  "color_order": "RGB",
  "resize_policy": "stretch",
  "normalization": "x / 127.5 - 1.0",
  "output_type": "probabilities",
  "num_classes": 3,
  "labels_file": "labels.txt",
  "top_k": 3,
  "confidence_threshold": null
}
```

`num_classes = 3` chỉ để minh họa schema, không phải số lớp của VinaFood21. `confidence_threshold = null` nghĩa là chưa chốt ngưỡng. Khi export, điền đúng shape, dtype, quantization scale/zero point (nếu có), chính sách resize/crop, thứ tự nhãn và phương pháp normalization. Nếu preprocessing được nhúng vào model, không áp dụng thêm lần nữa ở Dart.

### 11.6. Suy luận trên Flutter

1. Load metadata, kiểm tra model và mapping nhãn.
2. Decode ảnh; áp dụng orientation đúng một lần; chuyển sang RGB.
3. Resize/crop theo metadata, chuyển pixel thành tensor đúng dtype/shape.
4. Chạy interpreter, đọc output và giải phóng buffer tạm.
5. Áp dụng softmax chỉ khi output là logits và model contract yêu cầu; không softmax hai lần.
6. Sắp xếp Top-k, ánh xạ label index sang label ID và food ID tương ứng nếu có.
7. Kiểm tra ngưỡng đã chọn từ validation; luôn cho phép sửa/xác nhận.
8. Trả kết quả hoặc lỗi typed cho ViewModel; lưu metadata quét tùy lựa chọn.

Ngưỡng confidence là heuristic, không đảm bảo phát hiện mọi món ngoài tập. Có thể chọn ngưỡng bằng validation và tập negative riêng; không chọn bằng test. Khi chưa có ngưỡng đã kiểm chứng, sử dụng UI hiển thị gợi ý và yêu cầu xác nhận thay vì tự động gắn nhãn chắc chắn.

### 11.7. Tối ưu model và kiểm thử tích hợp

- Export bản float trước làm baseline; nếu thử float16/int8, đo lại Accuracy, Macro F1, kích thước và latency. INT8 cần representative dataset phù hợp.
- So sánh output Keras và TFLite trên cùng bộ ảnh fixture, quy định dung sai phù hợp dtype.
- Kiểm tra class order không thay đổi giữa Python và Dart.
- Đo trên điện thoại thật (cold/warm, bộ nhớ, CPU/delegate, OS, model version); không suy luận tốc độ từ máy training.
- Xử lý model không hợp lệ, label count sai, ảnh lỗi, thiếu file và lỗi native; giữ luồng nhập thủ công.
- Báo cáo dataset, class metrics, confusion matrix, thiết bị và phiên bản model trong `ml/reports/`.

---

## 12. Ước lượng thành phần dinh dưỡng

### 12.1. Nguyên tắc và nguồn

AI chỉ gợi ý **loại món ăn**. Để tính dinh dưỡng cần xác nhận đúng món/dạng chế biến, giá trị dinh dưỡng tham chiếu và khối lượng phần ăn được. Nguồn đề xuất từ README gốc gồm bảng thành phần thực phẩm Việt Nam hoặc [USDA FoodData Central](https://fdc.nal.usda.gov/). Cần thu thập, đối chiếu đúng thực phẩm, trạng thái sống/chín, đơn vị, giấy phép, phiên bản và ngày truy cập trước khi đưa vào danh mục.

Mỗi nguồn có thể cung cấp:

- Giá trị trực tiếp của món trên 100 g phần ăn được.
- Giá trị theo khẩu phần có khối lượng xác định, có thể quy đổi về 100 g.
- Dữ liệu nguyên liệu và công thức có định lượng, khối lượng thành phẩm để ước lượng món hỗn hợp.
- Dữ liệu người dùng nhập, ghi rõ là tự nhập, không được coi là nguồn đã kiểm chứng.

Không lấy dữ liệu của nguyên liệu đơn lẻ làm dữ liệu của món hỗn hợp nếu không có phương pháp và giả định rõ ràng. Không tự gán giá trị cho món có tên gần giống nhưng công thức khác.

### 12.2. Công thức

Với mỗi chất dinh dưỡng `N`:

```text
N_portion = weight_g * N_per_100g / 100
```

Trong đó:

- `weight_g`: khối lượng khẩu phần ăn được, đơn vị gram, lớn hơn 0.
- `N_per_100g`: năng lượng (kcal) hoặc chất dinh dưỡng (g) trên 100 g.
- `N_portion`: năng lượng hoặc chất dinh dưỡng ước tính trong khẩu phần.

Nếu nguồn cho `N_serving` trên một khẩu phần có khối lượng `serving_g` hợp lệ:

```text
N_per_100g = N_serving * 100 / serving_g
```

Không quy đổi `ml` sang `g` khi không có khối lượng riêng hoặc dữ liệu khẩu phần tương ứng. Đơn vị kcal được hiển thị nhất quán; nếu nhận kJ từ nguồn, chỉ đổi theo hệ số 1 kcal = 4,184 kJ và lưu đơn vị gốc trong metadata nguồn.

### 12.3. Ví dụ tính toán (fixture)

Giả sử dữ liệu trên 100 g là 110 kcal, 7 g protein, 12 g carbohydrate và 3,6 g chất béo. Với khẩu phần 400 g:

| Thành phần | Công thức | Kết quả |
| --- | --- | --- |
| Năng lượng | 400 × 110 / 100 | 440 kcal |
| Protein | 400 × 7 / 100 | 28 g |
| Carbohydrate | 400 × 12 / 100 | 48 g |
| Chất béo | 400 × 3,6 / 100 | 14,4 g |

Đây là dữ liệu giả định để kiểm tra logic, không phải thông tin dinh dưỡng đã xác minh của món thật. Không đóng gói fixture như dữ liệu production.

### 12.4. Món hỗn hợp và dữ liệu thiếu

Nếu có dữ liệu từng nguyên liệu và khối lượng thành phẩm, có thể ước lượng đơn giản:

```text
N_recipe = sum(weight_ingredient_i * N_i_per_100g / 100)
N_recipe_per_100g = N_recipe * 100 / finished_recipe_weight_g
```

Phương pháp trên chỉ là ước tính; cần ghi rõ giả định về phần ăn được, hao hụt trong chế biến, dầu hấp thụ và nước. Không suy ra chính xác lượng nguyên liệu từ một ảnh. Nếu dữ liệu nguyên liệu thiếu, đánh dấu chất tương ứng là thiếu hoặc chỉ báo tổng phần đã biết.

### 12.5. Tổng hợp nhật ký và biểu đồ

```text
known_daily_kcal = sum(item.kcal for items with known kcal)
unknown_kcal_items = count(items with null kcal)
```

Tổng hợp riêng từng chất; mỗi chỉ số có số lượng bản ghi thiếu độc lập. Bữa ăn có nhiều món là tổng các mục đã lưu, không phải tổng các dự đoán AI. Giá trị trung bình = tổng phần biết trên các ngày có dữ liệu tương ứng / số ngày đó; phải hiển thị số ngày và số mục thiếu. Không sử dụng ngày không ghi nhận làm mẫu số mặc định.

Để biểu diễn **cơ cấu năng lượng macro** trên các mục có đủ protein, carb và fat:

```text
protein_energy = protein_g * 4
carbs_energy = carbs_g * 4
fat_energy = fat_g * 9
macro_energy = protein_energy + carbs_energy + fat_energy
macro_share = macro_component_energy / macro_energy * 100
```

Chỉ hiển thị tỷ lệ khi `macro_energy > 0`. Đây là tỷ lệ ước tính năng lượng từ macro theo hệ số quy ước, không đồng nhất bắt buộc với tổng kcal nguồn do làm tròn, chất xơ và thành phần khác. Không tự thay kcal nguồn bằng công thức macro; nếu tính từ macro do thiếu kcal, phải là phương pháp được ghi rõ, không mặc định trong P0.

### 12.6. Validation và làm tròn

| Dữ liệu | Kiểm tra |
| --- | --- |
| Khẩu phần | Hữu hạn, lớn hơn 0; giới hạn UI kỹ thuật cấu hình được, cho nhập tay và giải thích khi vượt. |
| kcal/macro | `null` hoặc hữu hạn, không âm; dữ liệu bất thường cần review, không tự sửa. |
| Food mapping | Nhãn AI ánh xạ bằng ID ổn định; nếu không có food record, chuyển sang thư viện. |
| Nguồn | Bản ghi seed cần nguồn, phiên bản và loại phương pháp; bản tự nhập cần marker riêng. |
| Làm tròn | UI kcal có thể hiển thị số nguyên, macro 1 chữ số thập phân; lưu giá trị chưa làm tròn và tổng trước khi format. |
| Thiếu dữ liệu | Dùng dấu gạch ngang và giải thích; không thay `null` bằng 0. |

---

## 13. Thiết kế cơ sở dữ liệu

### 13.1. Chiến lược lưu trữ

- Dùng JSON có phiên bản làm seed danh mục; import vào SQLite trong transaction khi cài đặt hoặc cập nhật. Không duy trì hai nguồn sự thật riêng cho cùng danh mục đang hoạt động.
- SQLite quản lý dữ liệu cục bộ. Bật foreign keys trên mỗi kết nối, dùng migration theo schema version, kiểm tra dữ liệu và rollback khi lỗi.
- Tạo một profile Guest UUID ở lần mở đầu; tài khoản P1 có local profile riêng với `remote_uid` tùy chọn.
- Mọi bảng dữ liệu cá nhân phải lọc theo profile hiện tại. ID là UUID/string ổn định, không dùng tên món hoặc email làm khóa chính.
- Lưu timestamp UTC ở định dạng nhất quán (ví dụ epoch milliseconds) và `local_date` dạng `YYYY-MM-DD` theo múi giờ đã xác nhận lúc ghi nhận. Sửa thời điểm cập nhật cả ngày địa phương và offset.
- Tệp ảnh lưu trong app-private directory, DB chỉ lưu đường dẫn tương đối. Dọn ảnh không còn tham chiếu; không dùng BLOB lớn nếu không cần.

### 13.2. ERD đề xuất

```mermaid
erDiagram
    PROFILES ||--o{ MEALS : owns
    PROFILES ||--o{ SCAN_HISTORY : owns
    PROFILES ||--o{ DAILY_GOALS : defines
    PROFILES ||--o{ FAVORITES : saves
    PROFILES ||--o{ REMINDERS : sets
    PROFILES ||--o{ SYNC_OUTBOX : queues
    PROFILES ||--o{ FOODS : creates_custom
    MEALS ||--|{ MEAL_ITEMS : contains
    FOODS ||--o{ MEAL_ITEMS : referenced_by
    FOODS ||--o{ FOOD_NUTRIENTS : has_versions
    NUTRITION_SOURCES ||--o{ FOOD_NUTRIENTS : provides
    FOODS ||--o{ FAVORITES : selected
    SCAN_HISTORY o|--o{ MEAL_ITEMS : may_origin
    FOODS o|--o{ SCAN_HISTORY : confirmed_food
    PROFILES ||--|| SETTINGS : configures
```

Quan hệ `PROFILES – FOODS` chỉ áp dụng món tự tạo; món danh mục dùng `owner_profile_id = null`. Quan hệ `SCAN_HISTORY – MEAL_ITEMS` là tùy chọn; xóa scan đặt khóa liên kết thành null và giữ snapshot. Nếu một món có lịch sử, ưu tiên soft-disable danh mục thay vì xóa vật lý.

### 13.3. Data dictionary

**`profiles`**

| Trường | Kiểu / ràng buộc | Ý nghĩa |
| --- | --- | --- |
| `id` | TEXT PK | UUID hồ sơ local. |
| `remote_uid` | TEXT UNIQUE NULL | UID xác thực nếu có tài khoản; không dùng làm mật khẩu. |
| `display_name` | TEXT NULL | Tên hiển thị tùy chọn. |
| `created_at_ms`, `updated_at_ms` | INTEGER NOT NULL | Thời gian UTC. |

**`foods`**

| Trường | Kiểu / ràng buộc | Ý nghĩa |
| --- | --- | --- |
| `id` | TEXT PK | Food ID ổn định. |
| `owner_profile_id` | TEXT FK NULL → profiles | Null: catalog; khác null: món tự tạo. |
| `name` | TEXT NOT NULL | Tên hiển thị tiếng Việt. |
| `search_name` | TEXT NOT NULL | Tên chuẩn hóa tìm kiếm không dấu. |
| `label` | TEXT NULL | Label ID AI; unique trong catalog nếu ánh xạ 1–1 ở P0. |
| `category`, `preparation` | TEXT NULL | Nhóm món và dạng chế biến. |
| `image_asset` | TEXT NULL | Ảnh minh họa được phép sử dụng. |
| `is_active` | INTEGER NOT NULL | 1/0; món ẩn không làm mất nhật ký cũ. |

**`nutrition_sources`**

| Trường | Kiểu / ràng buộc | Ý nghĩa |
| --- | --- | --- |
| `id` | TEXT PK | ID nguồn hoặc phương pháp. |
| `name` | TEXT NOT NULL | Tên bảng/thực phẩm/nguồn. |
| `url_or_reference` | TEXT NULL | URL, mã thực phẩm, trang hoặc tham chiếu. |
| `source_version`, `accessed_at` | TEXT NULL | Phiên bản và ngày truy cập. |
| `method` | TEXT NOT NULL | `direct`, `converted`, `recipe_estimate`, `user_entered`. |
| `notes`, `license_note` | TEXT NULL | Giả định, đơn vị gốc, lưu ý sử dụng. |

**`food_nutrients`**

| Trường | Kiểu / ràng buộc | Ý nghĩa |
| --- | --- | --- |
| `id` | TEXT PK | ID bản tham chiếu dinh dưỡng. |
| `food_id` | TEXT FK NOT NULL → foods | Món tương ứng. |
| `source_id` | TEXT FK NOT NULL → nutrition_sources | Nguồn/phương pháp. |
| `data_version` | TEXT NOT NULL | Phiên bản dữ liệu. |
| `calories_per_100g` | REAL NULL CHECK >= 0 | kcal trên 100 g. |
| `protein_per_100g` | REAL NULL CHECK >= 0 | g trên 100 g. |
| `carbs_per_100g` | REAL NULL CHECK >= 0 | g trên 100 g. |
| `fat_per_100g` | REAL NULL CHECK >= 0 | g trên 100 g. |
| `default_portion_g` | REAL NULL CHECK > 0 | Khẩu phần tham khảo có nguồn. |
| `is_current` | INTEGER NOT NULL | 1/0; chỉ một phiên bản current mỗi food. |

**`meals`**

| Trường | Kiểu / ràng buộc | Ý nghĩa |
| --- | --- | --- |
| `id` | TEXT PK | ID bữa. |
| `profile_id` | TEXT FK NOT NULL → profiles | Chủ sở hữu. |
| `meal_type` | TEXT NOT NULL CHECK enum | breakfast/lunch/dinner/snack. |
| `eaten_at_ms` | INTEGER NOT NULL | Thời điểm ăn UTC. |
| `local_date` | TEXT NOT NULL | Ngày ăn theo local timezone của bản ghi. |
| `tz_offset_min` | INTEGER NOT NULL | Offset tại thời điểm xác nhận. |
| `note` | TEXT NULL | Ghi chú. |
| `created_at_ms`, `updated_at_ms` | INTEGER NOT NULL | Audit timestamps. |

**`meal_items`**

| Trường | Kiểu / ràng buộc | Ý nghĩa |
| --- | --- | --- |
| `id` | TEXT PK | ID mục món ăn. |
| `meal_id` | TEXT FK NOT NULL → meals | Bữa chứa món, cascade khi xóa bữa. |
| `food_id` | TEXT FK NULL → foods | Tham chiếu món; snapshot vẫn đủ nếu món bị xóa. |
| `scan_id` | TEXT FK NULL → scan_history | Nguồn quét tùy chọn, SET NULL khi xóa scan. |
| `operation_id` | TEXT UNIQUE NOT NULL | Khóa chống lưu lặp. |
| `food_name_snapshot` | TEXT NOT NULL | Tên món tại thời điểm lưu. |
| `weight_g` | REAL NOT NULL CHECK > 0 | Khối lượng xác nhận. |
| `kcal100_snapshot`, `protein100_snapshot`, `carbs100_snapshot`, `fat100_snapshot` | REAL NULL CHECK >= 0 | Tham chiếu dinh dưỡng tại thời điểm lưu. |
| `kcal`, `protein_g`, `carbs_g`, `fat_g` | REAL NULL CHECK >= 0 | Kết quả theo khẩu phần. |
| `source_snapshot_json` | TEXT NOT NULL | Tên nguồn, method, version, notes; không phụ thuộc source hiện tại. |
| `input_method` | TEXT NOT NULL | `scan`, `library`, `manual`. |
| `created_at_ms`, `updated_at_ms` | INTEGER NOT NULL | Audit timestamps. |

**`scan_history`**

| Trường | Kiểu / ràng buộc | Ý nghĩa |
| --- | --- | --- |
| `id` | TEXT PK | ID lần quét. |
| `profile_id` | TEXT FK NOT NULL → profiles | Chủ sở hữu. |
| `image_path` | TEXT NULL | Đường dẫn tương đối khi có đồng ý lưu. |
| `predictions_json` | TEXT NOT NULL | Top-k label ID và điểm (hoặc danh sách rỗng nếu lỗi). |
| `confirmed_food_id` | TEXT FK NULL → foods | Món được người dùng xác nhận nếu có. |
| `confirmed_name_snapshot` | TEXT NULL | Tên món khi xác nhận. |
| `model_version` | TEXT NOT NULL | Phiên bản model. |
| `status` | TEXT NOT NULL | `recognized`, `uncertain`, `failed`, `confirmed`. |
| `created_at_ms` | INTEGER NOT NULL | Thời điểm quét. |

**`daily_goals`, `favorites`, `reminders`, `settings` và `sync_outbox`**

| Bảng | Trường chính | Ràng buộc / ghi chú |
| --- | --- | --- |
| `daily_goals` | `id`, `profile_id`, `effective_date`, `kcal_target`, `protein_target_g`, `carbs_target_g`, `fat_target_g`, `enabled` | UNIQUE(profile_id, effective_date); target > 0 hoặc null; chọn bản có ngày hiệu lực mới nhất không sau ngày xem. |
| `favorites` | `profile_id`, `food_id`, `preferred_weight_g`, `created_at_ms` | PK(profile_id, food_id); chỉ truy cập món catalog hoặc món cùng hồ sơ. |
| `reminders` | `id`, `profile_id`, `meal_type`, `local_time`, `weekdays`, `enabled`, `notification_ids_json` | Lịch P1, giờ hợp lệ, chỉ nhắc cho hồ sơ đang được cấu hình. |
| `settings` | `profile_id`, `theme_mode`, `locale`, `save_scan_history`, `save_scan_images`, `onboarding_done`, `sync_enabled` | PK/FK profile_id; cài đặt ảnh mặc định tắt; sync mặc định tắt. |
| `sync_outbox` | `id`, `profile_id`, `entity_type`, `entity_id`, `operation`, `payload_json`, `base_revision`, `status`, `attempt_count`, `created_at_ms`, `last_error_code` | P1; operation upsert/delete, ID mutation duy nhất, status pending/processing/conflict/failed; không chứa token. |

P1 cần bổ sung `remote_revision` hoặc bảng metadata đồng bộ tương đương cho entity được sync, và bảng tombstone chứa ID, profile, entity type, revision và thời điểm xóa. Đây là phần mở rộng schema, không bắt buộc tạo trong P0.

### 13.4. DDL minh họa – các bảng nhật ký trọng tâm

Đoạn dưới chỉ minh họa phần nhật ký, giả định `profiles`, `foods` và `scan_history` đã được tạo bằng migration trước. Không phải migration hoàn chỉnh để chạy độc lập.

```sql
PRAGMA foreign_keys = ON;

CREATE TABLE meals (
    id TEXT PRIMARY KEY NOT NULL,
    profile_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    meal_type TEXT NOT NULL CHECK (meal_type IN ('breakfast','lunch','dinner','snack')),
    eaten_at_ms INTEGER NOT NULL,
    local_date TEXT NOT NULL,
    tz_offset_min INTEGER NOT NULL,
    note TEXT,
    created_at_ms INTEGER NOT NULL,
    updated_at_ms INTEGER NOT NULL
);

CREATE TABLE meal_items (
    id TEXT PRIMARY KEY NOT NULL,
    meal_id TEXT NOT NULL REFERENCES meals(id) ON DELETE CASCADE,
    food_id TEXT REFERENCES foods(id) ON DELETE SET NULL,
    scan_id TEXT REFERENCES scan_history(id) ON DELETE SET NULL,
    operation_id TEXT NOT NULL UNIQUE,
    food_name_snapshot TEXT NOT NULL,
    weight_g REAL NOT NULL CHECK (weight_g > 0),
    kcal100_snapshot REAL CHECK (kcal100_snapshot >= 0),
    protein100_snapshot REAL CHECK (protein100_snapshot >= 0),
    carbs100_snapshot REAL CHECK (carbs100_snapshot >= 0),
    fat100_snapshot REAL CHECK (fat100_snapshot >= 0),
    kcal REAL CHECK (kcal >= 0),
    protein_g REAL CHECK (protein_g >= 0),
    carbs_g REAL CHECK (carbs_g >= 0),
    fat_g REAL CHECK (fat_g >= 0),
    source_snapshot_json TEXT NOT NULL,
    input_method TEXT NOT NULL CHECK (input_method IN ('scan','library','manual')),
    created_at_ms INTEGER NOT NULL,
    updated_at_ms INTEGER NOT NULL
);

CREATE INDEX idx_meals_profile_date ON meals(profile_id, local_date);
CREATE INDEX idx_meal_items_meal ON meal_items(meal_id);
```

Ràng buộc sở hữu profile xuyên bảng (món custom và scan phải cùng profile với meal) được kiểm tra trong repository transaction hoặc bằng trigger/ràng buộc bổ sung; khóa ngoại đơn lẻ không đảm bảo điều này. Không thay `NULL` bằng 0 khi insert.

### 13.5. Query tổng ngày

```sql
SELECT
    m.local_date,
    COUNT(mi.id) AS item_count,
    SUM(mi.kcal) AS known_kcal,
    SUM(mi.protein_g) AS known_protein_g,
    SUM(mi.carbs_g) AS known_carbs_g,
    SUM(mi.fat_g) AS known_fat_g,
    SUM(CASE WHEN mi.kcal IS NULL THEN 1 ELSE 0 END) AS unknown_kcal_items,
    SUM(CASE WHEN mi.protein_g IS NULL THEN 1 ELSE 0 END) AS unknown_protein_items,
    SUM(CASE WHEN mi.carbs_g IS NULL THEN 1 ELSE 0 END) AS unknown_carbs_items,
    SUM(CASE WHEN mi.fat_g IS NULL THEN 1 ELSE 0 END) AS unknown_fat_items
FROM meals m
JOIN meal_items mi ON mi.meal_id = m.id
WHERE m.profile_id = ? AND m.local_date BETWEEN ? AND ?
GROUP BY m.local_date
ORDER BY m.local_date;
```

Query chỉ trả ngày có mục. UI cần tạo dải ngày hiển thị và đánh dấu ngày chưa ghi nhận, không dùng giá trị 0 thay thế. Truy vấn theo profile bắt buộc. Dùng query parameter thay vì nối SQL từ dữ liệu người dùng.

### 13.6. Migration, integrity và xóa dữ liệu

- Dùng schema version, `onCreate` và `onUpgrade`; không xóa DB để xử lý upgrade lỗi.
- Seed import idempotent theo ID/version, kiểm tra numeric values và foreign keys trước khi commit.
- Tạo unique index cho `(food_id, data_version)` nếu chính sách một bản mỗi phiên bản; partial unique index cho `is_current = 1` khi SQLite hỗ trợ tương thích.
- Lưu meal + item + outbox (nếu sync bật) trong cùng transaction; retry kiểm tra operation ID.
- Khi xóa hồ sơ, xác định danh sách tệp ảnh cần xóa và cascade dữ liệu thuộc hồ sơ; không xóa seed catalog dùng chung.
- Kiểm thử DB migration từ phiên bản trước, kiểm tra khóa ngoại, tổng hợp và các tình huống mất dữ liệu khi lỗi giữa transaction.

---

## 14. Hợp đồng dữ liệu và dịch vụ

### 14.1. Mẫu dữ liệu danh mục

Ví dụ file seed `assets/data/nutrition.json`. Bản ghi dưới đây chỉ là fixture, phải thay bằng nguồn thực tế trước khi phát hành:

```json
{
  "data_version": "fixture-v1",
  "foods": [
    {
      "id": "fixture_food_001",
      "label": "fixture_label_001",
      "name": "Mon minh hoa",
      "preparation": "example_only",
      "calories_per_100g": 110,
      "protein_per_100g": 7,
      "carbs_per_100g": 12,
      "fat_per_100g": 3.6,
      "default_portion_g": 400,
      "source": {
        "id": "fixture_source",
        "name": "Synthetic test fixture",
        "method": "user_entered",
        "source_version": "fixture-v1",
        "notes": "Not verified nutrition data; test only"
      }
    }
  ]
}
```

Seed parser chuyển nguồn, món và dinh dưỡng vào các bảng tương ứng. Từ chối bản ghi thiếu ID, trùng mapping ngoài quy tắc hoặc số không hợp lệ. Không sử dụng fixture làm mặc định production.

### 14.2. Domain model và kiểu dữ liệu

| Model | Trường trọng tâm |
| --- | --- |
| `Food` | id, label, name, ownerProfileId, preparation, isActive |
| `NutritionReference` | foodId, dataVersion, kcal100, protein100, carbs100, fat100, defaultPortionG, source |
| `FoodPrediction` | labelId, displayName, score, foodId nullable |
| `RecognitionResult` | scan/request ID, modelVersion, predictions, uncertainty status |
| `NutritionEstimate` | weightG, kcal, proteinG, carbsG, fatG, reference snapshot, missingFields |
| `MealDraft` | profileId, optional mealId/scanId, food/reference, weightG, date/time, type, operationId |
| `Meal` / `MealItem` | ID, ownership via meal, time/type, nutrition snapshot, audit timestamps |
| `DailySummary` | date, itemCount, known totals, missing counters, goal optional |
| `DailyGoal` | profileId, effectiveDate, nullable targets, enabled |
| `AppFailure` | errorCode, safeMessage, retryable |

Nullable numeric fields biểu diễn thiếu dữ liệu, không dùng sentinel -1. DTO chỉ phục vụ serialization; domain model có validator/invariant. Hợp đồng JSON cần version nếu thay đổi format.

### 14.3. Service/repository interface dự kiến

```dart
abstract interface class RecognitionService {
  Future<RecognitionResult> recognize(String imagePath);
  Future<void> close();
}

abstract interface class FoodRepository {
  Future<List<Food>> search(String query, String profileId);
  Future<NutritionReference?> getCurrentNutrition(String foodId, String profileId);
  Future<String> saveCustomFood(CustomFoodDraft draft);
}

abstract interface class NutritionCalculator {
  NutritionEstimate estimate(NutritionReference reference, double weightG);
}

abstract interface class MealRepository {
  Future<String> saveItem(MealDraft draft);
  Future<void> updateItem(String profileId, String itemId, MealItemPatch patch);
  Future<void> deleteItem(String profileId, String itemId);
  Future<List<DailySummary>> getSummaries(
    String profileId, String fromDate, String toDate,
  );
}
```

Đây là interface minh họa cho cấu trúc code; các class được tham chiếu phải được định nghĩa trong dự án trước khi biên dịch. `saveItem` lấy operation ID trong draft và trả item ID đã tạo hoặc item ID hiện có khi retry. `profileId` phải được kiểm tra đối với mọi truy cập dữ liệu cá nhân. Các lỗi domain/service phải chuyển thành `AppFailure` hoặc exception typed, không trộn exception native trực tiếp vào UI.

### 14.4. Danh mục mã lỗi dự kiến

| Mã lỗi | Tình huống | Hành động UI |
| --- | --- | --- |
| `CAMERA_PERMISSION_DENIED` | Chưa cấp quyền camera. | Giải thích, mở cài đặt nếu phù hợp hoặc chọn ảnh. |
| `IMAGE_INVALID` | Không giải mã được ảnh. | Chọn lại/chụp lại. |
| `MODEL_UNAVAILABLE` | Model, labels hoặc metadata thiếu/không tương thích. | Thử lại hoặc thêm thủ công. |
| `INFERENCE_FAILED` | Lỗi thực thi model. | Thử ảnh khác, retry, nhập thủ công. |
| `FOOD_NOT_FOUND` | Không ánh xạ được nhãn sang món. | Tìm món hoặc nhập tùy chỉnh. |
| `NUTRITION_MISSING` | Thiếu dữ liệu một hoặc nhiều chất. | Hiển thị phần thiếu; xác nhận trước khi lưu. |
| `INVALID_PORTION` | Khối lượng không hợp lệ. | Đánh dấu trường và yêu cầu sửa. |
| `DATABASE_WRITE_FAILED` | Transaction không commit. | Giữ draft, thử lại. |
| `PROFILE_MISMATCH` | Dữ liệu không thuộc hồ sơ hiện tại. | Chặn thao tác; tải lại hồ sơ đúng. |
| `AUTH_FAILED` | Không xác thực được (P1). | Thông báo an toàn và hướng dẫn đăng nhập. |
| `SYNC_OFFLINE` | Không kết nối khi sync (P1). | Giữ pending, không ảnh hưởng dữ liệu local. |
| `SYNC_CONFLICT` | Remote revision thay đổi (P1). | Hiển thị lựa chọn giữ local/remote, không ghi đè âm thầm. |
| `EXPORT_FAILED` | Không tạo hoặc lưu được CSV (P1). | Thông báo và cho thử lại. |

---

## 15. Offline, tài khoản và đồng bộ

### 15.1. Ma trận khả dụng

| Tính năng | Offline Guest | Offline Account | Online Account (P1) |
| --- | --- | --- | --- |
| Chụp ảnh, chọn ảnh, AI | Có | Có | Có |
| Thư viện, ước lượng, nhật ký | Có | Có với dữ liệu local | Có |
| Dashboard, thống kê, mục tiêu | Có theo tính năng đã triển khai | Có | Có |
| Lịch sử, yêu thích, local reminder | Có | Có | Có |
| Xuất CSV | Có nếu đã triển khai P1 | Có | Có |
| Đăng ký, đăng nhập lần đầu, reset password | Không | Không | Có |
| Đồng bộ dữ liệu mới | Không áp dụng | Chờ mạng nếu đã bật | Có, cần xác thực hợp lệ |
| Xóa tài khoản cloud | Không áp dụng | Chưa hoàn tất khi offline | Có nếu quy trình xóa đã triển khai |

Nếu thiết bị chưa từng tải dữ liệu của tài khoản, không khẳng định có toàn bộ lịch sử remote khi offline. P0 hoạt động sau khi model/catalog được đóng gói đầy đủ và DB đã khởi tạo thành công.

### 15.2. Cloud model P1 (đề xuất)

```text
users/{uid}
users/{uid}/meals/{mealId}
users/{uid}/mealItems/{itemId}
users/{uid}/customFoods/{foodId}
users/{uid}/goals/{goalId}
users/{uid}/favorites/{foodId}
users/{uid}/settings/preferences
users/{uid}/mutationReceipts/{mutationId}
users/{uid}/tombstones/{entityKey}
```

- Cloud chỉ chứa dữ liệu người dùng chọn sync. Catalog seed và model không cần sao lưu mỗi người dùng.
- `mealItems` có `mealId`, owner thông qua đường dẫn UID, snapshot và revision. Cần đảm bảo toàn vẹn giữa meal/item bằng transaction hoặc batch cùng yêu cầu và validation thích hợp.
- Để xóa nhiều món/bữa, sử dụng transaction/batch trong giới hạn dịch vụ hoặc quy trình server có checkpoint. Không coi xóa document cha là tự xóa mọi subcollection.
- Auth UID xác định quyền. Security Rules phải chặn truy cập UID khác, kiểm tra field/schema/kiểu/ràng buộc cần thiết và các thay đổi revision; không chỉ ẩn UI.

### 15.3. Luồng sync đề xuất

```mermaid
flowchart LR
    A[Local write] --> B[SQLite transaction + outbox]
    B --> C[Pending]
    C --> D{Online va Auth hop le?}
    D -->|Khong| C
    D -->|Co| E[Send mutation ID + base revision]
    E --> F{Remote result}
    F -->|Accepted| G[Update revision and remove outbox]
    F -->|Retryable| C
    F -->|Conflict| H[Keep local and show conflict]
    H --> I[User resolves]
    I --> C
    G --> J[Pull remote changes into local DB]
```

- Server revision/transaction được dùng để phát hiện xung đột, không tin vào thứ tự đồng hồ client đơn thuần.
- Mutation receipt được ghi cùng transaction cập nhật remote để retry cùng mutation ID không tạo dữ liệu trùng. Không áp dụng retry tự động cho lỗi quyền hoặc validation.
- Khi online lại, xử lý outbox theo thứ tự phụ thuộc (tạo meal trước item, xóa item/bữa theo chính sách), dùng backoff với lỗi tạm thời.
- Khi nhận thay đổi remote, áp dụng vào SQLite trong transaction; không ghi đè bản local đang có mutation pending nếu revision không khớp.
- Tombstone bảo toàn việc xóa qua retry và pull; quy định retention sau khi các thiết bị liên quan đã đồng bộ hoặc có chiến lược reconciliation.
- Nếu Firestore SDK có bộ nhớ offline, tránh duy trì hai hàng đợi ghi độc lập không kiểm soát: chọn một quy trình sync chủ đạo, kiểm tra bằng integration test khi mất mạng và khởi động lại.

### 15.4. Quyền riêng tư và tài khoản

- Mặc định dùng Guest; không bắt buộc nhập email, tên thật hoặc dữ liệu sức khỏe để nhận diện món.
- Cấu hình Firebase chỉ khi triển khai P1; không commit service-account key hoặc server secret. Client Firebase config không thay thế Security Rules.
- Khi người dùng đăng xuất, ngừng sync, tách dữ liệu local của tài khoản, giữ hoặc xóa bản local theo lựa chọn rõ ràng; không hiển thị dữ liệu tài khoản trước trong Guest.
- Khi xóa tài khoản, yêu cầu re-auth nếu cần; xử lý xóa cloud documents, subcollections và Auth theo quy trình có thể retry và xác minh. Giữ phiên xác thực/quy trình server cần thiết cho cleanup; không báo đã xóa toàn bộ nếu một bước thất bại.
- Ảnh không đồng bộ mặc định. Nếu sau này có Cloud Storage, cần quyền riêng, access rules, chính sách retention, xóa và review dữ liệu ảnh.

---
## 16. Yêu cầu phi chức năng

Các yêu cầu dưới đây là mục tiêu thiết kế và nghiệm thu, chưa phải kết quả đo lường. Khi chọn thiết bị kiểm thử, ghi rõ model máy, OS, RAM, build mode và phiên bản ứng dụng.

| Mã | Nhóm | Yêu cầu và cách kiểm tra |
| --- | --- | --- |
| NFR01 | Hiệu năng AI | Mục tiêu median inference dưới 2 giây trên thiết bị Android đại diện; đo cold/warm và p95, phân biệt thời gian suy luận với end-to-end. |
| NFR02 | Phản hồi UI | Hiển thị loading sớm khi xử lý ảnh/model; thao tác cuộn/điều hướng không bị khóa bởi I/O hoặc inference. Đo bằng profile build. |
| NFR03 | Bộ nhớ | Giải phóng camera, interpreter và ảnh tạm; chạy chuỗi ít nhất 20 lần quét thử nghiệm, kiểm tra crash và dấu hiệu tăng bộ nhớ bất thường. |
| NFR04 | Offline | Cài đặt đủ assets, bật airplane mode, khởi động và hoàn thành luồng F01–F12; không phát sinh yêu cầu Internet bắt buộc. |
| NFR05 | Độ tin cậy dữ liệu | Transaction nguyên tử, foreign keys và chống lưu lặp; test rollback, restart, migration và dữ liệu trùng. |
| NFR06 | Chính xác tính toán | Unit test công thức, nullable fields, đơn vị, tổng hợp, làm tròn và chỉnh khẩu phần. |
| NFR07 | Bảo mật | Phân tách profile, query parameter, không lưu mật khẩu/token vào log; test chặn truy cập UID khác nếu có cloud. |
| NFR08 | Quyền riêng tư | Không upload ảnh mặc định; xin quyền theo mục đích, có thao tác xóa và thông tin dữ liệu nguồn. Kiểm tra request mạng và tệp sau xóa. |
| NFR09 | Khả năng sử dụng | Luồng quét đến kết quả rõ ràng; có nhập thủ công, retry và empty state. Thử nghiệm với người dùng mục tiêu và ghi nhận vấn đề. |
| NFR10 | Accessibility | Hỗ trợ text scaling, label cho thao tác icon, tương phản, biểu đồ có mô tả; kiểm thử TalkBack và VoiceOver nếu có iOS. |
| NFR11 | Tương thích | Android là nền tảng nghiệm thu ban đầu. Xác định minimum OS sau kiểm tra plugin; test trên ít nhất thiết bị thật và emulator, bổ sung iOS nếu có môi trường. |
| NFR12 | Maintainability | Module hóa, dependency injection, lint, README và test cho logic trọng tâm; không hardcode đường dẫn máy cá nhân. |
| NFR13 | Tái lập AI | Lưu dataset manifest, split, label order, preprocessing, seed, phiên bản thư viện, model hash và báo cáo metric. |
| NFR14 | Localization | Tiếng Việt có dấu, số/ngày theo locale, lưu dữ liệu bằng kiểu chuẩn; không dùng chuỗi dịch làm ID nghiệp vụ. |
| NFR15 | Observability | Lỗi có error code, thông tin debug tối thiểu; log release không chứa ảnh, nhật ký, thông tin đăng nhập hoặc dữ liệu nhạy cảm. |

---

## 17. Cấu trúc thư mục

Cấu trúc Feature-first dưới đây là đề xuất thống nhất cho đội phát triển; các thư mục P1/P2 chỉ tạo khi bắt đầu triển khai tính năng.

```text
CleanFoodAI/
├── android/
├── ios/
├── assets/
│   ├── images/
│   ├── models/
│   │   ├── food_model.tflite
│   │   ├── labels.txt
│   │   └── model_metadata.json
│   └── data/
│       ├── nutrition.json
│       └── catalog_metadata.json
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── config/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── routes/
│   │   ├── theme/
│   │   └── utils/
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── services/
│   ├── data/
│   │   ├── models/
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── migrations/
│   │   │   └── dao/
│   │   ├── datasources/
│   │   │   ├── local/
│   │   │   └── remote/              # P1
│   │   ├── repositories/
│   │   └── services/
│   │       ├── image_preprocessor.dart
│   │       ├── recognition_service_impl.dart
│   │       ├── nutrition_calculator_impl.dart
│   │       └── media_storage_service.dart
│   ├── features/
│   │   ├── splash/
│   │   ├── onboarding/
│   │   ├── home/
│   │   ├── capture/
│   │   ├── recognition/
│   │   ├── nutrition/
│   │   ├── food_library/
│   │   ├── diary/
│   │   ├── scan_history/
│   │   ├── goals/
│   │   ├── profile/
│   │   ├── settings/
│   │   ├── analytics/               # P1
│   │   ├── favorites/               # P1
│   │   ├── reminders/               # P1
│   │   ├── export/                  # P1
│   │   ├── auth/                    # P1
│   │   └── sync/                    # P1
│   └── shared/
│       ├── providers/
│       └── widgets/
├── ml/
│   ├── README.md
│   ├── requirements.txt
│   ├── configs/
│   ├── scripts/
│   │   ├── prepare_dataset.py
│   │   ├── train.py
│   │   ├── evaluate.py
│   │   └── export_tflite.py
│   ├── manifests/
│   └── reports/
├── test/
│   ├── unit/
│   ├── widget/
│   └── fixtures/
├── integration_test/
├── docs/
│   ├── requirements.md
│   ├── design/
│   ├── data_sources.md
│   ├── decisions/
│   ├── test_report.md
│   └── demo_script.md
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

Mỗi feature có thể gồm `views/`, `viewmodels/`, `widgets/` và `usecases/` khi cần. Không tạo tầng riêng nếu module quá đơn giản; giữ dependency hướng từ UI đến domain, data triển khai domain interface. Tên hiển thị của ứng dụng là CleanFoodAI, tên package Dart là `cleanfoodai`. Các script và thư mục nêu trên là tên dự kiến, chưa phải danh sách tệp đã tồn tại.

---

## 18. Cài đặt và cấu hình

> Hướng dẫn này dùng cho giai đoạn triển khai. README không đi kèm mã nguồn, model, dataset hoặc cấu hình Firebase đã xác nhận, nên chưa thể cam kết chạy ứng dụng ngay. Thay các thông số và tên file dự kiến bằng thông tin repository thực tế sau khi hoàn thành.

### 18.1. Yêu cầu môi trường

- Flutter SDK và Dart SDK đi kèm Flutter.
- Android Studio hoặc VS Code với Flutter/Dart extension; Android SDK, JDK và Gradle tương thích.
- Thiết bị Android thật (ưu tiên cho camera và benchmark) hoặc emulator.
- Git, đủ dung lượng lưu model và dữ liệu.
- Python và môi trường TensorFlow/Keras tương thích nếu tự huấn luyện AI; có thể dùng GPU nếu có sẵn, không bắt buộc cho app runtime.
- Với iOS: macOS, Xcode và thiết bị/emulator phù hợp; kiểm tra quyền và signing riêng.

Kiểm tra môi trường:

```bash
flutter --version
flutter doctor -v
flutter devices
```

### 18.2. Khởi tạo project nếu chưa có mã nguồn

```bash
flutter create --project-name cleanfoodai CleanFoodAI
cd CleanFoodAI
```

Nếu repository đã được tạo, clone repository thực tế và chạy lệnh trong thư mục chứa `pubspec.yaml`; không chạy `flutter create` đè lên project đang phát triển. Tên application ID/bundle ID phải được nhóm thống nhất trước phát hành; không sử dụng mặc định cho sản phẩm đưa lên store.

### 18.3. Dependencies P0

Thêm từng nhóm package và kiểm tra compatibility trước khi tiếp tục:

```bash
flutter pub add flutter_riverpod go_router
flutter pub add camera image_picker image
flutter pub add tflite_flutter
flutter pub add sqflite path path_provider uuid intl
flutter pub add fl_chart
```

Nếu cần lưu cài đặt UI không nhạy cảm:

```bash
flutter pub add shared_preferences
```

### 18.4. Dependencies P1 (tùy tính năng)

```bash
flutter pub add flutter_local_notifications timezone
flutter pub add csv share_plus
```

Nếu đã thống nhất triển khai tài khoản và cloud:

```bash
flutter pub add firebase_core firebase_auth cloud_firestore
```

Sau đó tạo Firebase project của nhóm, bật phương thức Auth phù hợp, cấu hình Firestore Rules, thiết lập FlutterFire CLI theo hướng dẫn chính thức và chạy cấu hình cho nền tảng được chọn. Khi sử dụng FlutterFire CLI, `flutterfire configure` chỉ chạy khi CLI đã được cài, đăng nhập và project đã sẵn sàng. Không đưa service-account key, private key hay thông tin xác thực cá nhân vào Git. P0 không yêu cầu bước này.

### 18.5. Chuẩn bị model và dữ liệu

1. Kiểm tra quyền sử dụng dataset, dữ liệu dinh dưỡng và model pretrained.
2. Chuẩn bị môi trường AI riêng (`ml/requirements.txt` và cấu hình training do nhóm tạo sau khi kiểm thử).
3. Huấn luyện, đánh giá, export `.tflite`; tạo `labels.txt`, `model_metadata.json` đúng contract.
4. Chuẩn bị `nutrition.json` với food ID, label mapping, giá trị và nguồn được kiểm chứng; thêm metadata phiên bản danh mục.
5. Đặt tệp vào `assets/models/` và `assets/data/`; đối chiếu checksum và mapping trước khi build.

Khai báo assets trong phần `flutter:` hiện có của `pubspec.yaml`, tránh tạo khóa `flutter:` trùng:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/models/
    - assets/data/
```

Nếu có ảnh hoặc font được phép sử dụng, thêm đúng đường dẫn và cấu hình. Không đưa thư mục không tồn tại vào assets.

### 18.6. Quyền và cấu hình nền tảng

| Nền tảng/tính năng | Việc cần thực hiện |
| --- | --- |
| Android camera | Kiểm tra manifest, runtime permission, lifecycle và fallback theo plugin/target SDK đã chọn. |
| Android photo picker | Ưu tiên trình chọn ảnh do hệ điều hành cung cấp; chỉ xin quyền cần thiết theo phiên bản OS. |
| iOS camera/gallery | Thêm usage description phù hợp trong `Info.plist`, xử lý từ chối quyền; kiểm tra plugin trên thiết bị thật. |
| Notifications P1 | Cấu hình quyền, notification channels, timezone và yêu cầu lập lịch của OS; không yêu cầu exact alarm nếu không cần. |
| Internet P1 | Bật quyền/kết nối cần thiết cho Auth/Firestore, không upload dữ liệu ngoài phạm vi đồng ý. |
| Release | Kiểm tra signing, application ID, build config, phiên bản app, manifest và asset bundling. |

### 18.7. Chạy, phân tích và kiểm thử

Sau khi có mã nguồn và assets hợp lệ:

```bash
flutter pub get
flutter devices
flutter run
```

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Integration test trên thiết bị/emulator phù hợp (sau khi đã có test tương ứng):

```bash
flutter test integration_test
```

Đo hiệu năng AI/UI bằng profile build khi nền tảng hỗ trợ:

```bash
flutter run --profile
```

Build APK Android phục vụ demo sau khi kiểm tra cấu hình release:

```bash
flutter build apk --release
```

Nếu phát hành Android App Bundle, cấu hình signing rồi dùng `flutter build appbundle --release`. Kiểm thử lại bản release, không chỉ debug. Các lệnh trên không phải minh chứng project đã build thành công.

### 18.8. Quy ước Git và bảo mật mã nguồn

- Commit `pubspec.lock` cho ứng dụng để giữ dependency tái lập; tránh commit build output, cache, dataset lớn chưa được cấp quyền, ảnh cá nhân và khóa bí mật.
- Model/dataset lớn chỉ lưu vào repository hoặc kho artifact khi giấy phép và dung lượng cho phép; tài liệu ghi cách lấy file hợp lệ.
- Dùng `.env.example` hoặc tài liệu cấu hình cho giá trị cần thiết; không nhúng secret thực vào mobile binary.
- Tạo issue theo F/NFR, branch theo feature, pull request có mô tả kiểm thử. Không merge nếu `flutter analyze` hoặc test bắt buộc thất bại mà chưa có lý do được ghi nhận.

---

## 19. Kiểm thử và nghiệm thu

### 19.1. Chiến lược kiểm thử

| Loại | Phạm vi | Đầu ra |
| --- | --- | --- |
| Unit test | Nutrition calculator, validator, aggregation, label mapping, repository logic, operation ID. | Test tự động và fixture tổng hợp. |
| Widget test | Loading/error/empty state, nhập khẩu phần, chọn món, xác nhận/xóa. | Widget test có mock repository/service. |
| Integration test | Camera/gallery (kết hợp test thiết bị thật), scan → save → diary, SQLite, restart, offline. | Báo cáo kết quả theo thiết bị/build. |
| AI evaluation | Test độc lập, class metrics, TFLite parity, benchmark, ngoài phạm vi. | Confusion matrix, metric, model metadata. |
| Security/privacy test | Profile isolation, permission, xóa ảnh/dữ liệu, cloud rules nếu có. | Kịch bản pass/fail và vấn đề còn lại. |
| Usability/UAT | Người dùng thử quét, sửa nhãn, nhập khẩu phần và lưu bữa. | Feedback, lỗi quan sát được, cải tiến UX. |

### 19.2. Test case trọng tâm

| ID | Yêu cầu | Kịch bản | Kết quả mong đợi |
| --- | --- | --- | --- |
| TC01 | F01 | Chụp ảnh hợp lệ. | Preview hiển thị đúng, có chụp lại/xác nhận. |
| TC02 | F01 | Chọn ảnh hợp lệ, hủy picker. | Ảnh hợp lệ đến preview; hủy không làm crash. |
| TC03 | F01 | Từ chối quyền camera. | Có giải thích và phương án chọn ảnh/thủ công. |
| TC04 | F01 | Ảnh hỏng, quá lớn hoặc hướng EXIF bất thường. | Xử lý đúng orientation/resize hoặc báo lỗi an toàn. |
| TC05 | F02 | Ảnh fixture thuộc lớp hỗ trợ. | Output khớp tensor, mapping và Top-k dự kiến. |
| TC06 | F02 | Ảnh ngoài lớp/không phải món. | Không tự khẳng định đúng; có sửa/chụp lại/thủ công. Ghi nhận mức độ phát hiện thực tế. |
| TC07 | F02 | Model thiếu hoặc label count sai. | Có lỗi rõ ràng; nhập thủ công vẫn hoạt động. |
| TC08 | F02 | Chọn ảnh mới trước khi inference cũ trả về. | Kết quả cũ không ghi đè ảnh mới. |
| TC09 | F03 | Fixture 110 kcal/100 g, 400 g. | 440 kcal, macro đúng theo công thức. |
| TC10 | F03 | Đổi khẩu phần từ 400 g thành 200 g. | Kcal từ 440 xuống 220, các macro cập nhật đúng. |
| TC11 | F03 | Khối lượng 0, âm, không phải số hoặc không hữu hạn. | Form lỗi, không lưu. |
| TC12 | F03 | Macro thiếu (`null`), macro biết bằng 0. | Phân biệt thiếu và 0; không tính biểu đồ gây hiểu nhầm. |
| TC13 | F05–F06 | Tìm tên tiếng Việt có dấu/không dấu; tạo custom food. | Kết quả đúng; dữ liệu tự nhập có marker nguồn. |
| TC14 | F07 | Lưu một bữa có nhiều món riêng. | Tạo meal/item hợp lệ, tổng đúng. |
| TC15 | F07 | Nhấn Lưu liên tiếp với cùng operation ID. | Chỉ một item; retry trả ID cũ. |
| TC16 | F07 | Giả lập lỗi giữa transaction. | Không có bữa/món mồ côi; draft còn để thử lại. |
| TC17 | F08 | Sửa khối lượng, đổi món và chuyển loại bữa. | Snapshot/tổng/thời điểm cập nhật đúng theo quy tắc. |
| TC18 | F08 | Xóa món cuối hoặc cả bữa. | Không còn bữa rỗng; dashboard cập nhật. |
| TC19 | F08 | Seed catalog cập nhật sau khi lưu bữa. | Snapshot nhật ký cũ không đổi. |
| TC20 | F04, F09 | Quét và xác nhận nhưng không nhấn Lưu. | Không tăng tổng dashboard; lịch sử chỉ theo lựa chọn lưu. |
| TC21 | F09, F12 | Xóa lịch sử quét đã liên kết món. | Món vẫn còn; scan link null; ảnh không tham chiếu được dọn. |
| TC22 | F11 | Bật airplane mode, khởi động và hoàn thành scan → save. | Luồng local hoàn thành, không yêu cầu login hoặc mạng. |
| TC23 | F04, F14 | Ghi nhận qua nửa đêm, ngày khác múi giờ, ngày không có dữ liệu. | Nhóm ngày đúng quy tắc; ngày không log không biến thành 0. |
| TC24 | F10 | Tắt hoặc đổi mục tiêu theo ngày hiệu lực. | Dashboard hiển thị mục tiêu phù hợp; không bắt buộc mục tiêu. |
| TC25 | F15 | Thêm cùng món yêu thích hai lần rồi bỏ. | Không trùng, bỏ thành công. |
| TC26 | F16 | Từ chối quyền notification, sửa giờ, tắt reminder. | Không báo lịch sai; hủy lịch cũ. |
| TC27 | F18 | Xuất CSV có tiếng Việt, dấu phẩy, dấu nháy và chuỗi bắt đầu bằng công thức. | File UTF-8, dữ liệu escape/an toàn, null để trống; chỉ chia sẻ khi chọn. |
| TC28 | F19–F20 | Chuyển Guest sang tài khoản, đăng xuất, đổi tài khoản. | Không tự hợp nhất, không lộ dữ liệu hồ sơ khác. |
| TC29 | F20 | Mất mạng khi đồng bộ, restart, retry mutation. | Outbox còn, dữ liệu không mất và không tạo trùng remote. |
| TC30 | F20 | Hai thiết bị sửa cùng bản ghi, xóa rồi retry. | Phát hiện revision conflict, không hồi sinh bản ghi đã xóa. |
| TC31 | F19–F20 | Thử đọc/ghi dữ liệu UID khác và xóa tài khoản. | Rules chặn truy cập; xác minh xóa đúng phạm vi hoặc báo lỗi còn tồn. |
| TC32 | F12 | Tắt lưu ảnh, xóa dữ liệu cục bộ. | Không còn ảnh được giữ trái lựa chọn; DB/tệp cập nhật đúng. |
| TC33 | NFR03 | 20 lần quét liên tục, đóng/mở camera và background/resume. | Không crash; kiểm tra bộ nhớ và lifecycle. |
| TC34 | NFR05 | Migration từ schema cũ và khởi động lại. | Dữ liệu hợp lệ không mất; foreign keys và query hoạt động. |
| TC35 | NFR10 | Tăng cỡ chữ, dùng screen reader. | Nội dung đọc được, nút có label, không che khuất hành động chính. |

Các TC P1 chỉ là tiêu chí nghiệm thu nếu tính năng tương ứng được chọn triển khai. Với P2, cần bổ sung test case riêng theo phương pháp nghiên cứu thực tế, không dùng kết quả phân loại P0 thay cho đánh giá detection/khối lượng.

### 19.3. Tiêu chí nghiệm thu phiên bản P0

- [ ] Build và cài đặt trên thiết bị Android đã chọn.
- [ ] Camera và gallery hoạt động, permission/error/cancel được xử lý.
- [ ] AI chạy đúng model/labels/metadata; báo cáo kết quả test độc lập và benchmark thực tế.
- [ ] Có xác nhận/sửa nhãn, nhập thủ công, xử lý dữ liệu ngoài tập hoặc model lỗi.
- [ ] Công thức dinh dưỡng và tổng hợp vượt qua toàn bộ unit test bắt buộc.
- [ ] Nhật ký, thư viện, dashboard, mục tiêu, lịch sử và quyền riêng tư hoạt động theo P0.
- [ ] Offline scan → estimate → save → restart → view diary thành công.
- [ ] Không có lỗi nghiêm trọng gây mất dữ liệu, crash luồng chính hoặc lộ dữ liệu giữa hồ sơ.
- [ ] README, data source manifest, model report, test report và hướng dẫn demo được cập nhật.

### 19.4. Definition of Done cho từng feature

Một feature được đánh dấu hoàn thành khi có yêu cầu và acceptance criteria rõ ràng, mã nguồn được review, lỗi và trạng thái rỗng được xử lý, test tương ứng pass, tài liệu được cập nhật, không tạo regression P0 và được kiểm tra trên nền tảng mục tiêu. Nếu chưa đạt mục tiêu AI/hiệu năng, ghi kết quả thực đo và quyết định phạm vi; không ghi chỉ số mục tiêu thành kết quả đạt được.

---

## 20. Kế hoạch phát triển và quản lý dự án

### 20.1. Roadmap đề xuất

Giữ giả định 6 tuần từ README gốc cho P0, với điều kiện nhóm có sẵn quyền truy cập dữ liệu và kiến thức Flutter cơ bản. Do phạm vi mở rộng hơn bản chỉ có ba tính năng, nếu nguồn lực hạn chế cần giảm số lớp AI hoặc hoãn P1 thay vì bỏ kiểm thử và tính toàn vẹn dữ liệu. P1/P2 triển khai sau hoặc song song khi đủ người; không cam kết thời hạn khi chưa có lịch môn học.

| Giai đoạn | Công việc | Sản phẩm bàn giao |
| --- | --- | --- |
| Tuần 1 – Discovery | Chốt scope, backlog, UI flow, ERD, Git; kiểm tra dataset và nguồn dinh dưỡng. | Requirements, wireframe, manifest nguồn, skeleton Flutter. |
| Tuần 2 – Foundation | Camera/gallery/preview, DB/migration, seed catalog, tìm kiếm, dataset split. | Food Capture, SQLite và pipeline dữ liệu ban đầu. |
| Tuần 3 – Core AI & nutrition | Train MobileNetV2, đánh giá validation; calculator, manual input, unit test. | Model ứng viên, công thức và thư viện có dữ liệu. |
| Tuần 4 – Integration | Chốt model, test độc lập, export/parity, tích hợp Flutter, diary CRUD và transaction. | Luồng scan → xác nhận → dinh dưỡng → lưu. |
| Tuần 5 – Product usability | Dashboard, scan history, goals, settings/privacy, offline, polishing. | P0 feature-complete, báo cáo AI/DB. |
| Tuần 6 – QA & defense | Integration test, benchmark, migration, fix, build APK, báo cáo và demo. | APK P0, source code, test report, slide/demo script. |
| Sau P0 – P1 | Analytics, favorites, reminders, export, account/sync theo nguồn lực. | Các phiên bản hoàn thiện có test riêng. |
| Nghiên cứu – P2 | Detection, portion estimation, barcode, đa ngôn ngữ/model update. | Prototype và báo cáo đánh giá riêng. |

### 20.2. Work Breakdown Structure

| WBS | Gói công việc | Phụ thuộc | Kết quả |
| --- | --- | --- | --- |
| 1.0 | Quản lý dự án, yêu cầu, backlog | Không | Scope, sprint plan, decision log. |
| 2.0 | UI/UX và kiến trúc Flutter | 1.0 | Design system, routes, providers, skeleton. |
| 3.0 | Dataset, model training, evaluation | 1.0 | Model, labels, metadata, AI report. |
| 4.0 | Nutrition catalog và database | 1.0 | Source manifest, seed, migrations, repositories. |
| 5.0 | Capture và AI integration | 2.0, 3.0 | Scanner, inference, error handling. |
| 6.0 | Nutrition và manual input | 2.0, 4.0 | Calculator, detail, food library. |
| 7.0 | Diary, dashboard, history, goals | 4.0, 5.0, 6.0 | Luồng P0 hoàn chỉnh. |
| 8.0 | Testing, bảo mật, offline, release | 5.0–7.0 | Test report, build, checklist nghiệm thu. |
| 9.0 | Báo cáo và demo | 1.0–8.0 | Tài liệu, APK, demo script. |
| 10.0 | P1/P2 tùy chọn | P0 đã ổn định | Các release/prototype mở rộng. |

### 20.3. Phân công vai trò (chưa xác định thành viên)

| Vai trò | Trách nhiệm |
| --- | --- |
| Project lead / BA | Chốt phạm vi, quản lý tiến độ, yêu cầu, acceptance criteria, tổng hợp báo cáo. |
| Mobile UI/UX developer | Theme, navigation, camera/preview, các màn hình, accessibility. |
| AI/ML developer | Dataset, training, evaluation, export, parity và benchmark. |
| Mobile data/logic developer | SQLite, seed, repository, nutrition, diary, dashboard, migration. |
| QA / release | Test cases, thiết bị, kiểm tra lỗi, build/signing, demo. |

Một thành viên có thể đảm nhiệm nhiều vai trò; nếu chỉ có một người, ưu tiên P0, chia task theo phụ thuộc. Chưa có số lượng thành viên hoặc giờ công thực tế, vì vậy không gán tên hay cam kết thời lượng cho từng người.

### 20.4. Workflow và theo dõi tiến độ

- Backlog theo F/NFR; mỗi issue gồm mô tả, acceptance criteria, priority, phụ thuộc và test case.
- Sprint tuần: chọn việc theo P0, cập nhật trạng thái `To do → In progress → Review → Test → Done`.
- Nhánh `main` giữ bản ổn định; feature branch ví dụ `feature/f01-camera`; sửa lỗi `fix/...`. Dùng pull request và review phù hợp quy mô nhóm.
- Commit message rõ mục đích, ví dụ `feat: add meal item transaction` hoặc `test: cover missing nutrition values`.
- Lưu quyết định kỹ thuật tại `docs/decisions/` (model, DB, sync, nguồn dữ liệu, ngưỡng AI). Nếu đổi kiến trúc, cập nhật README và test.
- Mỗi tuần báo cáo phần hoàn thành, phần đang làm, blocker, kết quả test, thay đổi phạm vi và kế hoạch tiếp theo.

### 20.5. Chỉ số theo dõi dự án

| Chỉ số | Cách ghi nhận |
| --- | --- |
| Tiến độ feature | Số yêu cầu P0 đạt Definition of Done / tổng P0; P1 theo dõi riêng. |
| Chất lượng | Số test pass/fail theo mức độ, lỗi nghiêm trọng chưa đóng. |
| AI | Accuracy, Macro F1, Top-3, model size, inference latency theo phiên bản. |
| Data quality | Số lớp model có mapping dinh dưỡng; số món có nguồn/đơn vị hợp lệ; thiếu dữ liệu theo trường. |
| UX | Số lỗi người dùng gặp khi thử scan → save, thời gian thao tác nếu có đo thực tế. |

---

## 21. Rủi ro và phương án xử lý

| Rủi ro | Mức tác động dự kiến | Giải pháp |
| --- | --- | --- |
| Không truy cập được VinaFood21 hoặc giấy phép không phù hợp | Cao | Kiểm tra sớm, chọn dataset được phép sử dụng hoặc tự thu thập ít lớp hợp lệ; cập nhật nhãn và scope. |
| Dataset mất cân bằng hoặc ảnh trùng gây leakage | Cao | Manifest, kiểm tra trùng/near-duplicate, split theo nhóm, báo cáo metric từng lớp. |
| Model nhận diện yếu ở môi trường thực tế | Cao | Test ảnh điện thoại, augmentation hợp lý, tăng dữ liệu lớp khó, fallback thủ công. |
| Không đủ nguồn dinh dưỡng cho món Việt Nam | Cao | Ưu tiên lớp có nguồn, ghi rõ recipe estimate, dữ liệu thiếu và không tạo số giả. |
| Sai khẩu phần hoặc sai tên món | Cao | Bắt buộc xác nhận, hiển thị nguồn, cho phép chỉnh sửa và không cam kết đo từ ảnh. |
| Model TFLite không tương thích thiết bị | Cao | Export baseline sớm, parity, benchmark Android thật, kiểm tra plugin và fallback. |
| Camera/lifecycle gây crash hoặc rò rỉ bộ nhớ | Trung bình–cao | Test permission/background, giải phóng controller và buffer, xử lý stale result. |
| Mất dữ liệu do migration hoặc ghi trùng | Cao | Transaction, snapshot, operation ID, test upgrade và rollback. |
| Sync xung đột/lộ dữ liệu giữa tài khoản | Cao | Hoãn P1 nếu chưa có thời gian; security rules, UID isolation, outbox/revision/tombstone. |
| Phạm vi quá lớn so với thời hạn | Cao | Ưu tiên F01–F12, hoàn thiện luồng chính trước P1/P2; điều chỉnh phạm vi rõ ràng. |
| Dữ liệu ảnh riêng tư bị lưu/upload ngoài ý muốn | Cao | Local-first, retention opt-in, xóa ảnh, kiểm tra mạng và log. |

---

## 22. Bàn giao và phát hành

### 22.1. Sản phẩm bàn giao

| Sản phẩm | Nội dung |
| --- | --- |
| Mobile application | Source Flutter/Dart, APK Android kiểm thử, cấu hình version và build instructions. |
| AI artifacts | Model TFLite, labels, metadata và checksum; cách truy cập theo quyền sử dụng. |
| ML code/report | Pipeline training/evaluation/export, dataset manifest, metric, confusion matrix và benchmark. |
| Nutrition catalog | Seed, phiên bản, nguồn, giả định và mapping label-to-food. |
| Technical documentation | README, kiến trúc, ERD, use case, data contract, migrations và decision log. |
| QA | Test code, test cases, kết quả pass/fail, thiết bị và known issues. |
| Academic report | Bối cảnh, mục tiêu, phân tích thiết kế, triển khai, kết quả, hạn chế, tài liệu tham khảo. |
| Presentation/demo | Slide, demo script, ảnh chụp màn hình thật và video dự phòng nếu nhóm có. |

### 22.2. Release checklist

- [ ] Ghi phiên bản app, commit/tag, model version, data version, schema version.
- [ ] Xác minh license nguồn dữ liệu, model, ảnh và font; không đưa artifact không có quyền phân phối.
- [ ] Tất cả file assets cần thiết được đóng gói; không còn fixture nhầm thành dữ liệu thật.
- [ ] Build release đã được cài và thử trên thiết bị mục tiêu.
- [ ] Kiểm tra offline, permission, vòng đời, crash và các test nghiệp vụ trọng tâm.
- [ ] Không commit secret, key signing, dữ liệu ảnh/nhật ký cá nhân hoặc log nhạy cảm.
- [ ] Nếu bật cloud, kiểm thử Auth, Security Rules, xóa tài khoản, sync conflict và dữ liệu local.
- [ ] Có hướng dẫn sử dụng, nguồn dữ liệu và cảnh báo giới hạn.
- [ ] Ghi known issues, cách khôi phục/rollback và những tính năng chưa hỗ trợ.

Phát hành APK nội bộ phục vụ môn học trước. Nếu muốn đưa lên Google Play/App Store, nhóm cần rà soát yêu cầu nền tảng, chính sách quyền riêng tư, khai báo dữ liệu, signing và các quy định liên quan tại thời điểm phát hành; tài liệu này không khẳng định đã đáp ứng điều kiện store.

---

## 23. Hướng dẫn sử dụng và demo

### 23.1. Hướng dẫn sử dụng dự kiến

1. Mở CleanFoodAI và sử dụng Guest nếu chưa muốn đăng nhập.
2. Chọn Quét món hoặc Thêm thủ công trên trang chủ.
3. Chụp ảnh rõ món ăn hoặc chọn ảnh từ thư viện; xem trước rồi phân tích.
4. Xem gợi ý AI, xác nhận tên đúng hoặc tìm món khác.
5. Kiểm tra nguồn dinh dưỡng, nhập khối lượng phần ăn được hoặc xác nhận khẩu phần tham khảo nếu có.
6. Xem kcal, protein, carbohydrate, chất béo; nếu thiếu dữ liệu, xem cảnh báo.
7. Chọn ngày, loại bữa và nhấn Lưu vào nhật ký.
8. Mở nhật ký để xem/sửa/xóa; dashboard phản ánh thay đổi.
9. Tùy chọn đặt mục tiêu, xem thống kê, thêm yêu thích hoặc nhắc nhở khi các chức năng P1 đã được triển khai.
10. Quản lý quyền, lưu ảnh, dữ liệu và tài khoản trong Cài đặt.

### 23.2. Kịch bản demo bảo vệ đồ án

| Bước | Thao tác | Kiến thức thể hiện |
| --- | --- | --- |
| 1 | Mở trang chủ với hồ sơ Guest. | Flutter, theme, routing, state management. |
| 2 | Chụp/chọn ảnh một món trong tập hỗ trợ. | Camera/gallery, quyền, lifecycle. |
| 3 | Chạy nhận diện, xem Top-k và xác nhận. | Computer Vision, TFLite, mapping. |
| 4 | Chọn sai rồi sửa nhãn; điều chỉnh gram. | Xử lý dự đoán không chắc chắn, business logic. |
| 5 | Xem kcal/macro và nguồn. | Nutrition calculator, validation, UI. |
| 6 | Lưu bữa, mở nhật ký và dashboard. | SQLite, transaction, repository, tổng hợp. |
| 7 | Sửa/xóa mục; xác minh tổng thay đổi đúng. | CRUD và snapshot. |
| 8 | Bật airplane mode, lặp lại scan → save. | Local-first, on-device AI, offline. |
| 9 | Trình bày metric AI và lỗi nhận diện thực tế. | Đánh giá mô hình, giới hạn và hướng cải tiến. |

Chuẩn bị ảnh demo đã biết thuộc tập hỗ trợ, thiết bị thật có quyền camera, bản APK đã thử, ảnh ngoài lớp để minh họa fallback, dữ liệu test không chứa thông tin cá nhân và video dự phòng nếu cần. Không dùng ảnh từ tập test như minh chứng duy nhất cho khả năng tổng quát hóa.

---

## 24. Giới hạn và hướng phát triển

### 24.1. Giới hạn

- Mô hình phân loại chỉ học các lớp đã được huấn luyện; ảnh món khác, ảnh mờ, nhiều món, góc chụp khó hoặc cách chế biến mới có thể bị gán nhãn sai với điểm cao.
- Điểm tin cậy không phải độ chính xác tuyệt đối, không đo khẩu phần hoặc dinh dưỡng.
- Một ảnh RGB không đủ xác định chính xác khối lượng, công thức chế biến, lượng dầu, nước dùng hay các nguyên liệu không nhìn thấy.
- Dinh dưỡng chỉ là ước lượng dựa trên nguồn và khẩu phần; món thực tế khác nguồn có thể sai lệch đáng kể.
- Không có chức năng nhận diện dị ứng đáng tin cậy hoặc tư vấn y khoa. Không dùng kết quả làm cơ sở duy nhất cho quyết định điều trị, chế độ ăn đặc biệt hay dùng thuốc.
- Khả năng offline phụ thuộc model và dữ liệu đã đóng gói; đăng nhập/sync cần mạng và dịch vụ P1.
- Hiệu năng và tính tương thích phụ thuộc thiết bị, model, plugin, phiên bản OS; phải đo thực nghiệm.

### 24.2. Hướng mở rộng

- Mở rộng số lớp món Việt Nam dựa trên dataset hợp lệ, đánh giá các lớp khó và cải thiện trải nghiệm khi dự đoán không chắc chắn.
- So sánh MobileNetV2 và EfficientNetB0 hoặc kiến trúc mobile khác bằng cùng split/metric/thiết bị.
- Nghiên cứu detection/segmentation nhiều món và ước lượng khẩu phần có dữ liệu ground truth.
- Quét barcode cho thực phẩm đóng gói, đối chiếu nhãn và nguồn dữ liệu; hỗ trợ nhập nhãn thủ công.
- Bổ sung các chất dinh dưỡng như chất xơ, đường, natri nếu nguồn có dữ liệu rõ ràng; mở rộng schema và test null.
- Cải thiện accessibility, đa ngôn ngữ, thống kê và sao lưu dữ liệu theo phản hồi người dùng.

---

## 25. Checklist và tài liệu tham khảo

### 25.1. Backlog phát triển

#### P0 – Bắt buộc

- [ ] F01: Camera, gallery, preview, xử lý quyền và ảnh lỗi.
- [ ] F02: Dataset hợp lệ, training, TFLite, Top-k, xác nhận/sửa và fallback.
- [ ] F03: Dữ liệu dinh dưỡng có nguồn, tính toán theo gram, trạng thái thiếu.
- [ ] F04: Dashboard theo ngày, tổng đã ghi nhận, thao tác nhanh.
- [ ] F05: Thư viện, tìm tên có dấu/không dấu, chi tiết nguồn.
- [ ] F06: Thêm món thủ công, custom food có marker nguồn.
- [ ] F07: Meal diary và lưu transaction, chống lặp.
- [ ] F08: Sửa/xóa/đổi bữa, snapshot và tổng hợp.
- [ ] F09: Lịch sử nhận diện, sử dụng lại, xóa.
- [ ] F10: Mục tiêu tùy chọn, hiệu lực theo ngày.
- [ ] F11: Offline toàn bộ luồng P0.
- [ ] F12: Privacy, quyền, quản lý ảnh và xóa dữ liệu local.
- [ ] NFR và test P0: phân tích mã, unit/widget/integration test, AI evaluation, benchmark.
- [ ] Bàn giao: mã nguồn, APK, README, model/data manifest, report, demo.

#### P1 – Hoàn thiện sản phẩm

- [ ] F13: Onboarding và trợ giúp.
- [ ] F14: Thống kê tuần/tháng và dữ liệu thiếu.
- [ ] F15: Favorites.
- [ ] F16: Reminder và quyền notification.
- [ ] F17: Profile, theme, cài đặt.
- [ ] F18: CSV export có xác nhận chia sẻ.
- [ ] F19: Authentication, reset password, logout và xóa tài khoản.
- [ ] F20: Đồng bộ, outbox, conflict resolution, tombstone và security rules.
- [ ] F21: AI feedback có lựa chọn riêng tư.

#### P2 – Nghiên cứu

- [ ] F22: Nhận diện nhiều món.
- [ ] F23: Ước lượng khẩu phần tự động có kiểm chứng.
- [ ] F24: Barcode scanner.
- [ ] F25: Mở rộng dataset/catalog/model và versioning.

### 25.2. Quyết định cần chốt trước khi lập trình

| Nội dung | Trạng thái |
| --- | --- |
| Tên ứng dụng CleanFoodAI, Flutter và Dart | Đã xác định. |
| Ba chức năng chính F01–F03 | Đã xác định. |
| P0 mở rộng F04–F12, P1/P2 | Đề xuất cho sản phẩm hoàn chỉnh, cần thống nhất với giảng viên/nhóm. |
| Dataset, số lớp và nhãn | Chưa kiểm tra quyền truy cập và dữ liệu thực tế. |
| Dữ liệu dinh dưỡng và nguồn | Chưa xác minh từng bản ghi. |
| Model, threshold và metrics | MobileNetV2 đề xuất; chưa huấn luyện/đánh giá. |
| Android minimum SDK / iOS target | Chưa chốt; dựa trên compatibility test. |
| Thời hạn, nhân sự, effort và ngân sách | Chưa có thông tin chính thức; roadmap 6 tuần là giả định. |
| Firebase và P1 cloud | Tùy nguồn lực; chưa xác nhận triển khai. |
| License mã nguồn, dataset và model | Chưa chốt; cần kiểm tra quyền trước khi phân phối. |

### 25.3. Tài liệu tham khảo để triển khai

Các liên kết dưới đây là nguồn học tập và ứng viên nguồn dữ liệu; cần kiểm tra phiên bản, tình trạng truy cập và điều kiện sử dụng tại thời điểm triển khai. Không phải xác nhận đã tải hoặc kiểm chứng toàn bộ nội dung.

| Chủ đề | Nguồn |
| --- | --- |
| Flutter | [Flutter Documentation](https://docs.flutter.dev/) |
| Dart | [Dart Documentation](https://dart.dev/guides) |
| Material Design | [Material Design 3](https://m3.material.io/) |
| Riverpod | [Riverpod Documentation](https://riverpod.dev/) |
| Camera | [camera package](https://pub.dev/packages/camera) |
| Image Picker | [image_picker package](https://pub.dev/packages/image_picker) |
| TensorFlow Lite | [TensorFlow Lite Flutter package](https://pub.dev/packages/tflite_flutter) |
| MobileNetV2 | [TensorFlow Keras MobileNetV2](https://www.tensorflow.org/api_docs/python/tf/keras/applications/MobileNetV2) |
| SQLite | [SQLite Documentation](https://www.sqlite.org/docs.html) · [sqflite](https://pub.dev/packages/sqflite) |
| Dataset đề xuất | [VinaFood21 Dataset](https://github.com/mucithane-uyz/uit-together-dataset/blob/main/VinaFood21.md) |
| Dinh dưỡng | [USDA FoodData Central](https://fdc.nal.usda.gov/) và bảng thành phần thực phẩm Việt Nam cần xác định phiên bản cụ thể. |
| Firebase (P1) | [Firebase for Flutter](https://firebase.google.com/docs/flutter/setup) · [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started) |
| Kiểm thử Flutter | [Flutter Testing](https://docs.flutter.dev/testing) |

### 25.4. Giấy phép và đóng góp

Giấy phép mã nguồn do nhóm dự án thống nhất. Không suy ra giấy phép dataset/model/dữ liệu dinh dưỡng từ giấy phép mã nguồn. Kiểm tra quyền đối với từng nguồn và tài sản trước khi commit hoặc phát hành. Các lỗi, đề xuất và thay đổi phạm vi được ghi nhận bằng issue, review và decision log trong repository thực tế.

---

**CleanFoodAI** — Kết hợp lập trình di động và trí tuệ nhân tạo để việc nhận diện món ăn, tiếp cận thông tin dinh dưỡng và quản lý bữa ăn trở nên đơn giản, trực quan và có thể sử dụng hằng ngày.
#   C l e a n F o o d A I  
 