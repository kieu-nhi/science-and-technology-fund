# QUYẾT ĐỊNH ĐO LƯỜNG — Bước "Chẩn đoán & làm sạch dữ liệu"

**Dữ liệu gốc:** `Tong_hop_1.xlsx` — panel 59 mã CP × 8 năm (2018–2025) = 472 quan sát
**Dữ liệu sau làm sạch:** `data_clean.csv` — 53 mã CP × 8 năm = 424 quan sát

---

## 1. Xử lý 46 ô thiếu Quỹ 356 (Quỹ phát triển KH&CN)

**Chẩn đoán:** 46/472 ô thiếu, tập trung ở biến "14. Quỹ phát triển khoa học và công nghệ". Xác minh với nhóm: các ô trống này **là do BCTC gốc không ghi nhận dòng này**, không phải lỗi thu thập dữ liệu.

**Bước 1 — Đo mức độ thiếu theo từng DN:** tính tỷ lệ số năm thiếu / tổng số năm quan sát của mỗi mã CP.

**Bước 2 — Loại các DN thiếu quá nhiều (≥ 50%):** 6 mã CP có tỷ lệ thiếu ≥ 50% (**HRC, CTW: 5/8 năm = 62.5%; CLC, BWE, PHC, PHR: 4/8 năm = 50%**) bị loại toàn bộ khỏi mẫu — vì nếu fill-forward trên các DN này, phần lớn chuỗi RDI sẽ là số suy diễn chứ không phải số thật, có nguy cơ làm sai lệch kết quả hồi quy. → 6 DN × 8 năm = **48 quan sát bị loại**.

**Bước 3 — Fill-forward (ffill) cho phần thiếu còn lại (< 50%):** theo hướng dẫn của GVHD — "missing data là time series thì dùng fill forward chứ không interpolate" — áp dụng lệnh `carryforward` (Stata) tương đương `pandas.groupby().ffill()`: điền giá trị Quỹ 356 bị trống bằng giá trị năm gần nhất *liền trước* của cùng DN.

**Bước 4 — Xử lý phần còn sót (thiếu ngay năm đầu chuỗi, ffill không có giá trị trước đó để lấy):** gán = 0, với lý do BCTC không ghi nhận dòng này ở năm đầu tiên nhiều khả năng vì DN **chưa trích lập quỹ**.

**Minh bạch hoá:** tạo biến `rdi_imputed` (=1 nếu giá trị Quỹ 356 là suy diễn từ ffill/gán 0, =0 nếu là số thật từ BCTC) — còn lại **20/424 quan sát (4.7%)** được đánh dấu imputed sau khi đã loại 6 DN thiếu nhiều. Biến này được giữ trong `data_clean.csv` để phục vụ kiểm định độ vững (robustness check) ở bước hồi quy.

---

## 2. Kiểm tra vốn chủ sở hữu âm

Rà soát toàn bộ 424 quan sát: **không có quan sát nào có VCSH âm** (biến `flag_vcsh_am` = 0 cho tất cả). Không cần loại quan sát nào vì lý do này, nhưng vẫn giữ lại biến cờ `flag_vcsh_am` trong dữ liệu để tái kiểm tra nếu cập nhật thêm dữ liệu mới.

---

## 3. Tính các biến

| Biến | Công thức | Loại |
|---|---|---|
| ROA | LNST / Tổng tài sản | Stock |
| ROE | LNST / VCSH | Stock |
| RDI | Quỹ 356 / Tổng tài sản | Stock |
| ΔRDI | RDI(t) − RDI(t−1) | Flow |
| RDI² | RDI² (tính lại **sau khi** winsorize RDI) | Stock |
| ΔRDI² | ΔRDI² (tính lại **sau khi** winsorize ΔRDI) | Flow |
| Size | ln(Tổng tài sản) | Stock |
| Age | Năm quan sát − Năm thành lập | Stock |
| Lev | Nợ phải trả / Tổng tài sản | Stock |
| Liq | Tài sản ngắn hạn / Nợ ngắn hạn | Stock |
| Tang | TSCĐ hữu hình / Tổng tài sản | Stock |
| Grow | (DTT(t) − DTT(t−1)) / DTT(t−1) | Flow |

*Lưu ý kỹ thuật đã phát hiện & sửa (áp dụng trực tiếp trong dofile, không cần vá tay):* ban đầu RDI², ΔRDI² được tính **trước** khi winsorize RDI, ΔRDI, dẫn đến sai lệch nhỏ ở 4–6 quan sát (giá trị bình phương không khớp với biến gốc đã bị winsorize). Đã sửa thứ tự trong dofile: **winsorize RDI, ΔRDI trước (Bước 4) → tính RDI² = RDI², ΔRDI² = ΔRDI² sau** — đảm bảo mọi lần chạy lại dofile đều tự động nhất quán, không phát sinh lại lỗi này.

ΔRDI và Grow bị thiếu ở **năm đầu tiên của mỗi DN** (53 quan sát) do không có năm gốc để tính chênh lệch — đây là hệ quả tự nhiên của biến flow trong panel data, không phải lỗi.

---

## 4. Winsorize

Áp dụng winsorize 1%/99% hai đuôi (`winsor2, cuts(1 99)`) cho các biến tỷ lệ: **ROA, ROE, RDI, ΔRDI, Lev, Liq, Tang, Grow** — nhằm giảm ảnh hưởng của giá trị cực đoan lên kết quả hồi quy mà không xóa quan sát.

---

## 5. Dummy

