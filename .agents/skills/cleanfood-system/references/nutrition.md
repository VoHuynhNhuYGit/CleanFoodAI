# Nguồn, phép tính và tổng hợp

README §12, §13.3, §13.5 và §14.1–14.2. Dùng cùng logic cho quét, thư viện và nhập tay. Các ví dụ ở đây là dữ liệu tổng hợp cho kiểm thử.

## Từ nguồn về 100 g phần ăn được

1. Đối chiếu food ID, dạng chế biến, đơn vị, phần ăn được và nguồn thực tế. Ghi mã tham chiếu, phiên bản, ngày truy cập, phương pháp, điều kiện sử dụng và giả định. Bảng thành phần Việt Nam và USDA là nguồn ứng viên. Không lấy số từ tên gần giống.
2. Hỗ trợ `direct`, `converted`, `recipe_estimate` và `user_entered`. Với nguồn theo phần, cần `serving_g` dương hữu hạn. Tính từng chất `N100 = N_serving × 100 / serving_g`. Đổi kJ sang kcal bằng cách chia 4,184 và giữ đơn vị gốc trong metadata. Không đổi ml, chén hoặc phần sang gram khi thiếu hệ số phù hợp.
3. Với công thức định lượng, cộng `gram_i × N100_i / 100` cho nguyên liệu rồi nhân 100 và chia khối lượng thành phẩm dương. Ghi giả định về nước, dầu, hao hụt. Nếu thiếu dữ liệu một chất thì đánh dấu thiếu hoặc nêu rõ tổng phần biết. Không thay cả món bằng một nguyên liệu.
4. Phân tích số theo locale trước khi vào domain. Không tự đoán định dạng mơ hồ. Gram phải hữu hạn và lớn hơn 0. Mỗi giá trị dinh dưỡng là null hoặc số hữu hạn không âm. Từ chối kết quả tràn. Thiếu khác với 0. Giữ dữ liệu gốc khi cần rà soát bất thường.

## Tính cho một món đã xác nhận

Với mỗi trường kcal, protein, carbohydrate, fat, trả null nếu tham chiếu trường đó null, còn lại tính `weightG × N100 / 100`. Ghi riêng các trường thiếu. Lưu độ chính xác gốc, cộng trước khi làm tròn. Gợi ý UI là kcal nguyên và macro một chữ số thập phân. Không tính kcal từ điểm AI hay mặc định suy kcal từ macro.

| Ca kiểm thử | Dữ liệu | Mong đợi |
| --- | --- | --- |
| TC09 | Mỗi 100 g có 110 kcal, 7 g protein, 12 g carb, 3,6 g fat. Ăn 400 g | 440 kcal, 28 g, 48 g, 14,4 g |
| TC10 | Giảm còn 200 g | 220 kcal, 14 g, 24 g, 7,2 g |
| TC11 | 0, âm, vô cực, NaN hoặc input sai | Chưa tính, không cho lưu |
| TC12 | Fat null, protein 0 | Fat thiếu, protein vẫn 0, không vẽ tỷ lệ riêng cho món |
| Bổ sung | Hai mục mỗi mục 0,49 kcal | Tổng gốc 0,98 kcal trước khi định dạng |
| Bổ sung | Nguồn cho 220 kcal trên phần 200 g | Chuẩn hóa 110 kcal/100 g |

## Tổng hợp

Nhóm theo hồ sơ và ngày ăn gốc. Với mỗi chất, duy trì tổng phần biết, số mục biết và số mục thiếu. Nếu số biết bằng 0, không xuất 0 làm tổng. Giữ riêng ngày trống không có mục. Trung bình kỳ bằng tổng các giá trị đã biết chia cho số ngày có ít nhất một giá trị đã biết của đúng chất đó. Nếu mẫu số 0, hiện thiếu. Ghi mẫu số, ngày ghi nhận và số mục thiếu.

Tỷ lệ năng lượng macro chỉ dùng tập mục có đủ cả protein, carb và fat. Cộng gram trên chính tập đó rồi tính `P = 4 × protein`, `C = 4 × carbs`, `F = 9 × fat`. Tỷ lệ mỗi thành phần bằng `100 × thành phần / (P + C + F)` khi mẫu số dương. Nêu số mục được tính trên tổng số mục. Không thay kcal nguồn. Nếu tất cả macro bằng 0, ẩn tỷ lệ.

Mục tiêu chọn bản ghi có `effective_date` mới nhất không sau ngày hiển thị cho đúng hồ sơ, kể cả bản tắt. Chỉ so sánh khi bật, đích hợp lệ và chỉ số có số liệu. Nếu tổng thiếu một phần, gắn chú thích ngay cạnh tiến độ.
