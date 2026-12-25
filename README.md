# Tác động của đầu tư R&D (Quỹ 356) đến khả năng sinh lời của doanh nghiệp

Dữ liệu panel doanh nghiệp niêm yết Việt Nam, 53 mã CP × 8 năm (2018–2025), N=371 sau khi lấy độ trễ (L.RDI). Phương pháp: TWFE (giai đoạn hiện tại), tiến tới DML (giai đoạn tiếp theo).

## Cấu trúc thư mục

```
├── data/
│   └── data_clean.csv        # dữ liệu sạch đầu vào (424 quan sát trước lag, 53 DN × 8 năm)
├── do/
│   ├── 00_import_data.do     # import CSV, encode panel id, tạo lại covid_2021, lưu .dta
│   ├── 01_Tuan2_TWFE_FIXED.do
│   ├── 02_Buoc9_Robustness5.do
│   ├── 03_Buoc10_WildBootstrap.do
│   ├── 04_Buoc11_KiemTra1_LienHeLoiNhuan.do
│   ├── 05_Buoc12_KiemTra2_TranVaChuanHoa.do   # KHÔNG chạy được - xem ghi chú dưới
│   ├── 06_Buoc13_BoSung2_UtestCenter.do
│   ├── 07_Buoc14_BoSung3_LagDist.do
│   ├── 08_Buoc15_BoSung3_JointTest.do
│   └── 99_master.do           # chạy toàn bộ pipeline theo đúng thứ tự
├── docs/
│   ├── quyet_dinh_do_luong.md # nhật ký quyết định đo lường/phương pháp, đầy đủ số liệu thật
│   └── V1_Manu_Tuan2.md       # bản thảo TWFE (Tuần 2-3)
└── output/                    # bảng kết quả xuất ra + log chạy (tạo khi chạy 99_master.do)
```

## Cách chạy lại toàn bộ

1. Mở Stata, `cd` tới **thư mục gốc repo này** (thư mục chứa `do/`, `data/`, `docs/`).
2. Chạy:
   ```stata
   do "do/99_master.do"
   ```
3. Kết quả in ra console và lưu vào `output/master_run_log.log`; các bảng CSV (`bang2_twfe_ROA.csv`, `bang2b_twfe_ROE_flow.csv`) lưu trong `output/`.

Có thể chạy từng bước riêng lẻ bằng cách `do "do/0X_ten_file.do"` theo đúng thứ tự số, miễn là chạy trong **cùng 1 phiên Stata** liên tục từ bước 00.

## Ghi chú quan trọng

- **`05_Buoc12_KiemTra2_TranVaChuanHoa.do` sẽ tự dừng (không lỗi)**: kiểm tra trần trích lập 30% vốn điều lệ không chạy được vì dữ liệu hiện có (cả `data_clean.csv` và file tổng hợp gốc) không có cột "Vốn điều lệ" — chỉ có "Vốn chủ sở hữu" (không thể dùng thay, vì Nghị định 13/2020/NĐ-CP quy định trần tính theo vốn điều lệ). Xem `docs/quyet_dinh_do_luong.md` mục 9.10.
- **`data/data_clean.csv` là bản export CSV** của dữ liệu đã làm sạch; `00_import_data.do` tự tạo lại 2 điểm bị mất khi export CSV (biến panel id dạng số, và biến `covid_2021`) theo đúng định nghĩa đã chốt trong `quyet_dinh_do_luong.md` mục 8.3 — không phải số liệu suy đoán mới.
- **Mọi con số trong `docs/quyet_dinh_do_luong.md` và `docs/V1_Manu_Tuan2.md` đều trỏ tới log Stata thật**, không có số liệu nhập tay hay suy đoán ("không gõ tay, không nhớ miệng" — quy tắc gốc của đề tài).
- Phần TWFE đã được GVHD xác nhận hoàn tất (xem mục 9.14 trong `quyet_dinh_do_luong.md`). Giai đoạn tiếp theo: Double Machine Learning (DML), sẽ bổ sung vào repo này khi hoàn tất.

## Gói Stata cần cài (tự động cài khi chạy, cần có mạng)

`winsor2`, `utest`, `xtscc`, `xttest3`, `boottest`, `estout`, `outreg2`, `xtoverid` (một số gói như `xtserial` có thể không cài được nếu máy không có mạng tới nguồn phân phối — script đã xử lý để không dừng pipeline khi gặp trường hợp này).