- **Ngành:** 8 nhóm ngành (Nguyên vật liệu, Năng lượng, Tiện ích, Tiêu dùng thiết yếu, Công nghệ thông tin, Chăm sóc sức khỏe, Công nghiệp, Tiêu dùng không thiết yếu) → 8 biến dummy `d_nganh1`–`d_nganh8`.
- **Năm:** 8 năm (2018–2025) → 8 biến dummy `d_year1`–`d_year8`.
- **COVID:** = 1 nếu năm ∈ {2020, 2021}, = 0 các năm khác.

---

## 6. Tóm tắt mẫu cuối cùng

- **Số quan sát:** 424 (từ 472 gốc, loại 48 do 6 DN thiếu Quỹ 356 ≥ 50%)
- **Số DN:** 53 (từ 59 gốc)
- **Số năm:** 8 (2018–2025), panel cân bằng
- **Tỷ lệ Quỹ 356 còn suy diễn (ffill/gán 0):** 4.7% tổng mẫu — mức chấp nhận được, có biến `rdi_imputed` để kiểm định độ vững.
- **Outlier:** đã ghi nhật ký (`nhat_ky_outlier.csv`), **chưa xóa quan sát nào** — winsorize đã xử lý phần đuôi phân phối, phần còn lại cần đánh giá thêm ở bước mô hình hoá.

## 7. Cần xin ý kiến GVHD (⚑)

- ✅ **[ĐÃ CHỐT — xem mục 9.5]** Ngưỡng loại DN "thiếu ≥ 50%": đã chạy robustness so sánh 4 ngưỡng (giữ hết/≥40%/≥50%/≥60%), θ₁/θ₂ ổn định qua mọi ngưỡng → **giữ ≥50%** làm chuẩn chính, không cần đổi.
- ✅ **[ĐÃ CHỐT — xem mục 8.3]** Định nghĩa dummy COVID: GV xác nhận mở rộng 2020-2022 làm định nghĩa chính, giữ 2020-2021 làm robustness.

---

## 8. CẬP NHẬT TUẦN 2 — Bổ sung theo phản hồi GV cho mô hình TWFE với L.RDI

### 8.1. Đổi biến giải thích chính: L.RDI (trễ 1 kỳ) thay vì RDI(t)
**Lý do:** (a) độ trễ tự nhiên của tác động R&D — đầu tư năm nay khó tạo lợi nhuận ngay năm đó; (b) tránh nhân quả ngược — quỹ 356 được trích từ chính lợi nhuận, nên RDI(t) và ROA(t) có thể tương quan chỉ vì cùng bị ảnh hưởng bởi lợi nhuận năm đó, không phải vì R&D "gây ra" lợi nhuận.

**Hệ quả:** N giảm từ 424 xuống **371** (mất 53 quan sát do lấy độ trễ). Mọi bảng kết quả từ Tuần 2 trở đi dùng N=371, không dùng lại N=424.

### 8.2. `rdi_imputed` phải lag theo L.RDI
Biến cờ `rdi_imputed` gốc đánh dấu theo năm t. Khi đổi sang L.RDI (năm t−1), phải tạo `l_rdi_imputed = L.rdi_imputed` để phản ánh đúng độ tin cậy của biến giải thích thực sự đang dùng.

**Tỷ lệ L.RDI là số suy diễn (sau lag): 5,39%** (N=371) — khác với 4,7% đã báo cáo ở mục 6 (con số đó tính theo RDI năm t, không lag). Từ Tuần 2 trở đi, dùng 5,39% khi mô tả mức độ tin cậy của biến giải thích chính.

### 8.3. COVID: mở rộng 2020-2022 (đã được GV xác nhận)
- Biến chính `covid` = 1 nếu năm ∈ {2020, 2021, 2022}.
- Biến robustness `covid_2021` = 1 nếu năm ∈ {2020, 2021} (định nghĩa gốc, giữ song song).
- **Lưu ý kỹ thuật quan trọng:** trong mô hình FE (TWFE), biến `covid` bị year fixed effects hấp thụ hoàn toàn (cộng tuyến hoàn hảo) — không thể đưa trực tiếp vào FE/RE. Chỉ dùng được ở Pooled OLS. Trong FE/RE, dùng biến tương tác `L.RDI × covid` thay thế.

### 8.4. RDI² là kiểm định phụ, không phải kết quả chính (headline)
Đặt RDI² ở một bước riêng (Bước 3 trong `Tuan2_TWFE.do`), tách khỏi mô hình tuyến tính đơn chính (Bước 2), đúng theo yêu cầu GV.

### 8.5. Kiểm định lựa chọn FE vs RE: đổi từ Hausman sang Mundlak/CRE
`xtoverid` (kiểm định được đề xuất ban đầu để thay Hausman cổ điển khi có cluster SE) **không chạy được** trên máy do lỗi tương thích phiên bản (đã thử 3 cách khắc phục). Theo hướng dẫn của GV, thay bằng **kiểm định Mundlak / Correlated Random Effects (CRE)** — mở rộng mô hình RE bằng trung bình theo doanh nghiệp (within-firm mean) của mọi biến thay đổi theo thời gian, kiểm định đồng thời hệ số nhóm biến mean này bằng 0. Kiểm định này robust với cluster SE, không đòi hỏi giả định RE hiệu quả như Hausman cổ điển — chạy được hoàn toàn trong Stata, không phụ thuộc gói ngoài như `ivreg2`.

Chạy cho cả mô hình ROA và ROE bậc hai (Bước 2 và Bước 4 trong `Tuan2_TWFE.do`).

