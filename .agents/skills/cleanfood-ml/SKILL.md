---
name: cleanfood-ml
description: Thiết kế, huấn luyện, đánh giá hoặc tích hợp AI nhận diện món của CleanFoodAI. Dùng cho dữ liệu ảnh, MobileNetV2, TFLite, ánh xạ nhãn, ngưỡng, hiệu năng và thí nghiệm thị giác P2.
---

# Nhận diện món ăn trên thiết bị

Đối chiếu [README](../../../README.md) §5.2, §11, §18.5, §19 và §25.2. Xác định đầu ra cần bàn giao là thiết kế, pipeline huấn luyện, gói model, tích hợp Flutter hay báo cáo. Kiểm tra tệp thực tế. Không suy ra model, dataset, số lớp hay kết quả từ ví dụ JSON.

P0 phân loại **một món chính** trên một ảnh. Luôn để người dùng sửa hoặc xác nhận trước khi chuyển sang [F03](../cleanfood-feature/references/scan.md#f03). Điểm mô hình chỉ dùng cho gợi ý. Các bài toán tìm vùng món, đo khối lượng và cập nhật phiên bản có [điều kiện P2 riêng](../cleanfood-feature/references/research.md).

## Khi chuẩn bị dữ liệu và huấn luyện

1. VinaFood21 là ứng viên ban đầu. Kiểm tra quyền tiếp cận, giấy phép ảnh và trọng số, điều kiện phân phối, nhãn thật và split trước khi dùng. Ghi nguồn, phiên bản, số mẫu từng lớp, ảnh hỏng, trùng, gần trùng hoặc sai nhãn vào manifest trong `ml/manifests` khi triển khai.
2. Ưu tiên split chính thức. Nếu chưa có, đề xuất train/validation/test 70/15/15, phân tầng theo lớp và nhóm theo nguồn hoặc đối tượng để giảm rò rỉ. Cố định seed, danh sách ảnh, thứ tự nhãn. Chỉ augmentation trên train. Tách ảnh điện thoại, ngoài lớp, không phải món và nhiều món để kiểm tra giới hạn.
3. Thử MobileNetV2 transfer learning trong Python/Keras. Bắt đầu với classification head, theo dõi validation, lưu checkpoint tốt, fine-tune một phần với tốc độ học thấp hơn nếu có lợi. Đặt loss, kiểu nhãn và `from_logits` khớp đầu ra. Kích thước 224 × 224, batch 16/32 và khoảng 10–21 lớp chỉ là giả định ban đầu. Nếu so sánh EfficientNetB0, giữ split, thứ tự nhãn và quy trình đánh giá tương đương.
4. Chọn model, ngưỡng thấp và tiêu chí hai điểm quá gần bằng validation và tập âm dành cho hiệu chỉnh. Khóa quyết định trước khi đánh giá test độc lập. Không điều chỉnh bằng test. Nếu chưa có ngưỡng, hiển thị gợi ý cần xác nhận. Không bảo đảm phát hiện hết ảnh ngoài tập.

## Khi xuất và tích hợp Flutter

Kiểm tra cả bộ `assets/models/food_model.tflite`, `labels.txt`, `model_metadata.json` và mapping trong danh mục đã chọn. Lưu checksum, model version, lớp theo thứ tự index và hợp đồng tiền xử lý. Bản float là mốc so sánh. Với float16/int8, đánh giá lại độ chính xác và tốc độ. INT8 cần bộ đại diện thích hợp.

| Điểm kiểm tra | Điều phải khớp |
| --- | --- |
| Đầu vào | Shape thực, dtype, thứ tự kênh, RGB, resize/crop, normalization, scale/zero point khi lượng tử hóa |
| Đầu ra | K lớp, dtype, logits hoặc probabilities, thứ tự nhãn, cách giải lượng tử |
| Ánh xạ | Index → label ID → food ID ổn định nếu có → tên hiển thị theo ngôn ngữ. So thứ tự và phiên bản, đếm nhãn thôi chưa đủ. |
| UI | Tối đa `min(3, K)` gợi ý xếp giảm dần, điểm, phiên bản, trạng thái chưa chắc và đường tìm tay |

- Tải interpreter một lần theo vòng đời phù hợp. Kiểm tra tensor runtime với metadata. Decode và áp hướng EXIF đúng một lần trên toàn pipeline. Chuẩn hóa theo hợp đồng, bỏ bước đã nhúng trong model. Nếu cần, chạy worker/isolate để không chặn UI.
- Đọc output đúng dtype và giải lượng tử nếu cần. Chỉ softmax khi hợp đồng yêu cầu cho logits. Không áp lại lên probabilities. Không suy ngưỡng từ ví dụ §11.5. Lưu dự đoán tách khỏi lựa chọn cuối.
- Đưa kết quả kèm định danh yêu cầu về ViewModel, có thể gắn ID ở lớp điều phối nếu interface chỉ nhận đường dẫn. Bỏ qua kết quả khi đổi ảnh, hủy hoặc đổi hồ sơ. Chờ inference đang dùng kết thúc trước khi đóng interpreter. Dọn buffer và tệp tạm khi an toàn.
- Model thiếu hoặc sai contract → `MODEL_UNAVAILABLE`. Lỗi native khi chạy → `INFERENCE_FAILED`. Nhãn hợp lệ chưa có món → `FOOD_NOT_FOUND`. Mỗi lỗi có lối vào S10. Không gửi ảnh lên mạng để thay thế.

## Bằng chứng cần thu

- So sánh trên cùng ảnh fixture giữa Keras, TFLite và Flutter. Đối chiếu tensor trước inference, sai số output theo dung sai đã chọn cho dtype, thứ tự Top-k và food ID. Thử ảnh dọc, ảnh ngoài lớp, hoán đổi hai nhãn cùng số lớp, mất metadata và yêu cầu cũ trả muộn. Xem TC05–TC08.
- Ghi Accuracy, Top-3, precision/recall/F1 theo lớp, Macro F1, confusion matrix, lỗi chấp nhận hoặc từ chối ảnh ngoài phạm vi và kích thước model. Tách mục tiêu tham khảo Accuracy và Macro F1 từ 0,80 với kết quả đo.
- Đo cold/warm, warm-up, số lần lặp, median và p95 trên Android thật. Tách thời gian interpreter khỏi tổng thời gian từ xác nhận ảnh tới S07. Ghi thiết bị, OS, RAM, CPU/delegate, build mode và phiên bản. Median inference dưới 2 giây là mục tiêu. Kiểm tra thêm 20 lần quét liên tiếp theo TC33.
- Khi có kết quả thật, lưu báo cáo theo phiên bản trong `ml/reports`, kèm manifest, seed, thư viện, hash, phương pháp và hạn chế. Thiếu dữ liệu hoặc thiết bị thì chỉ rõ phần chưa đo và có thể dùng test giả lập để kiểm tra hợp đồng, không tuyên bố chất lượng model.
