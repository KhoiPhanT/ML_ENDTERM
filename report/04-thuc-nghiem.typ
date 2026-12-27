#import "common.typ": tbl, pct, decimal

= Thực nghiệm và đánh giá

== Dữ liệu thực nghiệm

Nguồn Kaggle phiên bản 3 [1] gồm 19.239 dòng và 110 cột trong tệp cầu thủ nam FIFA 22. Nhóm lưu bản gốc cục bộ, kiểm tra cột bắt buộc rồi giới hạn đầu vào ở 12 điểm kỹ năng. Cột ID và danh sách vị trí phục vụ đối chiếu. Các cột vị trí đội bóng, đội tuyển, điểm tổng và điểm được tính cho từng vị trí không thuộc bộ đặc trưng.

#figure(
  tbl(
    (1.9fr, 1fr, 0.8fr, 1fr),
    ([Kiểm tra hoặc xử lý], [Trước], [Loại], [Sau]),
    ([Đọc CSV], [19.239], [0], [19.239]),
    ([Ép kiểu 12 điểm kỹ năng], [19.239], [0], [19.239]),
    ([Kiểm tra ID thiếu], [19.239], [0], [19.239]),
    ([Kiểm tra ID trùng], [19.239], [0], [19.239]),
    ([Kiểm tra nhãn thiếu], [19.239], [0], [19.239]),
    ([Loại thủ môn], [19.239], [2.132], [17.107]),
    ([Gán nhãn và lưu tuyến phụ], [17.107], [0], [17.107]),
  ),
  caption: [Số dòng trước và sau từng bước, từ `data_audit.csv`.],
)

Cả 12 cột kỹ năng có 0 ô thiếu gốc, 0 giá trị chuyển kiểu lỗi và 0 điểm ngoài khoảng 1–99. Kiểm tra ID và nhãn cho kết quả 0 ID thiếu, 0 ID trùng, 0 nhãn thiếu và 0 mã vị trí chưa ánh xạ. Do đó, thao tác làm thay đổi số dòng trong lần chạy là loại 2.132 thủ môn để khớp phạm vi bài toán. Bộ điền trung vị có sẵn trong pipeline nhưng lần chạy này không có ô kỹ năng cần điền.

Mã vị trí ngoài sân quan sát được được gộp theo bảng dưới. Nhóm giữ thứ tự mã nguồn để tạo nhãn tham chiếu, đồng thời giữ tập các tuyến khác nhau cho phân tích phụ.

#tbl(
  (1fr, 3fr), ([Nhãn], [Mã vị trí quan sát được]),
  ([Hậu vệ], [CB, LB, RB, LWB, RWB]),
  ([Tiền vệ], [CDM, CM, CAM, LM, RM]),
  ([Tiền đạo], [ST, CF, LW, RW]),
)

#figure(
  tbl(
    (1.3fr, 1fr, 1fr, 1fr, 1fr),
    ([Tập], [Hậu vệ], [Tiền vệ], [Tiền đạo], [Tổng]),
    ([Train], [4.475], [4.923], [2.576], [11.974]),
    ([Validation], [959], [1.055], [552], [2.566]),
    ([Test], [960], [1.055], [552], [2.567]),
  ),
  caption: [Chia phân tầng xấp xỉ 70/15/15 với seed 42. Mỗi ID xuất hiện đúng một tập.],
)

#figure(
  image("evidence/train_skills.png", width: 94%),
  caption: [Ba chỉ số đại diện trong tập train. HV: Hậu vệ; TV: Tiền vệ; TĐ: Tiền đạo.],
)
Trong tập train, trung vị điểm dứt điểm tăng từ 34 ở Hậu vệ lên 56 ở Tiền vệ và 66 ở Tiền đạo. Ở tắc bóng đứng, trung vị lần lượt là 66, 56 và 26. Chuyền ngắn có trung vị 67 ở Tiền vệ và 61 ở hai tuyến còn lại. Các phân bố có phần chồng lấn, cho thấy vì sao cần xét nhiều kỹ năng khi dự đoán.