### 8.6. Giả thuyết H2: xác nhận diễn giải theo "diminishing returns" (lợi suất giảm dần)
Kết quả mô hình bậc hai cho hình dạng chữ U **ngược** (∩): hệ số L.RDI dương, L.RDI² âm — ngược với giả thuyết H2 ban đầu (kỳ vọng chữ U thuận). Đã trao đổi với GV; **GV xác nhận diễn giải theo hướng lợi suất giảm dần (diminishing returns) là phù hợp hơn**: "đầu tư lúc đầu giúp ích, khi quá tay thì thành gánh nặng". Từ Tuần 2 trở đi, H2 và toàn bộ phần Lý thuyết/Thảo luận sẽ viết theo hướng này, không còn theo khung "chữ U" ban đầu.

### 8.7. Bổ sung VIF (có trong yêu cầu gốc Tuần 2, trước đó bị bỏ sót)
Kiểm tra đa cộng tuyến giữa các biến kiểm soát bằng `estat vif` sau mô hình chính (Bước 2). Quy tắc: VIF > 10 là dấu hiệu đáng lo, VIF > 5 cần lưu ý.

### 8.8. Robustness ngưỡng loại DN (R-a) — đã hoàn tất, xem mục 9.5
So sánh hệ số L.RDI qua 4 ngưỡng loại doanh nghiệp thiếu dữ liệu Quỹ 356 (giữ hết/≥40%/≥50% hiện dùng/≥60%), chạy lại toàn bộ pipeline làm sạch từ `Tong_hop_1.xlsx` cho từng ngưỡng (script `Ra_Robustness_Nguong.do`). **Kết quả: θ₁, θ₂ ổn định qua cả 4 ngưỡng — xem mục 9.5.**

---

## 9. CẬP NHẬT TUẦN 3 — Phản hồi GV ngày 04/10/2026 (5 điều cần hoàn thiện + 5 kiểm định mới)

### 9.1. VIF — sửa lỗi tính thiếu L.RDI² (Điều 1)
- **Lỗi phát hiện:** `estat vif` trước đó chạy trên mô hình **thiếu** L.RDI² → Mean VIF=1,63 (sai, không phản ánh đúng mô hình bậc hai đang dùng).
- **Quyết định sửa:** `estat vif` phải chạy trên `reg` có đầy đủ L.RDI² như mô hình bậc hai thực tế đang ước lượng (Bước 2/3 trong `Tuan2_TWFE_FIXED.do`).
- **Kết quả đúng:** VIF(L.RDI)=10,73; VIF(L.RDI²)=9,81 — cao do cộng tuyến cơ học X–X² (bình thường, không phải đa cộng tuyến giữa biến kinh tế độc lập); các biến kiểm soát khác VIF≤2,09; Mean VIF=2,77.
- **GV xác nhận (04/10/2026):** đúng chuẩn phương pháp, không cần làm gì thêm.

### 9.2. Mundlak/CRE — sửa thiếu m_ln_age, df=8→9 (Điều 2)
- **Lỗi phát hiện:** kiểm định Mundlak/CRE thiếu biến trung bình `m_ln_age`, do nhầm tưởng ln(Age) gần như time-invariant (sai — tuổi DN tăng mỗi năm) → df=8 (thiếu 1 bậc tự do).
- **Quyết định sửa:** thêm `m_ln_age = mean(ln_age) by(ma_cp2)` vào đủ 9 biến trung bình (L.RDI, L.RDI², Size, ln(Age), Lev, Liq, Tang, Grow, L.RDI×COVID).
- **Kết quả đúng:** df=9 cho cả ROA và ROE. ROA: χ²(9)=23,07, p=0,0060 (ý nghĩa 1%); ROE: χ²(9)=20,63, p=0,0144 (ý nghĩa 5%).
- **GV xác nhận (04/10/2026):** đúng, kết luận FE không đổi.

### 9.3. Turning point mô hình flow — không báo cáo số cụ thể (Điều 3)
- **Lỗi phát hiện:** bản thảo trước báo cáo turning point cụ thể (−0,0146) cho mô hình flow (ΔRDI) dù hệ số bậc hai ΔRDI² không có ý nghĩa thống kê (ROA p=0,639; ROE p=0,674).
- **Quyết định:** không báo cáo turning point cho mô hình flow; chỉ viết "không xác định được điểm ngoặt có ý nghĩa kinh tế ở mô hình flow". Turning point chỉ báo cáo cho mô hình stock (L.RDI): 0,0254 (p<0,001).
- **GV xác nhận (04/10/2026):** đúng.

### 9.4. Giải thích khoảng trống N=424→413 ở nhánh robustness "giữ hết" (Điều 4)
- **Quyết định:** footnote trong manuscript mục 4.5 giải thích: nhánh "giữ hết" dựng lại từ 59 DN gốc × 8 năm = 472 (trước lag) → sau lấy L.RDI, mỗi DN mất 1 năm đầu → N=472−59=413. Khác với mẫu chính N=371 (53 DN sau loại 6 DN thiếu ≥50%, rồi mới lag: 424−53=371).
- **GV xác nhận (04/10/2026):** đúng, footnote có thể rút ngắn khi hoàn thiện (chưa làm, không gấp).

### 9.5. Robustness ngưỡng loại DN — 4 ngưỡng, kết quả ổn định
| Ngưỡng loại DN | N | Số DN | θ₁ (L.RDI) | θ₂ (L.RDI²) |
|---|---|---|---|---|
| Giữ hết (gán 0) | 413 | 59 | 1,9791 (se=0,8527) | −37,4614 (se=17,8946) |
| ≥40% | 371 | 53 | 1,9950 (se=0,8995) | −39,2927 (se=18,8390) |
| ≥50% (hiện dùng) | 371 | 53 | 1,9950 (se=0,8995) | −39,2927 (se=18,8390) |
| ≥60% | 399 | 57 | 1,8933 (se=0,8660) | −36,8433 (se=18,5530) |

