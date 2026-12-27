#import "common.typ": tbl, flow
= Mô hình triển khai

== Kiến trúc tổng thể

#figure(
  grid(
    columns: (1fr,),
    row-gutter: 4pt,
    flow([CSV FIFA 22 → Kiểm tra/làm sạch → Gán nhãn và tách 12 kỹ năng → Chia theo ID]),
    grid(
      columns: (1fr, 1fr, 1fr), gutter: 7pt,
      flow([Train → fit tiền xử lý và mô hình]),
      flow([Validation → so sánh và khóa cấu hình]),
      flow([Test → giữ riêng tới bước đánh giá]),
    ),
    flow([Fit lại trên train + validation → Đánh giá test → Bảng so sánh và phân tích lỗi]),
    flow([Hồ sơ mới → Tiền xử lý đã fit → KNN → Nhãn và láng giềng theo khoảng cách]),
  ),
  caption: [Luồng dữ liệu huấn luyện, đánh giá và dự đoán.],
)

Một bộ dữ liệu chung gồm X (điểm kỹ năng), y (nhãn tham chiếu) và bảng vị trí nguồn được nối bởi ID. X đi vào các mô hình. Bảng vị trí nguồn chỉ được dùng để gán nhãn, tra cứu mẫu và phân tích lỗi. Khi demo, mô-đun KNN tải bộ tiền xử lý đã fit và trả nhãn cùng khoảng cách tới các hồ sơ tham chiếu.

== Các bước triển khai

1. Đọc tệp gốc, xác thực cột, kiểm tra kiểu dữ liệu, ID trùng, điểm thiếu hoặc ngoài miền kỹ năng và mã vị trí. Ghi số lượng trước/sau mỗi bước.
2. Tách cầu thủ trong phạm vi, ánh xạ mã đầu tiên thành một trong ba nhãn và lưu tuyến phụ. Chọn cột số rồi chia phân tầng theo nhãn tham chiếu.
3. Fit pipeline điền thiếu nếu cần, Min–Max và KNN trên train. So sánh các cấu hình trên validation. Cây dùng cùng bộ cột và chia tập, giữ thang điểm gốc sau bước xử lý thiếu.
4. Fit lại các cấu hình được chọn trên train + validation, dự đoán test và xuất bảng/hình. Giữ ID đi cùng từng dự đoán để tìm ca kiểm tra và phân tích tuyến phụ.

== Minh họa chạy tay

Ví dụ giả lập dùng hai kỹ năng là chuyền ngắn và tắc bóng, sáu cầu thủ trong tập fit, Euclid và k = 3. Hai cột có miền lần lượt là [40, 90] và [30, 90]. Cầu thủ mới có điểm (80, 60), nên vector sau Min–Max là ((80 − 40)/50, (60 − 30)/60) = (0,8; 0,5).

#figure(
  tbl(
    (0.45fr, 0.85fr, 0.85fr, 1fr, 1fr, 0.85fr),
    ([ID], [Chuyền], [Tắc bóng], [Nhãn], [Sau Min–Max], [Euclid tới mẫu mới]),
    ([H1], [40], [80], [Hậu vệ], [(0; 0,8333)], [0,8667]),
    ([H2], [50], [90], [Hậu vệ], [(0,2; 1)], [0,7810]),
    ([M1], [80], [55], [Tiền vệ], [(0,8; 0,4167)], [0,0833]),
    ([M2], [90], [60], [Tiền vệ], [(1; 0,5)], [0,2000]),
    ([F1], [55], [30], [Tiền đạo], [(0,3; 0)], [0,7071]),
    ([F2], [65], [40], [Tiền đạo], [(0,5; 0,1667)], [0,4485]),
  ),
  caption: [Dữ liệu và kết quả trung gian của một lần dự đoán bằng tay.],
)

Ví dụ với F2, $d_2 = sqrt((0.8-0.5)^2+(0.5-1/6)^2) approx 0.4485$. Ba láng giềng gần nhất theo thứ tự là M1, M2 và F2. Phiếu nhận được là Hậu vệ 0, Tiền vệ 2, Tiền đạo 1. Nhãn dự đoán là *Tiền vệ*. Mô-đun `src.manual_example` đối chiếu thứ tự, nhãn và khoảng cách với pipeline. Thí nghiệm thực chọn cấu hình trên validation (k = 15, Euclid), còn ví dụ k = 3 giúp kiểm tra từng phép tính bằng tay.

== Thuật toán

```text
FIT(X, y, k, khoảng_cách):
  Học trung vị từ X, điền các giá trị thiếu nếu có
  Học min và max trên X đã điền, biến đổi từng cột
  Lưu X đã biến đổi, y, tham số biến đổi, k và cách tính khoảng cách

PREDICT(hồ_sơ):
  Áp dụng thống kê đã học để điền và biến đổi hồ sơ
  Tính khoảng cách tới từng hồ sơ đã lưu
  Lấy k hồ sơ gần nhất và đếm phiếu theo nhãn
  Trả về nhãn có nhiều phiếu và danh sách láng giềng
```
