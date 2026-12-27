= Cơ sở lý thuyết và mô hình liên quan

== Kiến thức nền tảng

Đây là bài toán phân loại có giám sát. Mỗi mẫu có một vector số thực gồm các điểm kỹ năng và một nhãn tham chiếu. Tập train dùng để fit, tập validation dùng để chọn cấu hình, và tập test dùng để đánh giá sau khi chốt cấu hình. Phép chia được dùng chung cho toàn bộ phương pháp.

KNN dựa trên khoảng cách nên phạm vi biến thiên của từng cột có thể ảnh hưởng tới các láng giềng. Nhóm dùng Min–Max để đưa mỗi cột về một thang tham chiếu học từ tập fit. Với cột không hằng, phép biến đổi là:

$ x' = (x - x_"min") / (x_"max" - x_"min") $

Với hai vector đã biến đổi $u, v$, khoảng cách Euclid và Manhattan lần lượt là:

$ d_2(u,v) = sqrt(sum_(j=1)^p (u_j - v_j)^2) quad d_1(u,v) = sum_(j=1)^p abs(u_j - v_j) $

== Các phương pháp liên quan

*Baseline lớp đa số.* Đếm số mẫu theo lớp trong tập fit rồi dự đoán lớp có nhiều mẫu nhất. Baseline đặt mốc so sánh khi chỉ biết phân bố nhãn. Dự đoán phụ thuộc vào lớp phổ biến và không dùng hồ sơ kỹ năng.

*KNN.* Giai đoạn fit lưu các hồ sơ đã biến đổi cùng nhãn. Giai đoạn dự đoán tính khoảng cách, lấy k hồ sơ gần nhất và bỏ phiếu đều. Cách làm tiếp nối bài d9/d11 và có thể kiểm tra từng láng giềng trên một ví dụ nhỏ. KNN dễ giải thích bằng các mẫu tương tự nhưng chi phí suy luận tăng theo số mẫu lưu, và kết quả phụ thuộc vào thang đo, số láng giềng và tập đặc trưng.

*Cây quyết định Gini.* Cây phân chia mẫu tại mỗi nút bằng một điều kiện kỹ năng nhỏ hơn hoặc bằng một ngưỡng. Gini của nút chứa tỷ lệ lớp $p_j$ là $G = 1 - sum_j p_j^2$. Độ tốt của phép chia được xác định qua mức giảm Gini có trọng số theo kích thước hai nhánh. Cây cho quy tắc dự đoán bằng ngưỡng, phù hợp với kiến thức d12. Giới hạn độ sâu làm giảm độ phức tạp, đồng thời có thể bỏ qua một số mẫu có tổ hợp kỹ năng đặc biệt.

== Lựa chọn mô hình

KNN là trọng tâm vì đồ án cần giải thích dự đoán bằng các cầu thủ gần về kỹ năng và có thể minh họa bằng phép tính tay. Cây Gini cho một đối chứng dựa trên ngưỡng. Baseline cho biết mức kết quả có được chỉ từ phân bố nhãn. Chọn cấu hình của KNN và cây theo validation trước khi đánh giá cả ba trên test. Nhóm giữ số mô hình nhỏ để có thể đối chiếu dữ liệu, dự đoán và trường hợp lỗi.