**Quyết định:** giữ ngưỡng ≥50% làm chuẩn chính — θ₁, θ₂ ổn định qua cả 4 ngưỡng (θ₁: 1,89–2,00; θ₂: −39,3 đến −36,8), kể cả khi giữ nguyên toàn bộ 59 DN.

### 9.6. Năm kiểm định robustness bổ sung (Điều 5) — đã hoàn tất, diễn giải đã sửa theo GV
| # | Kiểm định | Kết quả thật (từ log Stata) | Ghi chú sau phản hồi GV |
|---|---|---|---|
| 1 | Utest (Lind-Mehlum, dạng ∩) | ROA p=0,0449; ROE p=0,0491 | Đạt nhưng ở biên — đã sửa manuscript thành "ủng hộ dạng ∩ ở mức ý nghĩa 5%, không phải kết quả vững chắc" |
| 2 | Placebo lead (F.RDI) | ROA p=0,549; ROE p=0,586 (N=318) | Đạt — đã thêm giải thích vì sao chỉ chạy tuyến tính (power quá thấp cho bậc hai ở N=318) |
| 3 | Lag-2 (L2.RDI) | Không ý nghĩa (tuyến tính p=0,402; bậc hai p=0,432/0,143); L2.RDI²=−29,11 cùng dấu/cùng bậc độ lớn với θ₂ chính (−39,29) | Đã viết lại: KHÔNG kết luận "hiệu ứng không lan sang lag 2" — chỉ "chưa tìm thấy bằng chứng ở lag 2, không thể kết luận không tồn tại" |
| 4 | Winsor 5/95 | Tuyến tính vẫn mạnh (coef=0,967, p=0,005); bậc hai mất ý nghĩa (p=0,494), độ lớn còn ~40% (−16,57 so với −39,29) | **Phát hiện quan trọng nhất của tuần** — đã nêu rõ: phần θ₁ (R&D có lợi) rất vững; phần θ₂ (quá ngưỡng thì hại) mong manh hơn, cần DML kiểm chứng phi tham số |
| 5a | Xtserial | Không cài được (thiếu mạng tới nguồn Stata Journal) | Bỏ qua, ghi nhận minh bạch trong manuscript |
| 5b | Xttest3 | χ²(53)=8167,78, p=0,0000 → có phương sai thay đổi theo nhóm | Ủng hộ cluster SE là chuẩn đúng |
| 5c | Xtscc (Driscoll-Kraay) | L.RDI=1,9950 (SE=0,8545, còn ý nghĩa 10%); L.RDI²=−39,2927 (SE=21,3207, mất ý nghĩa, SE tăng từ 18,84) | Đã thêm lập luận T=7: DK SE hội tụ kém khi T ngắn, trích dẫn Cameron & Miller (2015, JHR) — cluster SE vẫn là chuẩn chính |

**Bảng xuất:** `Robustness5_Placebo_Lag2_Winsor.xls`.

### 9.7. Chuẩn sai số chuẩn chính thức: cluster-robust SE theo doanh nghiệp
- **Quyết định chốt:** cluster-robust SE theo doanh nghiệp (`vce(cluster ma_cp2)`) là **chuẩn chính của toàn bộ nghiên cứu**, áp dụng cho mọi mô hình trong Bảng 2/2b.
- **Lý do:** (i) xttest3 xác nhận có phương sai thay đổi theo nhóm; (ii) 53 doanh nghiệp (cụm) đáp ứng ngưỡng khuyến nghị tối thiểu (≥30–40 cụm) cho suy diễn cluster-robust tin cậy (Cameron & Miller, 2015).
- Driscoll-Kraay SE (xtscc) chỉ là đối chiếu tham khảo có hạn chế riêng (cần T lớn để hội tụ, nghiên cứu chỉ có T=7) — không phải chuẩn so sánh ngang hàng.
- **[HOÀN TẤT 05/10/2026]** Wild cluster bootstrap (`boottest l_rdi2`, `boottest l_rdi`, cluster theo DN, wild, reps=999, seed=12345, script `Buoc10_WildBootstrap.do`). **Kết quả (Kịch bản B — p≥0,05 cho l_rdi2):**

| Mô hình | Hệ số | t(52) | p-value |
|---|---|---|---|
| ROA | L.RDI | 2,2210 | 0,0290 |
| ROA | L.RDI² | −2,0886 | **0,0731** |
| ROE | L.RDI | 1,8433 | 0,0701 |
| ROE | L.RDI² | −1,8769 | **0,1031** |