Các tham số tiền xử lý được học từ phần fit. Ví dụ sau khi fit lại trên train + validation, điểm dứt điểm có min 10 và max 95. Một cầu thủ trong test có điểm 58 được biến đổi thành (58 − 10) / (95 − 10) = 0,5647. Các bảng chất lượng theo cột và thống kê trước/sau có trong bằng chứng thực nghiệm.

== Cấu hình mô hình và môi trường

Thực nghiệm chạy trên Apple M4 Pro (arm64), bộ nhớ 48 GiB, macOS 26.6.2. Nhóm dùng Python 3.14.4, NumPy 2.5.5 và pandas 3.1.2 để xử lý dữ liệu, scikit-learn 1.10.0 để huấn luyện và đánh giá, Matplotlib 3.11.2 để tạo hình và Typst 0.15.1 để biên dịch báo cáo.

KNN bỏ phiếu đều và dùng Min–Max. Thử k thuộc {3, 5, 9, 15}, kết hợp Euclid và Manhattan. Cây dùng Gini và thử độ sâu {3, 5, 8}. Hai mô hình được chọn theo macro-F1 validation. Khi hòa điểm, ưu tiên cây nông hơn, k nhỏ hơn và Euclid khi k vẫn bằng. Sau khi chốt, các mô hình fit lại trên train + validation và đánh giá trên cùng test.

== Phương pháp đánh giá

Accuracy là tỷ lệ dự đoán đúng theo nhãn tham chiếu. Precision của một lớp tính trên số dự đoán vào lớp đó; recall tính trên toàn bộ mẫu thật thuộc lớp đó. F1 là trung bình điều hòa của precision và recall. Macro-F1 là trung bình F1 của ba lớp, cho mỗi lớp trọng số ngang nhau. Ma trận nhầm lẫn đặt nhãn tham chiếu theo hàng và dự đoán theo cột. Tỷ lệ khớp tuyến phụ được phân tích riêng, theo số lỗi của nhóm nhiều tuyến.

== Kết quả thực nghiệm

#let validation = csv("evidence/validation.csv").slice(1)
#figure(
  tbl(
    (1fr, 1.4fr, 0.8fr),
    ([Mô hình], [Cấu hình], [Macro-F1]),
    ..validation.map(row => (
      if row.at(0) == "tree" [Cây Gini] else [KNN],
      if row.at(0) == "tree" [Độ sâu #row.at(1).split(".").first()] else [k = #row.at(3).split(".").first(), #row.at(4)],
      pct(row.at(2)),
    )).flatten(),
  ),
  caption: [Toàn bộ cấu hình đã thử trên validation.],
)

#let results = csv("evidence/test_metrics.csv").slice(1)
#figure(
  tbl(
    (1.35fr, 0.8fr, 0.8fr, 0.8fr),
    ([Mô hình], [Số mẫu], [Accuracy], [Macro-F1]),
    ..results.map(row => (
      (baseline: "Lớp đa số", tree: "Cây Gini", knn: "KNN").at(row.at(0)),
      row.at(1), pct(row.at(2)), pct(row.at(3)),
    )).flatten(),
  ),
  caption: [So sánh các mô hình đã chốt trên cùng tập test.],
)

#let per-class = csv("evidence/per_class.csv").slice(1)
#figure(
  tbl(
    (1.0fr, 1.0fr, 0.8fr, 0.8fr, 0.8fr, 0.7fr),
    ([Mô hình], [Lớp], [Precision], [Recall], [F1], [Số mẫu]),
    ..per-class.map(row => (
      (baseline: "Đa số", tree: "Cây Gini", knn: "KNN").at(row.at(0)), row.at(1),
      pct(row.at(2)), pct(row.at(3)), pct(row.at(4)), row.at(5),
    )).flatten(),
  ),
  caption: [Chỉ số theo từng nhóm vị trí.],
)
#figure(
  grid(columns: (1fr, 1fr), gutter: 10pt,
       image("evidence/confusion_knn.png", width: 100%),
       image("evidence/confusion_tree.png", width: 100%)),
  caption: [Ma trận nhầm lẫn test của KNN (trái) và cây Gini (phải).],
)

