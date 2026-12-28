# CleanFoodAI 1.1.0 • SQLite và bản cài thử

## Chạy trên Windows

Giải nén ở thư mục mới. Giữ frontend và database cùng cấp. Nhấp build-android.cmd để tạo CleanFoodAI-demo.apk bằng Flutter SDK và Android SDK đã cấu hình. File thử nghiệm dùng chữ ký debug. Nếu đã cài bản khác chữ ký, Android sẽ từ chối cập nhật. Sao lưu trước mọi thao tác gỡ ứng dụng. CSV chỉ phục vụ đọc dữ liệu, chưa có chức năng nhập lại.

## iPhone

Dùng máy Mac có Flutter 3.41.9, Xcode, CocoaPods. Trong thư mục gốc, chạy bash build-ios.sh --check để kiểm tra biên dịch. Mở frontend/ios/Runner.xcworkspace bằng Xcode. Chọn Runner → Signing & Capabilities → Team, chọn mã bundle thuộc đội của bạn. Mã mặc định là vn.cleanfood.cleanfoodai. Kiểm tra đăng ký thiết bị và provisioning profile. Chạy bash build-ios.sh development để xuất IPA thử nghiệm cho thiết bị được cấp quyền. Bản App Store dùng bash build-ios.sh app-store và phân phối qua TestFlight. Không gửi khóa riêng hoặc mật khẩu trong chat.

## Dữ liệu

Ứng dụng đọc database/data/nutrition.json vào SQLite cleanfood.db trong giao dịch khi khóa metadata.seed khác b0-v2. Giữ schema v2, hồ sơ, món tự nhập, nhật ký và snapshot. Không cần cài server cho chế độ khách. File SQLite mẫu chỉ để kiểm tra bằng DB Browser for SQLite.

- 57 hồ sơ cũ, gồm Phở thịt và Cà ri gà. Phở là nhãn chung, hãy đổi nếu món không có thịt.
- 95 ước tính bằng hỗn hợp giả định 100 g. database/recipes/portions.json là số gram, ingredients.json chứa FDC ID và [kcal, protein, carbohydrate, lipid] trên 100 g. Mỗi chỉ tiêu bằng tổng gram × chỉ tiêu nguyên liệu / 100. Nguồn nguyên liệu https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_sr_legacy_food_csv_2018-04.zip
- Công thức minh họa cho đồ án, có nguyên liệu thay thế, chưa hiệu chỉnh theo hao hụt, nước và cách chế biến. Ví dụ dùng cá rô phi đại diện cho một số món cá, gạo nếp trắng đại diện cho xôi nếp than. Không dùng để lập chế độ ăn điều trị.
- Nem chua, mực khô trước khi nướng, trứng vịt lộn tham khảo https://monkey.edu.vn/ba-me-can-biet/gia-dinh/dinh-duong-gia-dinh/bang-thanh-phan-dinh-duong
- Nậm pịa, thịt trâu gác bếp và tiết canh giữ null. Tạo món riêng khi có nguồn phù hợp.
- Tái tạo sau khi cập nhật nguồn USDA bằng python database/tool/b0.py. Giữ thứ tự nhãn trong portions.json và tăng phiên bản seed khi thay dữ liệu. Không chạy riêng survey.py vì sẽ đưa danh mục về bản cũ.
Ứng dụng Android yêu cầu API 26 (Android 8) trở lên để dùng thư viện TFLite. Bản thử trong môi trường Linux biên dịch các module Android với compileSdk 36.