- **Quyết định:** hệ số bậc hai L.RDI² **không đạt ý nghĩa 5%** dưới wild cluster bootstrap ở cả ROA và ROE — đây là kiểm định suy diễn chặt nhất, phù hợp nhất với 53 cụm. Kết hợp với winsor 5/95 (p=0,494) và Driscoll-Kraay SE cũng làm θ₂ mất ý nghĩa, **3/4 kiểm định suy diễn thay thế không xác nhận độ cong ∩ ở mức 5%**; chỉ cluster SE tiệm cận (p=0,042) và utest (p=0,045, cùng dựa trên suy diễn tiệm cận) cho kết quả có ý nghĩa.
- **Đã viết lại trong `V1_Manu_Tuan2.md`:** Tóm tắt, mục 4.6(6), và "Tổng kết mục 4.6" — H2 (độ cong ∩) hạ xuống mức "bằng chứng ủng hộ sơ bộ, chưa vững chắc, cần kiểm chứng độc lập bằng DML", không còn phát biểu như kết quả chắc chắn. θ₁ (tác động dương tuyến tính) vẫn được giữ là "rất vững" — không bị ảnh hưởng.
- **Cần báo cáo GV ngay theo đúng chỉ dẫn mục 1.3 phản hồi Tuần 3** (Kịch bản B): "độ mạnh của H2 cần được viết lại ngay trong bản thảo theo hướng bằng chứng ở mức biên" — đã thực hiện; việc còn lại là gửi bản thảo cập nhật cho GV xem.

### 9.8. Quy ước đặt tên biến — đổi sang "Quỹ 356" (theo huong_dan_proxy_quy_356.md, Điều 4 mục 1.2 phản hồi GV)
- **Quyết định:** biến giải thích chính **không gọi là "cường độ đầu tư R&D"** đơn độc; tên chuẩn là **"cường độ tích lũy Quỹ phát triển KH&CN (TK 356)"**. Mã biến trong dofile **giữ nguyên** `rdi`/`l_rdi`/`l_rdi2` (không đổi tên trong code, để tránh phải sửa lại toàn bộ script/pipeline đang chạy ổn định); chỉ đổi **nhãn hiển thị và văn bản diễn giải** trong manuscript, bảng biểu, và các phát biểu giả thuyết/kết quả/hàm ý chính sách.
- **Đã áp dụng trong `V1_Manu_Tuan2.md`:** Hộp thuật ngữ ở đầu bản thảo; câu nối ở giả thuyết H2; định nghĩa proxy đầy đủ ở mục 3.1 (Phương pháp); footnote ở mục 5 (Bảng số liệu); mục 6 mới "Hạn chế đo lường" (3 điểm: proxy đo cam kết không đo chi tiêu thực tế; liên hệ cơ học với lợi nhuận qua quy định trích lập ≥10% LNST theo NĐ 13/2020; ý nghĩa biến không đồng nhất giữa DN bắt buộc/tự nguyện trích lập).
- **Đơn vị chuẩn hoá chính:** Quỹ 356 / Tổng tài sản — giữ nguyên, chưa đổi.
- **Chưa thực hiện (xem mục 10 — việc còn lại):** Kiểm tra 2 (trần trích lập 30% VĐL + chuẩn hoá theo Quỹ/VĐL — đang chờ bổ sung dữ liệu Vốn điều lệ), Kiểm tra 3 (tương tác bắt buộc×tự nguyện — cần mã ngành KH&CN), Kiểm tra 4 (đối chiếu với DN có công bố R&D thật, nếu có dữ liệu). **Kiểm tra 1 đã hoàn tất — xem mục 9.9.**

### 9.9. Kiểm tra 1 — Liên hệ cơ học giữa quyết định trích lập Quỹ 356 và lợi nhuận (HOÀN TẤT 05/10/2026)
Script `Buoc11_KiemTra1_LienHeLoiNhuan.do` (N=371, biến `tai_san`/`lnst` là xấp xỉ từ `size`/`roa` vì `data_clean.dta` không có mức tuyệt đối — xem cảnh báo trong dofile).

**(1) L.RDI phụ thuộc ROA/ROE cùng kỳ (năm t−1):**

| Mô hình | Hệ số | SE (cluster) | t | p |
|---|---|---|---|---|
| L.RDI ~ ROA(t−1) | 0,0140201 | 0,0058565 | 2,39 | **0,020** |
| L.RDI ~ ROE(t−1) | 0,0065478 | 0,0034059 | 1,92 | 0,060 |

→ Hệ số dương cả hai, có ý nghĩa 5% với ROA (biên với ROE) → **xác nhận có liên hệ cơ học** giữa quyết định trích lập quỹ năm t−1 và lợi nhuận năm t−1, đúng như dự đoán từ quy định trích lập ≥10% LNST (NĐ 13/2020).

**(2a) Mô hình ROA chính (M4_FE_quad) có thêm kiểm soát L.LNST xấp xỉ:**

| Hệ số | Mô hình gốc (không kiểm soát) | Mô hình có kiểm soát L.LNST | Thay đổi |
|---|---|---|---|
| L.RDI | 1,994969 (p=0,031) | 2,003832 (p=0,031) | Không đổi |
| L.RDI² | −39,29267 (p=0,042) | −38,53506 (p=0,047) | Không đổi dấu/độ lớn; vẫn có ý nghĩa 5% |
| L.LNST | — | 2,31e-06 (p=0,024) | Có ý nghĩa — xác nhận lợi nhuận kỳ trước có liên hệ riêng với ROA, như kỳ vọng |

**Kết luận — Kịch bản A (theo đúng quy tắc đặt ra trong dofile):** hệ số L.RDI/L.RDI² **giữ nguyên dấu, độ lớn gần như không đổi, và vẫn có ý nghĩa ở mức 5%** sau khi kiểm soát LNST kỳ trước xấp xỉ. Kết luận chính của mô hình **không đổi** khi tính đến kênh đồng thời cơ học riêng của proxy Quỹ 356. Vì đây là Kịch bản A, **không cần báo cáo GV khẩn** theo quy tắc trong dofile — chỉ cần ghi 1 câu vào manuscript.