== Phân tích và so sánh

Trên validation, cấu hình được chọn là KNN k = 15, Euclid (83,97%) và cây Gini độ sâu 8 (80,52%). Ở k = 15, chênh lệch giữa Euclid và Manhattan là khoảng 0,04 điểm phần trăm. Dãy k đã thử cho thấy kết quả tăng từ k = 3 đến k = 15 trong lần chia này. Kết quả đó chỉ xác định cấu hình tốt nhất trong phạm vi đã thử.

Trên test, KNN đạt macro-F1 83,63%, cao hơn cây Gini khoảng 2,49 điểm phần trăm và cao hơn baseline 64,21 điểm phần trăm. Baseline dự đoán mọi mẫu là Tiền vệ, nên accuracy bằng tỷ lệ lớp Tiền vệ trong test. Hậu vệ có F1 cao nhất ở cả hai mô hình học. Với KNN, 119 trong 552 tiền đạo bị gán thành Tiền vệ. Đây là ô lỗi lớn nhất trong ma trận KNN.

#let cohorts = csv("evidence/cohorts.csv").slice(1).filter(row => row.at(1) == "Tất cả")
#figure(
  tbl(
    (0.9fr, 1fr, 0.7fr, 0.6fr, 0.9fr, 1fr),
    ([Mô hình], [Nhóm], [Mẫu], [Lỗi], [Tỷ lệ sai], [Lỗi khớp tuyến phụ]),
    ..cohorts.map(row => (
      if row.at(0) == "knn" [KNN] else [Cây Gini],
      if row.at(2) == "True" [Nhiều tuyến] else [Một tuyến],
      row.at(3), row.at(4), pct(row.at(5)), row.at(6),
    )).flatten(),
  ),
  caption: [Sai số theo số tuyến trong dữ liệu tham chiếu.],
)

== Thảo luận

KNN sai 11,34% ở nhóm một tuyến và 32,23% ở nhóm nhiều tuyến. Xu hướng này xuất hiện trong cả ba nhãn tham chiếu: từ 6,49% lên 31,03% ở Hậu vệ, từ 13,27% lên 29,52% ở Tiền vệ, và từ 16,78% lên 39,53% ở Tiền đạo. Trong 185 lỗi của KNN ở nhóm nhiều tuyến, 179 lỗi dự đoán khớp một tuyến phụ. Đây là thống kê mô tả trên lần chia này; cách gán nhãn chính ảnh hưởng trực tiếp tới số lỗi.

Ba ví dụ từ tập test cho thấy cách đọc dự đoán:

- ID 113555 có vị trí `ST`. KNN dự đoán Tiền đạo, trùng nhãn tham chiếu.
- ID 139064 có `CDM, CB`. KNN dự đoán Hậu vệ, khác nhãn chính Tiền vệ nhưng khớp tuyến phụ.
- ID 214099 có `CM, LW`. KNN dự đoán Hậu vệ, nằm ngoài cả hai tuyến được ghi.

KNN cung cấp các hồ sơ gần nhất để xem cơ sở của dự đoán, nhưng sự gần nhau thay đổi theo tập kỹ năng và cách chuẩn hóa. Cây Gini dễ đọc theo ngưỡng, đồng thời có thể nhạy với cấu hình giới hạn độ sâu. Độ chính xác dựa trên điểm số của FIFA 22 ở một lần chia phân tầng. Phạm vi áp dụng phù hợp là phân tích hồ sơ kỹ năng trong dữ liệu này; để dùng cho một phiên bản khác cần kiểm tra lại dữ liệu và phân bố vị trí.
