= Kết luận và hướng phát triển

Đồ án đã xây dựng quy trình từ CSV FIFA 22 đến dự đoán và đánh giá ba nhóm vị trí, có nhật ký làm sạch và phép chia tái lập. Trên 2.567 mẫu test, KNN k = 15 và Euclid đạt accuracy 83,99% và macro-F1 83,63%. Cây Gini độ sâu 8 đạt macro-F1 81,14%, so với 19,42% của baseline lớp đa số. Mô hình KNN đạt mục tiêu phân loại cao hơn hai đối chứng trong lần chia đã dùng.

Cầu thủ có nhiều tuyến là nhóm KNN sai thường xuyên hơn. Phần lớn các lỗi trong nhóm này vẫn khớp một tuyến phụ của nguồn. Vì thế, nhãn tham chiếu một lớp hữu ích cho so sánh đồng nhất nhưng bỏ qua một phần của hồ sơ cầu thủ đa năng. Kết quả giới hạn ở cầu thủ ngoài sân của FIFA 22 và bộ kỹ năng đã chọn.

Hướng phát triển là thử dự đoán đa nhãn và đánh giá trên phiên bản khác hoặc trên một nhóm cầu thủ được tách theo nguồn. Một nghiên cứu tiếp theo có thể kiểm tra liệu thay đổi tập kỹ năng có làm thay đổi chất lượng dự đoán ở các vị trí giáp ranh.

= Tài liệu tham khảo

+ [1] Stefano Leone. #link("https://www.kaggle.com/datasets/stefanoleone992/fifa-22-complete-player-dataset")[FIFA 22 Complete Player Dataset], Kaggle, phiên bản 3. Tệp `players_22.csv`, dữ liệu thu thập từ SoFIFA.
+ [2] Nhóm học phần Machine Learning. Bài tập d9/d11 về KNN và d12 về cây quyết định; mẫu báo cáo cuối kỳ do học phần cung cấp.
+ [3] Scikit-learn. #link("https://scikit-learn.org/stable/modules/neighbors.html")[Nearest Neighbors] và #link("https://scikit-learn.org/stable/modules/tree.html")[Decision Trees].
+ [4] Scikit-learn. #link("https://scikit-learn.org/stable/modules/model_evaluation.html")[Metrics and scoring].

= Phụ lục

== Mã nguồn và cách thực thi

Địa chỉ repo dự án: #link("https://github.com/KhoiPhanT/ML_ENDTERM")[KhoiPhanT/ML_ENDTERM]. Trong bản làm việc, `README.md` hướng dẫn lấy dữ liệu, môi trường và chạy lại. Mã nguồn ở `src/`. Bảng và hình đối chiếu ở `report/evidence/`.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m src.run --audit-only --output outputs/audit
python -m src.run --data dataset/raw/players_22.csv --output outputs/run
python -m src.manual_example
```

SHA-256 của CSV gốc, các lớp, bộ cột, seed và cấu hình chốt được lưu trong `report/evidence/run_metadata.json`. Bằng chứng bổ sung gồm nhật ký làm sạch, bảng chất lượng từng cột, bảng dữ liệu theo tập/lớp, bảng thử validation, ma trận nhầm lẫn và bảng lỗi theo tuyến. Lần chạy cục bộ tạo danh sách chia và dự đoán theo ID để có thể kiểm lại các bảng tổng hợp.