**(2b) Proxy tham khảo `trich_lech` (biến động quỹ/LNST cùng kỳ, không phải "tỷ lệ trích lập" thật vì có thể âm):** hệ số dương, p<0,001 trong mô hình ROA đơn biến — thêm một chỉ dấu cho liên hệ cơ học, nhưng chỉ mang tính tham khảo do hạn chế dữ liệu (xem cảnh báo trong dofile), không dùng làm kết quả chính.

**Hành động:** đã thêm 1 câu vào manuscript mục 6 "Hạn chế đo lường" xác nhận đã kiểm tra thực nghiệm và kết luận không đổi (xem bản cập nhật `V1_Manu_Tuan2.md`).

### 9.10. Kiểm tra 2 — KHÔNG KHẢ THI do thiếu dữ liệu "Vốn điều lệ" (xác nhận 05/10/2026)
- **Đã kiểm tra file dữ liệu tổng hợp gốc** (`a._Data_ver_1.xlsx`, 59 mã CP × 8 năm = 472 dòng, 13 cột) — đây là nguồn dữ liệu thô dùng để dựng `data_clean.dta`. File có đủ số liệu **tuyệt đối thật**: Tổng tài sản, Quỹ 356 (số dư), LNST, VCSH, Doanh thu thuần — nhưng **không có cột "Vốn điều lệ"**.
- Cột gần nhất có sẵn là **"D. VỐN CHỦ SỞ HỮU"** (VCSH/tổng equity = vốn góp + lợi nhuận giữ lại + các quỹ khác) — **không thể dùng thay cho Vốn điều lệ** vì Nghị định 13/2020/NĐ-CP quy định trần trích lập 30% tính theo **vốn điều lệ** (chỉ phần vốn góp đã đăng ký), không theo VCSH. Dùng sai biến sẽ cho ra ngưỡng trần sai.
- **Quyết định:** Kiểm tra 2 **không thể chạy được** với dữ liệu hiện có trong cả `data_clean.dta` và file tổng hợp gốc. Đây là hạn chế dữ liệu, cần nguồn BCTC bổ sung riêng (thường nằm ở "Thuyết minh báo cáo tài chính" hoặc "Bản cáo bạch", không nằm trong Bảng cân đối kế toán chuẩn) nếu muốn làm kiểm tra này. **Giữ `Buoc12_KiemTra2_TranVaChuanHoa.do` ở trạng thái chờ**, không xoá — có thể chạy lại nếu sau này có nguồn dữ liệu đó.
- **Cơ hội phụ phát hiện được:** file `a._Data_ver_1.xlsx` có số liệu tuyệt đối thật cho Tổng tài sản/Quỹ 356/LNST — có thể dùng để làm lại Kiểm tra 1 (mục 9.9) với số liệu chính xác thay vì xấp xỉ `tai_san=exp(size)`, `lnst=roa*tai_san`. Không bắt buộc (Kiểm tra 1 đã kết luận Kịch bản A ngay cả với số xấp xỉ), để tuỳ chọn cho giai đoạn hoàn thiện bản nộp cuối.

### 9.11. Bổ sung 2 — utest sau khi center L.RDI (HOÀN TẤT 06/10/2026, log đầy đủ, CHƯA diễn giải)
Script `Buoc13_BoSung2_UtestCenter.do` (N=371). **Chỉ ghi số thật từ log, chưa rút kết luận — theo đúng yêu cầu "báo thầy trước, đừng vội diễn giải".**

| Mô hình | l_rdi_c (coef, p) | l_rdi_c² (coef, p) | utest overall t | utest overall p | Extreme point |
|---|---|---|---|---|---|
| ROA | 1,477514 (p=0,033) | −39,29267 (p=0,042) | 1,73 | 0,0449 | 0,0188014 |
| ROE | 2,13285 (p=0,080) | −56,8331 (p=0,067) | 1,68 | 0,0491 | 0,0187642 |

**Đối chiếu với utest gốc (chưa center, Bước 9):** ROA p=0,0449; ROE p=0,0491 — **giống hệt** p-value centered. Hệ số bình phương (l_rdi_c² = −39,29267 cho ROA) cũng giống hệt hệ số gốc (đúng về mặt toán học: phép dời trục chỉ đổi hệ số tuyến tính/hằng số, không đổi hệ số bình phương).

**Hành động:** gửi nguyên log cho GV cùng với kết quả Bổ sung 3 (mục 9.12) — chưa viết câu diễn giải nào vào manuscript cho mục này.

### 9.12. Bổ sung 3 — Mô hình phân phối lag, L.RDI + L2.RDI cùng 1 hồi quy (HOÀN TẤT 06/10/2026, log đầy đủ, CHƯA diễn giải)
Script `Buoc14_BoSung3_LagDist.do`. **N=318** (thấp hơn N=371 của mô hình chính, vì mất thêm 1 năm đầu cho L2.RDI). Chỉ ghi số thật từ log — theo đúng yêu cầu "báo thầy trước, đừng vội diễn giải".

**Mô hình ROA:**
| Biến | Hệ số | SE (cluster) | p |
|---|---|---|---|
| L.RDI | 2,401648 | 1,042027 | 0,025 |
| L.RDI² | −38,86396 | 16,9619 | 0,026 |
| L2.RDI | −0,9431264 | 1,125046 | 0,406 |
| L2.RDI² | 1,412967 | 17,51967 | 0,936 |

**Mô hình ROE:**
| Biến | Hệ số | SE (cluster) | p |
|---|---|---|---|
| L.RDI | 3,486035 | 1,636836 | 0,038 |
| L.RDI² | −53,50628 | 26,59595 | 0,049 |
| L2.RDI | −1,770895 | 1,976693 | 0,374 |
| L2.RDI² | 7,69712 | 28,11583 | 0,785 |

