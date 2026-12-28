CleanFoodAI | mode=full
Huấn luyện đủ các lớp.
Dataset: jeandeanny, Vietnamese Food Combined 2026, revision 695cc11845502d8af099f3e9a236d379e1a6eb48.
https://huggingface.co/datasets/jeandeanny/vn-food-combined-2026
Bản tổng hợp của Lê Anh Duy: https://www.kaggle.com/datasets/meowluvmatcha/vnfood-30-100
Các bộ nguồn: 30VNFoods, Vietnamese-foods-extended, 100 Vietnamese Food.
CC BY-NC-SA 4.0 https://creativecommons.org/licenses/by-nc-sa/4.0/
Biến đổi ảnh để huấn luyện: sửa hướng, cắt vuông, đổi kích thước và tăng cường tập train.
Đầu vào Flutter: [1,224,224,3] float32 RGB 0..255. Đầu ra: [1,103] softmax.
Tra cứu dinh dưỡng: https://viendinhduong.vn/vi/cong-cu-va-tien-ich/gia-tri-dinh-duong-mon-an
Bảng CSV chỉ chứa ID và nhãn gốc kèm mã biến thể mặc định. Chưa có số liệu kcal.
Nếu chỉ biết kcal/suất thì cần khối lượng của suất trước khi quy đổi sang kcal/100 g.
