# Phân loại nhóm vị trí cầu thủ FIFA 22 từ chỉ số kỹ năng

Đồ án Machine Learning của Phan Thiện Khởi (24110260) và Trần Nhật Tân (24110324). Mô hình dự đoán hậu vệ, tiền vệ hoặc tiền đạo từ điểm kỹ năng FIFA 22. KNN được so sánh với cây quyết định Gini và baseline dự đoán lớp đa số.

Xem [nguồn dữ liệu](dataset/README.md).

## Chạy thực nghiệm

Dùng Python 3.14 với các phiên bản thư viện trong `requirements.txt`. Chạy từ gốc repo sau khi đặt dữ liệu đúng vị trí.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m src.run --audit-only --output outputs/audit
python -m src.run --data dataset/raw/players_22.csv --output outputs/run
python -m src.manual_example
python -m src.demo 70 76 72 75 78 81 82 80 72 68 68 67
```

Lệnh audit xuất nhật ký từng bước, chất lượng theo cột, phép chia theo ID và thống kê tập train. Lệnh đầy đủ lưu bảng validation, test, ma trận nhầm lẫn, kết quả theo tuyến, ví dụ và cấu hình trong `outputs/run`. Demo nhận 12 điểm theo thứ tự được in bởi `python -m src.demo --help` và đọc mô hình được tạo bởi lần chạy cục bộ.

Xem [báo cáo cuối kỳ](report/bao-cao.pdf).

## Biên dịch báo cáo

Dùng Typst và font Times New Roman. Chạy `typst compile report/main.typ report/bao-cao.pdf` từ gốc repo. Các tệp trong `report/evidence/` là bảng và hình của lần thực nghiệm dùng cho PDF.
