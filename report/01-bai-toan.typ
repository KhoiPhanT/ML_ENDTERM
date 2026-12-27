= Giới thiệu bài toán
#label("intro")

Trong FIFA 22, một cầu thủ có thể có các điểm kỹ năng tương tự cầu thủ ở tuyến khác và đồng thời được liệt kê ở nhiều vị trí. Đồ án nghiên cứu mức độ có thể suy ra *nhóm vị trí tham chiếu* từ các điểm kỹ năng ngoài sân. Bài toán có ba lớp: Hậu vệ, Tiền vệ và Tiền đạo. Mô hình KNN còn trả về các cầu thủ gần nhất để giải thích dự đoán bằng hồ sơ kỹ năng.

== Đầu vào, đầu ra và phạm vi

Đầu vào là 12 điểm kỹ năng thành phần, gồm dứt điểm, chuyền ngắn và dài, rê bóng, kiểm soát bóng, tăng tốc, tốc độ chạy, thể lực, sức mạnh, cắt bóng, nhận thức phòng ngự và tắc bóng đứng. Điểm kỹ năng và vị trí lấy từ tệp `players_22.csv` của bộ *FIFA 22 Complete Player Dataset* [1]. Đầu ra chính là một nhãn nhóm vị trí. Đầu ra giải thích là các hồ sơ láng giềng và khoảng cách trong không gian kỹ năng sau chuẩn hóa.

Đề tài giới hạn ở cầu thủ nam ngoài sân trong một phiên bản Career Mode. Mã đầu tiên trong `player_positions` là nhãn tham chiếu theo quy ước của nhóm. Ví dụ `RW, RM` được chấm theo nhóm Tiền đạo; Tiền vệ vẫn được lưu như một nhóm vị trí phụ để đọc lỗi. Tương tự, `CB, LB` gồm hai mã nhưng chỉ thuộc tuyến Hậu vệ. Mô hình được đánh giá theo dữ liệu của trò chơi và quy ước này.

== Mục tiêu và câu hỏi nghiên cứu

1. Đo khả năng phân loại của KNN trên tập kiểm thử, đối chiếu với cây Gini và baseline dự đoán lớp đa số.
2. Xem khả năng phân loại thay đổi ra sao theo số láng giềng và cách tính khoảng cách trên tập validation.
3. Đo chênh lệch lỗi giữa cầu thủ được ghi nhận ở một tuyến và nhiều tuyến. Trong các lỗi ở nhóm nhiều tuyến, đếm bao nhiêu dự đoán vẫn khớp với tuyến phụ.