**VIF (từ `regress` tương đương, dùng chung cho cả 2 mô hình — đúng về toán học vì VIF chỉ phụ thuộc X, không phụ thuộc y):**
| Biến | VIF |
|---|---|
| L.RDI | 39,29 |
| L.RDI² | 28,50 |
| L2.RDI | 38,20 |
| L2.RDI² | 28,29 |
| Mean VIF | 9,60 |

**Hành động:** gửi nguyên log mục 9.11 (Bổ sung 2) và 9.12 (Bổ sung 3) cho GV cùng lúc. **Chưa rút kết luận, chưa sửa manuscript** cho đến khi GV phản hồi — đúng yêu cầu của người dùng ngày 06/10/2026.

### 9.13. Phản hồi của GV về Bổ sung 2 & 3 (nhận 07/10/2026, file `tong_ket_bosung2_3_va_huong_dan_dien_giai.md`)

**Bổ sung 2 — GV xác nhận ĐÓNG, không cần thêm gì:** "Center chỉ dịch trục, không thay đổi dạng hàm khớp, không thay đổi turning point, không thay đổi ý nghĩa của độ cong." GV cho đúng 1 câu footnote để đưa vào manu (không bảng, không đoạn văn):
> *"Kết quả không đổi khi biến L.RDI được center (dịch trục về trung bình) trước khi lập phương; phép dời trục chỉ thay đổi tham số hoá của hệ số tuyến tính chứ không thay đổi dạng hàm ước lượng."*
**Đã thêm câu này vào `V1_Manu_Tuan2.md` mục 4.6(1), ngay sau đoạn utest.**

**Bổ sung 3 — GV yêu cầu CHẠY THÊM 1 lệnh trước khi viết:** với VIF cao (~28–39) giữa các biến độ trễ, GV nói rõ **KHÔNG được diễn giải hệ số riêng lẻ** của L2.RDI/L2.RDI² (không ổn định dưới cộng tuyến cao). Câu hỏi đúng là "độ trễ 2 có thêm giải thích được gì ngoài độ trễ 1 không?" — trả lời bằng **joint test** (`test l2_rdi l2_rdi2` sau mô hình phân phối lag), không phải p-value từng hệ số riêng lẻ.

- **GV dự đoán:** joint test sẽ KHÔNG có ý nghĩa (p≥0,05). **GV yêu cầu: "Nếu kết quả khác dự đoán, báo tôi trước khi viết."**
- **Script đã gửi:** `Buoc15_BoSung3_JointTest.do` — chạy `xtreg` (giống Bước 14) rồi `test l2_rdi l2_rdi2` cho cả ROA và ROE.
- **✅ KẾT QUẢ (nhận 07/10/2026): ĐÚNG NHƯ GV DỰ ĐOÁN** — joint test KHÔNG có ý nghĩa ở cả hai mô hình:
  - ROA: F(2,52) = 1,61, p = **0,2090**
  - ROE: F(2,52) = 1,92, p = **0,1570**
  - Vì khớp dự đoán của GV, **không cần dừng lại báo GV trước khi viết** (điều kiện "nếu khác dự đoán mới phải báo trước" không xảy ra) — đã viết thẳng vào manuscript theo đúng mẫu câu GV cho, điền số thật.
- **Đoạn văn mẫu GV cho (chỉ điền SAU khi có F/p thật từ joint test):**
  > "Kiểm tra phân phối độ trễ. ... Test đồng thời trên cả hai hệ số độ trễ 2 [F(2,...) = ...; p = ...] [không bác bỏ/bác bỏ] giả thuyết không, cho thấy độ trễ 2 năm không mang thêm sức giải thích đáng kể ngoài độ trễ 1 năm..."
- **Quy tắc diễn giải GV nhấn mạnh:** dùng cụm **"không mang thêm sức giải thích đáng kể"** — KHÔNG viết "không có tác động ở độ trễ 2 năm" (quá mạnh so với bằng chứng ở N=318 + cộng tuyến cao). KHÔNG dùng hệ số riêng lẻ L2.RDI=−0,94 (p=0,406) để kết luận "lag 2 không tác động".
- **Vị trí trong manu:** gộp vào mục 4.6(3) "Phân tích độ trễ bổ sung" (đã có lag-2 riêng biệt, thêm phần phân phối lag đồng thời). Bảng VIF đưa xuống phụ lục, chính văn chỉ 1 câu: "VIF giữa các biến độ trễ cao (≈28–39), phản ánh tính bền của Quỹ 356 theo thời gian."
- **Không so sánh trực tiếp** hệ số lag-1 giữa mô hình chung (N=318, 4 biến RDI) và mô hình chính (N=371, 2 biến RDI) — khác N, khác thông số hoá. Chỉ được nói: "trong cả hai thiết lập, cặp độ trễ 1 đều giữ ý nghĩa ở mức 5%."

**GV xác nhận toàn bộ phần TWFE đã đóng** (mô hình chính + 4 ngưỡng robustness + 5 kiểm định Tuần 3 + wild bootstrap + Bổ sung 2 + Bổ sung 3 sau khi có joint test) — **không chạy thêm mô hình TWFE nào nữa**.

