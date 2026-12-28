> Báo cáo lịch sử AIY. Bản B0 xem [B0.md](../../B0.md).

# Nhận diện và dữ liệu tham chiếu · 15/12/2026

## Model dùng trong bản thử

Sử dụng [Google AIY Food V1, phiên bản 1](https://www.kaggle.com/models/google/aiy/tfLite/vision-classifier-food-v1/1) có sẵn theo [Apache 2.0](../../frontend/assets/models/LICENSE-AIY.txt). Tệp TFLite gốc được đổi tên thành `frontend/assets/models/food_model.tflite`. Tệp nhãn trích từ metadata nhúng. Xem [thông số đọc từ model](../../frontend/assets/models/model_metadata.json) và [script kiểm tra](../legacy_aiy.py).

| Thuộc tính | Giá trị |
| --- | --- |
| SHA-256 | `03dd6d9129501f97be00775d9e17b5d9ad13be730149352adb8f4ca953b7a650` |
| Đầu vào | RGB uint8 [1,192,192,3], scale 1/128, zero point 128 |
| Đầu ra | uint8 [1,2024], scale 1/256, zero point 0. Chỉ số 0 là nền |
| Android | TFLite trong isolate. Kiểm tra hash, kiểu và kích thước, giải phóng interpreter sau lần chạy |
| Web | MediaPipe Tasks Vision trong tab, model và Wasm cùng origin |
| Kết quả | Tối đa 3 gợi ý. Cần xác nhận món và khối lượng. Điểm dưới 0,45 hoặc khoảng cách hai gợi ý đầu dưới 0,10 dùng cho cảnh báo giao diện, chưa hiệu chỉnh |

Ảnh được kiểm tra giới hạn 12 MiB, tối đa 24 triệu pixel, mỗi chiều tối thiểu 32 pixel. Xử lý hướng, xoay hoặc cắt, giới hạn cạnh dài 1280 px và tạo JPEG mới loại metadata. Chỉ lưu ảnh thu nhỏ trong lịch sử khi được đồng ý. Không có chức năng thu ảnh riêng tư làm dataset.

## Kết quả hiện có

Đã chạy suy luận với ảnh tổng hợp trên Android và Chrome. Bài kiểm tra xác nhận kết nối từ ảnh đến model và đường sửa tay rồi lưu nhật ký. Không dùng kết quả này làm số liệu đánh giá phân loại. Chưa có tập ảnh món Việt có nhãn và quyền sử dụng được giao cho dự án. Chưa chạy huấn luyện, chưa có accuracy, top-3 accuracy, precision, recall, F1, ma trận nhầm lẫn hoặc benchmark độ trễ. Không đánh đồng điểm dự đoán với xác suất đúng ngoài thực tế.

## Thực nghiệm MobileNetV2 tách biệt

1. Xác minh quyền sử dụng, mục đích và nguồn trước khi đưa dữ liệu vào `ai/datasets`. Nếu dùng [VinaFood21](https://github.com/mucithane-uyz/uit-together-dataset/blob/main/VinaFood21.md), làm theo quy trình đăng ký của đơn vị cung cấp. Chưa kèm dataset.
2. Ưu tiên cấu trúc chính thức `train|validation|test/tên_lớp/ảnh.jpg` với cùng các lớp ở ba phần. Nếu không có chia sẵn, dùng `tên_lớp/nguồn__khung.jpg` với ít nhất 7 nhóm mỗi lớp và tối thiểu 2 lớp. Các khung chung nguồn phải đặt cùng tiền tố duy nhất. Mã kiểm tra pixel trùng sau xử lý hướng. Rà soát thủ công ảnh gần trùng và rò rỉ nhóm giữa các lớp hoặc phần chính thức.
3. Dùng Python 3.11, môi trường riêng, thay DATA, SOURCE và TERMS bằng dữ liệu thực đã xác minh. Lần huấn luyện đầu cần lấy trọng số ImageNet. Mỗi lần dùng thư mục kết quả mới.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r ai/requirements.txt
.\.venv\Scripts\python.exe ai/training/train.py ai/datasets/DATA ai/runs/audit --source "SOURCE" --license-note "TERMS" --check-only
.\.venv\Scripts\python.exe ai/training/train.py ai/datasets/DATA ai/runs/experiment01 --source "SOURCE" --license-note "TERMS" --epochs 10 --tune 3 --fp16 --tolerance 0.01
```

Lưu manifest, provenance, nhãn, model Keras, SavedModel, TFLite, metadata và evaluation.json cùng lần chạy. Xem sai lệch Keras với TFLite và số mẫu mỗi lớp. Tách tập validation để chọn ngưỡng, chỉ khóa báo cáo trên tập test sau khi chốt. Đo thêm ảnh ngoài danh mục, sai khác Web với mobile, thời gian chạy lạnh và nóng trên thiết bị thật.

Đầu ra huấn luyện là model khác, dùng ảnh 224 × 224 float và chuẩn hóa nhúng. Trước khi tích hợp cần đổi bộ đọc tensor, hash, nhãn, phiên bản, ánh xạ, metadata MediaPipe và kiểm thử hồi quy trên cả hai nền tảng. Không chép đè model đang chạy.

## Danh mục dinh dưỡng

[USDA FoodData Central](https://fdc.nal.usda.gov/download-datasets/) cung cấp dữ liệu cho 57 bản ghi. Tên tiếng Việt, nhóm và mô tả tham chiếu đã biên soạn cho ứng dụng. Các giá trị trong [nutrition.json](../../database/data/nutrition.json) theo thứ tự năng lượng, đạm, carbohydrate và chất béo trên 100 g. Không dùng các giá trị này để khẳng định công thức chính xác của món đã chụp.

- [SR Legacy CSV tháng 4/2018](https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_sr_legacy_food_csv_2018-04.zip) cho 36 bản ghi. Tái tạo từ thư mục gốc bằng `python database/tool/catalog.py DUONG_DAN_ZIP_SR`.
- [FNDDS 2021–2023 JSON](https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_survey_food_json_2024-10-31.zip) bổ sung 21 bản ghi. Chạy tiếp `python database/tool/survey.py DUONG_DAN_ZIP_FNDDS`. Chạy lần lượt cả hai trên bản làm việc riêng vì script ghi lại danh mục. Khi phát hành seed mới, cập nhật phiên bản seed và kiểm tra snapshot cũ.
- [Bảng ánh xạ](../../database/data/mapping.json) có 18 khóa, 15 khớp chính xác sau khi đổi chữ thường với nhãn model. Mỗi ID đích đều có trong catalog. Nhãn khác cần tìm món thủ công. Ví dụ Pho gợi ý Phở thịt, FDC 2707124 có [77, 5.81, 5.6, 3.33] cho 100 g. Chọn 200 g tương ứng 154 kcal, 11,62 g đạm, 11,2 g carbohydrate và 6,66 g chất béo trước khi làm tròn.