### ✅ 9.14. XÁC NHẬN: PHẦN TWFE CHÍNH THỨC HOÀN TẤT (07/10/2026)
Đã viết đoạn văn hoàn chỉnh mục 4.6(3b) trong `V1_Manu_Tuan2.md` với số thật từ joint test (F(2,52)=1,61, p=0,2090 cho ROA; F(2,52)=1,92, p=0,1570 cho ROE), đúng mẫu câu và quy tắc diễn giải GV cho (dùng "không mang thêm sức giải thích đáng kể", không dùng "không có tác động"; không diễn giải hệ số L2.RDI/L2.RDI² riêng lẻ do VIF cao). Bổ sung 2 cũng đã đóng với 1 câu footnote ở mục 4.6(1).

### Ghi chú kỹ thuật (08/10/2026): phát hiện lại số liệu tuyệt đối thật khi chuẩn bị GitHub repo
Khi chuẩn bị gói code để gửi GVHD (file `data_clean_3.csv` người dùng cung cấp để đối chiếu), phát hiện file dữ liệu sạch **đã có sẵn các biến mức tuyệt đối thật**: `tongts` (tổng tài sản), `quy356` (số dư Quỹ 356), `lnst` (LNST), `vcsh`, `dtt`, `tsnh`, `tscd`, `nopt`, `nonh`. Điều này có nghĩa phần xấp xỉ dùng trong Kiểm tra 1 (mục 9.9: `tai_san=exp(size)`, `lnst=roa*tai_san`) **không thực sự cần thiết** — số liệu gốc đã có sẵn trong `data_clean`. Không ảnh hưởng đến kết luận đã có (Kịch bản A đã được xác nhận và GV đã đóng phần TWFE), chỉ ghi nhận minh bạch; nếu cần làm lại Kiểm tra 1 với số liệu chính xác tuyệt đối (không bắt buộc), có thể dùng các biến này trực tiếp thay vì xấp xỉ. Vẫn xác nhận: **không có cột "Vốn điều lệ"** trong file này — Kiểm tra 2 tiếp tục không khả thi (xem mục 9.10).

**Không còn việc TWFE nào cần chạy thêm.** Toàn bộ các mục 10.1, 10.2, 10.5, 10.6, 10.8 trong danh sách việc còn lại nay đã hoàn tất. **Trọng tâm tuyệt đối chuyển sang Tầng DML** theo đúng chỉ đạo GV (Phần 4 trong `tong_ket_bosung2_3_va_huong_dan_dien_giai.md`) — đặc biệt đường cong dose-response kiểm tra đỉnh ∩ có tồn tại phi tham số trong vùng [1,66%; 3,42%] hay không. Lưu ý kỹ thuật GV nhắc: fold chia theo `ma_cp2` (firm_id), không chia rời từng quan sát.

---

## 10. Việc còn lại (chưa chạy / chưa hoàn tất, xếp theo thứ tự ưu tiên GV đưa ra ngày 04/10/2026)

1. ✅ **[HOÀN TẤT]** Wild cluster bootstrap — xem mục 9.7. Kết quả: Kịch bản B (L.RDI² không đạt 5%).
2. ✅ **[HOÀN TẤT 05/10/2026]** Kiểm tra 1 (`huong_dan_proxy_quy_356.md`) — xem mục 9.9. Kết quả: Kịch bản A (kết luận không đổi sau khi kiểm soát LNST kỳ trước xấp xỉ).
3. ⛔ **[KHÔNG KHẢ THI — xác nhận 05/10/2026, xem mục 9.10]** Kiểm tra 2: đã kiểm tra `a._Data_ver_1.xlsx` (file tổng hợp gốc) — không có cột "Vốn điều lệ" (chỉ có VCSH, không thể dùng thay). Giữ nguyên là hạn chế dữ liệu, không chạy được trừ khi có nguồn BCTC khác bổ sung.
4. Kiểm tra 3 (tùy chọn, cần dữ liệu mã ngành KH&CN): tương tác bắt buộc × tự nguyện trích lập quỹ.
5. ✅ **[HOÀN TẤT 07/10/2026]** Bổ sung 2: utest sau khi center L.RDI — GV xác nhận đóng, đã viết 1 câu footnote vào manu mục 4.6(1). Xem mục 9.11, 9.13.
6. ✅ **[HOÀN TẤT 07/10/2026]** Bổ sung 3: mô hình phân phối lag + joint test (F(2,52)=1,61 p=0,2090 ROA; F(2,52)=1,92 p=0,1570 ROE, đúng dự đoán GV) — đã viết đoạn văn hoàn chỉnh vào manu mục 4.6(3b). Xem mục 9.12, 9.13, 9.14.
7. Tìm trích dẫn thực tế cho câu "một số nghiên cứu khác trên dữ liệu VN cũng dùng Quỹ 356 làm proxy" (manuscript mục 6 hiện để placeholder "chưa xác minh" — không được đưa vào bản nộp chính thức nếu chưa có trích dẫn thật). **Còn lại duy nhất của phần TWFE.**
8. ✅ **[HOÀN TẤT]** Đã điền kết quả wild bootstrap vào manuscript mục 4.6(6) và chốt kết luận H2.
9. ⭐ **[ƯU TIÊN TUYỆT ĐỐI TỪ ĐÂY]** Chuẩn bị môi trường DML (R+DoubleML hoặc Python+doubleml/econml) theo lộ trình Tuần 4–5 GV đưa ra; ghi quyết định chọn công cụ/learner/cách chia fold vào mục 11 (sẽ thêm khi bắt đầu Tuần 4) **trước khi chạy** — không ghi sau khi đã thấy kết quả. Trọng tâm: đường cong dose-response kiểm tra đỉnh ∩ trong vùng [1,66%; 3,42%]; fold chia theo `ma_cp2`, không chia rời quan sát.

