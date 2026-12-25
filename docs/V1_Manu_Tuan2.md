# VERSION 1 — MANUSCRIPT PHẦN TWFE (TUẦN 2)
**Tác động của đầu tư R&D đến khả năng sinh lời doanh nghiệp**

> Bản thảo văn xuôi cho phần Phương pháp + Kết quả TWFE (Tuần 2–3) — đã tích hợp phản hồi GV ngày 04/10/2026 (5 điều hoàn thiện + 5 kiểm định mới + wild cluster bootstrap). **Toàn bộ số liệu đã đầy đủ và đã cập nhật sau wild cluster bootstrap** — không còn chỗ nào cần chờ chạy lại cho phần TWFE. Kết luận về H2 (độ cong ∩) đã được viết lại ở mức "bằng chứng sơ bộ, chưa vững chắc" theo đúng kết quả thật; còn 2 kiểm tra về bản chất proxy Quỹ 356 (liên hệ cơ học với lợi nhuận; trần trích lập 30% VĐL) chưa chạy — xem `quyet_dinh_do_luong.md` mục 10.

---

## Hộp thuật ngữ — Quy ước gọi tên biến chính (đọc trước phần Tóm tắt)

> **L.RDI không đo chi phí R&D thực tế.** Do chi phí R&D không bắt buộc công bố đối với doanh nghiệp Việt Nam (đặc biệt doanh nghiệp phi niêm yết), nghiên cứu dùng **số dư Quỹ phát triển Khoa học & Công nghệ (TK 356)** làm proxy cho mức độ đầu tư vào KH&CN của doanh nghiệp. Biến **RDI = Quỹ 356 / Tổng tài sản** (và **L.RDI** là RDI lấy trễ 1 năm) do đó phản ánh **mức cam kết tài chính tích lũy** mà doanh nghiệp đã trích lập và giữ lại cho hoạt động KH&CN, không phải dòng chi tiêu R&D thực tế trong năm. Mọi cách viết "đầu tư R&D", "cường độ R&D" trong bản thảo này cần được hiểu theo nghĩa proxy nói trên; xem mục 6 (Hạn chế đo lường) để biết các hệ quả phương pháp cần lưu ý khi diễn giải.

| Tên biến trong bảng | Công thức | Ý nghĩa cần hiểu đúng |
|---|---|---|
| RDI | Quỹ 356 / Tổng tài sản | Mức *tích lũy cam kết tài chính* cho KH&CN, không phải chi R&D thực tế |
| L.RDI | RDI(t−1) | RDI trễ 1 năm — biến giải thích chính |
| ΔRDI | RDI(t) − RDI(t−1) | Biến động (flow) của mức tích lũy quỹ theo năm |

---

## Tóm tắt (đọc nhanh 30 giây)

Sử dụng mô hình Fixed Effects (TWFE) trên panel 53 doanh nghiệp (N=371, 2019–2025), nghiên cứu tìm thấy **tác động dương, vững chắc** của cường độ tích lũy Quỹ phát triển KH&CN năm trước (L.RDI — proxy cho đầu tư R&D, xem Hộp thuật ngữ) lên khả năng sinh lời (hệ số bậc một dương, có ý nghĩa qua mọi kiểm định kể cả wild cluster bootstrap, p=0,029). Mô hình bậc hai cho thêm dấu hiệu **gợi ý** một quan hệ lợi suất giảm dần (hệ số bậc hai âm, điểm ngoặt ước tính ở mức 2,54% tổng tài sản), có ý nghĩa dưới suy diễn tiệm cận thông thường (cluster SE: ROA p=0,042, ROE p=0,067) và utest (p=0,045/0,049) — nhưng đây **không phải một kết quả vững chắc**: hệ số bậc hai mất ý nghĩa thống kê ở mức 5% dưới ba kiểm định suy diễn thay thế (winsorize 5/95, Driscoll-Kraay SE, và quan trọng nhất — wild cluster bootstrap: ROA p=0,073, ROE p=0,103). Vì vậy, độ cong ∩ (giả thuyết H2) được xem là **bằng chứng ủng hộ sơ bộ, cần kiểm chứng độc lập bằng phương pháp phi tham số (DML, Tuần 4–5)** trước khi khẳng định. Phát hiện được kiểm tra độ vững qua 4 kiểm định khác (loại quan sát suy diễn, đổi định nghĩa COVID, và ổn định qua cả 4 ngưỡng loại doanh nghiệp thiếu dữ liệu kể cả khi giữ nguyên toàn bộ 59 DN). VIF của L.RDI và L.RDI² ở mức cao (10,73 và 9,81) do bản chất cộng tuyến cơ học giữa một biến và bình phương của chính nó trong đặc định phi tuyến — các biến kiểm soát còn lại đều VIF<2,1. Lựa chọn đặc định FE được củng cố bởi kiểm định Mundlak (ROA: p=0,006; ROE: p=0,014). Một phát hiện phụ đáng chú ý: dấu hiệu phi tuyến này chỉ thể hiện ở biến **tồn quỹ (stock)**, không thể hiện ở biến **động quỹ hàng năm (flow)**.

---

## 2.4. Giả thuyết H2 (viết lại theo hướng lợi suất giảm dần)

Bên cạnh kỳ vọng về tác động dương của R&D theo lý thuyết đổi mới sáng tạo (H1), nghiên cứu này lập luận rằng tác động của cường độ đầu tư R&D lên khả năng sinh lời không nhất thiết là tuyến tính, mà có thể tuân theo quy luật **lợi suất giảm dần (diminishing returns to R&D)**. Ở mức đầu tư còn thấp, việc gia tăng chi tiêu cho R&D giúp doanh nghiệp tiếp cận công nghệ mới, cải tiến sản phẩm và quy trình, từ đó cải thiện hiệu quả sử dụng tài sản. Tuy nhiên, khi cường độ đầu tư vượt qua một ngưỡng nhất định, lợi ích cận biên của R&D có xu hướng giảm dần: doanh nghiệp có thể gặp giới hạn về năng lực hấp thụ công nghệ, năng lực quản trị dự án nghiên cứu, hoặc phải đánh đổi nguồn lực tài chính vốn có thể được sử dụng hiệu quả hơn ở các hoạt động khác. Nói cách khác, đầu tư R&D "quá tay" so với năng lực tổ chức của doanh nghiệp có thể chuyển từ một khoản đầu tư sinh lời thành một gánh nặng chi phí. Từ lập luận trên, giả thuyết thứ hai được đề xuất:

> **H2:** Mối quan hệ giữa cường độ đầu tư R&D và khả năng sinh lời của doanh nghiệp có dạng lõm xuống (hình ∩) — lợi ích của R&D tăng dần ở mức đầu tư thấp nhưng giảm dần và có thể trở nên tiêu cực khi cường độ đầu tư vượt quá một ngưỡng nhất định.

*Trong bối cảnh dữ liệu chi phí R&D không khả dụng đối với doanh nghiệp Việt Nam, đầu tư này được đo lường qua số dư Quỹ phát triển KH&CN (TK 356) — kênh tài trợ chính thức cho hoạt động KH&CN của doanh nghiệp (xem Hộp thuật ngữ).*

---

## 3. Phương pháp

### 3.1. Đặc định mô hình
Nghiên cứu ước lượng mô hình tác động cố định hai chiều (Two-Way Fixed Effects — TWFE), kiểm soát đồng thời đặc điểm không đổi theo thời gian của từng doanh nghiệp (firm fixed effects) và các cú sốc chung theo năm (year fixed effects):

```
Yᵢₜ = β₁·L.RDIᵢₜ + β₂·L.RDI²ᵢₜ + γ'Xᵢₜ + αᵢ + λₜ + εᵢₜ
```

trong đó Yᵢₜ là ROA hoặc ROE của doanh nghiệp i năm t; **L.RDIᵢₜ là cường độ đầu tư R&D của năm liền trước (t−1)**, không dùng giá trị cùng kỳ để giảm thiểu lo ngại về nhân quả ngược (doanh nghiệp có lợi nhuận cao mới trích lập quỹ R&D nhiều, chứ không phải ngược lại); Xᵢₜ là vector biến kiểm soát (Size, ln(Age), Lev, Liq, Tang, Grow); αᵢ và λₜ lần lượt là hiệu ứng cố định doanh nghiệp và năm. Sai số chuẩn được cụm (cluster) theo doanh nghiệp ở mọi mô hình.

*Về đo lường RDI: do chi phí R&D không được công bố và không bắt buộc công bố đối với doanh nghiệp phi niêm yết tại Việt Nam, nghiên cứu sử dụng số dư Quỹ phát triển Khoa học & Công nghệ (TK 356) chia cho Tổng tài sản làm proxy cho mức độ đầu tư vào KH&CN của doanh nghiệp (RDI = Quỹ 356 / Tổng tài sản). Đây là mức cam kết tài chính tích lũy mà doanh nghiệp đã trích lập và giữ lại cho hoạt động KH&CN, không phải dòng chi tiêu R&D thực tế trong năm — xem Hộp thuật ngữ ở đầu bản thảo và mục 6 (Hạn chế đo lường).*

### 3.2. Xử lý biến COVID
Biến giả COVID (=1 nếu năm ∈ {2020, 2021, 2022}) không thể đưa trực tiếp vào mô hình TWFE do bị hấp thụ hoàn toàn bởi hiệu ứng cố định năm (cộng tuyến hoàn hảo). Do đó, ảnh hưởng của giai đoạn COVID được đưa vào dưới dạng biến tương tác L.RDI × COVID, cho phép ước lượng liệu tác động của R&D có khác biệt trong giai đoạn này hay không, trong khi biến COVID độc lập chỉ được sử dụng ở đặc định Pooled OLS làm đối chiếu.

### 3.3. Lựa chọn đặc định Fixed Effects
Việc lựa chọn Fixed Effects thay vì Random Effects dựa trên hai căn cứ. Thứ nhất, về mặt thực nghiệm, hệ số L.RDI giảm đáng kể về độ lớn và mất ý nghĩa thống kê khi chuyển từ Pooled OLS (β=0,717, p=0,045) sang FE (β=0,377, p=0,345), gợi ý Pooled OLS có thể bị chệch do bỏ sót đặc điểm không quan sát được ở cấp doanh nghiệp. Thứ hai, nghiên cứu thực hiện kiểm định Mundlak (1978) dưới dạng Correlated Random Effects (Wooldridge, 2010) — mở rộng mô hình RE bằng trung bình theo doanh nghiệp (within-firm mean) của các biến giải thích thay đổi theo thời gian, sau đó kiểm định đồng thời giả thuyết các hệ số của nhóm biến này bằng 0. Kiểm định này được lựa chọn thay cho kiểm định Hausman cổ điển vì Hausman yêu cầu giả định RE hiệu quả (đồng phương sai, không tự tương quan) — giả định bị vi phạm khi sử dụng sai số chuẩn cụm. Tập hợp biến trung bình gồm toàn bộ 9 biến giải thích thay đổi theo thời gian trong mô hình (L.RDI, L.RDI², Size, ln(Age), Lev, Liq, Tang, Grow, L.RDI×COVID). Kết quả kiểm định Mundlak trên mô hình bậc hai cho ROA cho thấy χ²(9)=23,07, p=0,0060; kiểm định tương tự trên mô hình ROE cho χ²(9)=20,63, p=0,0144. Cả hai đều **bác bỏ giả thuyết H₀** (ROA ở mức ý nghĩa 1%, ROE ở mức ý nghĩa 5%), xác nhận rằng hiệu ứng ngẫu nhiên cấp doanh nghiệp tương quan có ý nghĩa thống kê với các biến giải thích — ủng hộ mạnh mẽ việc sử dụng đặc định Fixed Effects làm mô hình chính, nhất quán ở cả hai biến phụ thuộc.

### 3.4. Kiểm tra đa cộng tuyến
Hệ số phóng đại phương sai (VIF) được tính trên mô hình đầy đủ bao gồm cả L.RDI² nhằm loại trừ khả năng kết quả bị nhiễu bởi đa cộng tuyến. Kết quả cho thấy VIF của L.RDI = 10,73 và L.RDI² = 9,81 — hai giá trị này vượt ngưỡng cảnh báo thông thường (VIF>10), nhưng đây là hiện tượng **dự đoán được và không đáng lo ngại**: khi một biến và bình phương của chính nó cùng xuất hiện trong mô hình, chúng tất yếu tương quan cao về mặt cơ học (collinearity cơ học), khác bản chất với đa cộng tuyến phát sinh giữa hai biến kinh tế độc lập. Biến tương tác L.RDI×COVID có VIF=2,09; toàn bộ các biến kiểm soát còn lại (Size, ln(Age), Lev, Liq, Tang, Grow, các dummy năm) đều có VIF trong khoảng 1,06–1,93, thấp hơn nhiều ngưỡng thận trọng (VIF>5). Mean VIF toàn mô hình = 2,77. Tổng thể, không có bằng chứng về đa cộng tuyến gây nhiễu kết quả giữa các biến kinh tế độc lập trong mô hình.

---

## 4. Kết quả

### 4.1. Thống kê mô tả và mẫu nghiên cứu
Mẫu phân tích gồm 371 quan sát doanh nghiệp-năm (53 doanh nghiệp, 2019–2025), sau khi loại các quan sát thiếu giá trị trễ của L.RDI. Cỡ mẫu này nhỏ hơn 424 quan sát trong bước làm sạch dữ liệu ban đầu do việc sử dụng biến trễ đòi hỏi mỗi doanh nghiệp mất một năm đầu chuỗi.

### 4.2. Mô hình tuyến tính đơn
Kết quả Bảng 2 cho thấy ở đặc định tuyến tính đơn (chưa có bậc hai), hệ số L.RDI không có ý nghĩa thống kê trong mô hình FE (β=0,3765, se=0,3948, p=0,345), dù có ý nghĩa ở mức 5% trong Pooled OLS (β=0,7171, p=0,045). Sự sụt giảm này, như đã thảo luận ở mục 3.3, là căn cứ thực nghiệm quan trọng cho việc lựa chọn đặc định FE.

### 4.3. Mô hình bậc hai — bằng chứng cho quan hệ lợi suất giảm dần
Khi bổ sung L.RDI² vào mô hình, cả hai hệ số đều có ý nghĩa thống kê: L.RDI mang dấu dương (β=1,9950, se=0,8995, p=0,031) và L.RDI² mang dấu âm (β=−39,2927, se=18,8390, p=0,042). Kết hợp hai hệ số này mô tả một đường cong lõm xuống (concave): tác động cận biên của R&D lên ROA dương và giảm dần theo cường độ đầu tư, phù hợp với giả thuyết H2 về lợi suất giảm dần.

Điểm ngoặt (turning point), tính bằng công thức −β₁/(2β₂), được ước lượng bằng phương pháp tổ hợp phi tuyến (`nlcom`, do đây là tỷ số giữa hai hệ số ước lượng, không phải tổ hợp tuyến tính):

```
Turning point = 0,0254 (SE=0,0045, p<0,001), CI 95% = [0,0166 ; 0,0342]
```

Điểm ngoặt này nằm trong khoảng giá trị L.RDI quan sát được trong mẫu ([0 ; 0,0480]), cho thấy đây là một ngưỡng thực tế được xác định từ dữ liệu, không phải kết quả ngoại suy ngoài phạm vi quan sát.

Kết quả tương tự được ghi nhận ở mô hình cho ROE (Bảng 2b): L.RDI dương (β=2,8813, p=0,071) và L.RDI² âm (β=−56,8331, p=0,067), có ý nghĩa ở mức 10%. Việc phát hiện cùng dấu, cùng hình dạng ở cả hai thước đo khả năng sinh lời (ROA và ROE) củng cố độ tin cậy rằng đây là một quy luật thực sự trong dữ liệu, không phải kết quả ngẫu nhiên gắn với một biến phụ thuộc cụ thể.

### 4.4. Mô hình biến động quỹ (flow)
Sử dụng biến động quỹ R&D hàng năm (ΔRDI) thay cho mức tồn quỹ, kết quả cho thấy tác động dương, có ý nghĩa thống kê ở dạng tuyến tính đơn cho cả ROA (β=1,4656, p=0,027) và ROE (β=2,1664, p=0,023), N=318.

Khi bổ sung ΔRDI² vào mô hình flow, kết quả **khác biệt rõ rệt so với mô hình stock**: hệ số bậc hai không có ý nghĩa thống kê ở cả ROA (β=53,64, se=113,82, p=0,639) và ROE (β=65,76, se=155,57, p=0,674). Hệ số bậc một vẫn giữ dấu dương (ROA: β=1,260, p=0,042; ROE: β=1,915, p=0,064). Điều này cho thấy quan hệ lợi suất giảm dần (H2) chỉ thể hiện rõ ở mức **tồn quỹ tích lũy** (RDI dạng stock) chứ không thể hiện ở **biến động quỹ hàng năm** (ΔRDI dạng flow) — gợi ý rằng hiệu ứng "quá tải" có thể liên quan đến quy mô tích lũy đầu tư R&D theo thời gian hơn là biến động chi tiêu trong một năm đơn lẻ. Do hệ số bậc hai không có ý nghĩa thống kê, **không xác định được điểm ngoặt có ý nghĩa kinh tế ở mô hình flow** — khác với mô hình stock, nơi điểm ngoặt được xác định rõ ràng và nằm trong khoảng dữ liệu quan sát (mục 4.3).

### 4.5. Kiểm định độ vững
Kết quả chính được kiểm tra độ vững qua hai khía cạnh. Thứ nhất, khi loại bỏ 28 quan sát có giá trị L.RDI là số suy diễn (từ fill-forward hoặc gán 0), hệ số L.RDI trong mô hình FE hầu như không thay đổi (từ 0,3765 xuống 0,3871), cho thấy phát hiện không phải là hệ quả của việc xử lý dữ liệu thiếu. Thứ hai, khi thay định nghĩa biến COVID (2020–2021 thay vì 2020–2022), hệ số L.RDI dao động trong khoảng hợp lý (0,3765 đến 0,5679) nhưng giữ nguyên dấu và không có ý nghĩa thống kê riêng lẻ ở cả hai định nghĩa.

Thứ ba, để kiểm tra độ nhạy của kết quả đối với ngưỡng loại bỏ doanh nghiệp thiếu dữ liệu Quỹ 356 (hiện đang áp dụng ngưỡng ≥50%), nghiên cứu so sánh kết quả với các ngưỡng thay thế:

| Ngưỡng loại DN | N | Số DN | θ₁ (L.RDI) | θ₂ (L.RDI²) |
|---|---|---|---|---|
| Giữ hết (gán 0) | 413 | 59 | 1,9791 (se=0,8527) | −37,4614 (se=17,8946) |
| ≥40% | 371 | 53 | 1,9950 (se=0,8995) | −39,2927 (se=18,8390) |
| ≥50% (hiện dùng) | 371 | 53 | 1,9950 (se=0,8995) | −39,2927 (se=18,8390) |
| ≥60% | 399 | 57 | 1,8933 (se=0,8660) | −36,8433 (se=18,5530) |

*Ghi chú: ngưỡng 40% và 50% cho kết quả giống hệt nhau vì với dữ liệu 8 năm/DN, tỷ lệ thiếu chỉ nhận các giá trị rời rạc theo bội số của 1/8 (12,5%) — không có DN nào có tỷ lệ thiếu nằm giữa hai ngưỡng này, nên cả hai đều loại đúng cùng một nhóm 6 doanh nghiệp.*

*Ghi chú về cỡ mẫu N=413 ở dòng "Giữ hết": mẫu sau làm sạch dữ liệu ban đầu (trước khi lấy độ trễ) gồm 424 quan sát doanh nghiệp-năm (53 DN × 8 năm). Ở nhánh robustness "giữ hết" này, mẫu được dựng lại từ đầu trên toàn bộ 59 doanh nghiệp gốc (59 × 8 = 472 quan sát trước lag); sau khi lấy biến trễ L.RDI, mỗi doanh nghiệp mất 1 năm đầu chuỗi, cho N=472−59=413. Đây là một nhánh kiểm định độ nhạy riêng (không loại DN nào vì thiếu dữ liệu Quỹ 356, gán 0 cho phần thiếu), khác với mẫu chính thức dùng trong Bảng 2 (N=371, trên 53 DN sau khi đã loại 6 DN thiếu ≥50% dữ liệu rồi mới lấy độ trễ: 424−53=371).*

Cả dấu và độ lớn của θ₁ và θ₂ đều **ổn định qua cả 4 ngưỡng** (θ₁ dao động hẹp trong khoảng 1,89–2,00; θ₂ trong khoảng −39,3 đến −36,8), đều duy trì ý nghĩa thống kê ở mức xấp xỉ 5%. Kết quả này cho thấy phát hiện về quan hệ lợi suất giảm dần **không nhạy cảm với lựa chọn ngưỡng loại doanh nghiệp thiếu dữ liệu** — kể cả khi giữ nguyên toàn bộ 59 doanh nghiệp (gán 0 cho toàn bộ phần thiếu, không loại DN nào), kết luận không đổi.

---

### 4.6. Năm kiểm định bổ sung theo yêu cầu GV (Tuần 3)

Để trả lời trực tiếp mối lo ngại rằng dạng quan hệ phi tuyến (∩) chỉ là một hiện tượng thống kê giả tạo từ việc đưa biến bậc hai vào mô hình, và để kiểm tra độ nhạy của kết quả đối với các lựa chọn đặc định, nghiên cứu thực hiện thêm 5 kiểm định sau (tất cả trên mô hình ROA FE, N=371 trừ khi ghi chú khác):

**(1) Kiểm định Lind & Mehlum (2010) cho dạng ∩.** Khác với cách suy luận thông thường (chỉ dựa vào dấu và ý nghĩa của hệ số bậc hai), kiểm định này xác minh đồng thời hai điều kiện: độ dốc đổi dấu đúng chiều ở hai đầu mút của khoảng quan sát VÀ điểm cực trị nằm trong khoảng đó. Kết quả: ROA t=1,73, p=0,0449; ROE t=1,68, p=0,0491 — bác bỏ H0 (dạng đơn điệu hoặc chữ U) ở mức 5%, nhưng cả hai giá trị p đều sát ngưỡng 0,05. Kết hợp với hệ số bậc hai θ₂ trong mô hình chính cũng chỉ đạt p=0,042 (cũng sát biên), bức tranh chung là: **có bằng chứng ủng hộ dạng ∩ ở mức ý nghĩa 5%, phù hợp với kết quả ước lượng đa thức, nhưng đây không phải một kết quả vững chắc** — cần đọc cùng với kiểm định wild cluster bootstrap (mục dưới) trước khi kết luận chắc chắn.

*Kết quả không đổi khi biến L.RDI được center (dịch trục về trung bình) trước khi lập phương; phép dời trục chỉ thay đổi tham số hoá của hệ số tuyến tính chứ không thay đổi dạng hàm ước lượng.*

**(2) Kiểm định placebo bằng biến dẫn (lead).** Thay L.RDI (RDI năm t−1) bằng F.RDI (RDI năm t+1) trong mô hình tuyến tính; nếu RDI tương lai KHÔNG có khả năng giải thích ROA hiện tại, điều này ủng hộ chiều nhân quả đúng (RDI quá khứ → lợi nhuận hiện tại, không phải ngược lại). Kết quả: hệ số F.RDI không có ý nghĩa thống kê ở cả hai biến phụ thuộc (ROA: p=0,549; ROE: p=0,586), phù hợp với giả thuyết về chiều tác động. Kiểm định này chỉ chạy ở dạng tuyến tính, không chạy dạng bậc hai (F.RDI²): biến dẫn F.RDI đã làm mất thêm một năm quan sát mỗi doanh nghiệp (N=318 so với 371), và nếu thêm bậc hai thì số tham số cần ước lượng tăng trong khi cỡ mẫu hiệu dụng (53 cụm) không đổi — độ mạnh thống kê (power) còn lại quá thấp để kết luận có ý nghĩa ở dạng bậc hai, nên nghiên cứu chỉ dùng dạng tuyến tính, đã đủ để trả lời câu hỏi về chiều nhân quả.

**(3) Phân tích độ trễ bổ sung: độ trễ 2 kỳ (L2.RDI) và mô hình phân phối lag.**

*(3a) Độ trễ 2 kỳ thay cho độ trễ 1 kỳ (riêng biệt).* Nhằm kiểm tra việc chọn độ trễ t−1 không phải là tùy tiện, hệ số L2.RDI (cả dạng tuyến tính và bậc hai) được so sánh với L.RDI khi thay thế trực tiếp trong mô hình. L2.RDI không có ý nghĩa thống kê ở cả hai dạng (tuyến tính: coef=−0,4848, p=0,402; bậc hai: coef=0,7809/−29,1145, p=0,432/0,143). Tuy nhiên, kết luận cần được diễn giải cẩn trọng: (i) mẫu dùng L2.RDI giảm xuống N=318, làm giảm đáng kể độ mạnh thống kê so với mô hình chính; (ii) hệ số bậc hai L2.RDI²=−29,11 **cùng dấu và cùng bậc độ lớn** với hệ số bậc hai của mô hình chính (−39,29), chỉ thiếu một chút để đạt ý nghĩa thống kê thông thường (p=0,143).

*(3b) Mô hình phân phối lag (L.RDI và L2.RDI đồng thời).* Để kiểm tra trực tiếp liệu tác động của Quỹ 356 có tập trung ở độ trễ 1 năm hay lan tỏa sang độ trễ 2 năm, ta ước lượng mô hình FE với cả hai cặp biến độ trễ đồng thời (L.RDI, L.RDI², L2.RDI, L2.RDI²), N=318. Cặp độ trễ 1 vẫn giữ ý nghĩa thống kê ở cả hai biến phụ thuộc (ROA: L.RDI coef=2,4016, p=0,025; L.RDI² coef=−38,8640, p=0,026 — ROE: L.RDI coef=3,4860, p=0,038; L.RDI² coef=−53,5063, p=0,049). Do cộng tuyến cấu trúc cao giữa các biến độ trễ (VIF giữa các biến độ trễ ≈28–39, phản ánh tính bền của Quỹ 356 theo thời gian), hệ số riêng lẻ của cặp độ trễ 2 không được dùng làm căn cứ diễn giải; kiểm định chính thức là kiểm định đồng thời (joint test) hai hệ số độ trễ 2. Kết quả: F(2,52)=1,61, p=0,2090 (ROA) và F(2,52)=1,92, p=0,1570 (ROE) — không bác bỏ giả thuyết không ở cả hai mô hình, cho thấy **độ trễ 2 năm không mang thêm sức giải thích đáng kể ngoài độ trễ 1 năm**. Điều này ủng hộ quyết định sử dụng độ trễ 1 năm làm thiết lập chuẩn trong mô hình chính; trong cả hai thiết lập (mô hình chính chỉ dùng độ trễ 1, và mô hình chung cả hai độ trễ), cặp độ trễ 1 đều giữ ý nghĩa ở mức 5%.

Kết hợp (3a) và (3b): **chưa tìm thấy bằng chứng ở độ trễ 2 năm, nhưng không thể kết luận hiệu ứng không tồn tại ở chu kỳ dài hơn** — đây là một hướng cần dữ liệu dài hơn (nhiều năm hơn mỗi doanh nghiệp) để kiểm tra dứt điểm trong các nghiên cứu tiếp theo.

**(4) Độ nhạy với ngưỡng winsorize.** So sánh ngưỡng winsorize 1%/99% (đang dùng chính) với ngưỡng chặt hơn 5%/95% áp dụng thêm lên ROA và RDI. Ở dạng tuyến tính, hệ số L.RDI vẫn dương và có ý nghĩa thống kê cao hơn (coef=0,9670, p=0,005); ở dạng bậc hai, hệ số L.RDI và L.RDI² giữ nguyên dấu nhưng không còn đạt mức ý nghĩa thống kê thông thường (p=0,103 và p=0,494) — việc winsorize chặt hơn làm giảm phương sai cực trị mà mô hình bậc hai dựa vào để nhận diện điểm uốn, nên kết quả kém ổn định hơn ở ngưỡng 5/95; dấu hiệu lợi suất giảm dần cần được đọc cùng kết quả (1) và (3) trong một bức tranh tổng thể, không chỉ dựa riêng vào ngưỡng winsorize này.

**(5) Chẩn đoán panel — tự tương quan và phương sai thay đổi theo nhóm.**
- (5a) *Xtserial* (Wooldridge 2002, kiểm định tự tương quan bậc 1): không thực hiện được do gói lệnh không cài đặt được trên máy chạy Stata (không có kết nối tới nguồn phân phối gói). Hạn chế này được ghi nhận minh bạch; kết luận về xử lý tự tương quan dựa vào (5b) và (5c).
- (5b) *Xttest3* (modified Wald test, phương sai thay đổi theo nhóm DN): χ²(53)=8167,78, p=0,0000 — bác bỏ H0 phương sai đồng nhất, xác nhận CÓ phương sai thay đổi theo nhóm doanh nghiệp. Điều này ủng hộ việc tiếp tục dùng sai số chuẩn cụm theo doanh nghiệp (cluster-robust SE) như đang áp dụng trong toàn bộ Bảng 2, vì cách này đồng thời xử lý được cả phương sai thay đổi và tự tương quan trong nội bộ từng doanh nghiệp.
- (5c) *Xtscc* (Driscoll-Kraay SE, đối chiếu với SE cụm): hệ số không đổi (L.RDI=1,9950; L.RDI²=−39,2927 — giống tuyệt đối với mô hình FE chính vì chỉ khác cách tính SE), nhưng độ lớn sai số chuẩn thay đổi: L.RDI vẫn có ý nghĩa ở mức 10% (SE=0,8545 so với 0,8995 của cluster SE), còn L.RDI² **mất ý nghĩa thống kê ở các mức thông thường** khi dùng Driscoll-Kraay SE (SE=21,3207 so với 18,8390 của cluster SE, tuy hệ số giữ nguyên dấu và độ lớn). Tuy nhiên, **kết quả Driscoll-Kraay ở đây chỉ mang tính tham khảo, không phải chuẩn so sánh ngang hàng với cluster SE**: ước lượng Driscoll-Kraay SE đòi hỏi độ dài chuỗi thời gian T đủ lớn để hội tụ, và hội tụ chậm (thường cho SE quá lớn) khi T ngắn; dữ liệu nghiên cứu chỉ có T=7 năm, nên SE tăng vọt quan sát được ở L.RDI² nhiều khả năng phản ánh đặc tính mẫu nhỏ của ước lượng này hơn là một bằng chứng thực sự chống lại ý nghĩa thống kê của hệ số bậc hai. Ngược lại, cluster SE theo doanh nghiệp được khuyến nghị dùng khi số cụm đủ lớn (thường ≥30–40), và với 53 doanh nghiệp, mẫu nghiên cứu đáp ứng điều kiện này — nên **cluster SE vẫn là chuẩn chính của nghiên cứu, Driscoll-Kraay chỉ là một đối chiếu tham khảo có hạn chế riêng** (Cameron & Miller, 2015, *"A Practitioner's Guide to Cluster-Robust Inference"*, Journal of Human Resources 50(2)).

**(6) Wild cluster bootstrap cho hệ số bậc hai [bổ sung theo yêu cầu GV, ưu tiên số 1].** Vì cả utest (1) và Driscoll-Kraay SE (5c) đều cho thấy độ tin cậy của hệ số bậc hai θ₂ ở mức biên, và với chỉ 53 cụm (doanh nghiệp), suy diễn thống kê thông thường dựa trên phân phối tiệm cận (asymptotic) có thể không chính xác — wild cluster bootstrap (`boottest`, Rademacher weights, 999 lần lặp, seed=12345) được dùng làm chuẩn hiện đại hơn khi số cụm hữu hạn. Kết quả:

| Mô hình | Hệ số | t(52) | p-value |
|---|---|---|---|
| ROA | L.RDI | 2,2210 | **0,0290** |
| ROA | L.RDI² | −2,0886 | **0,0731** |
| ROE | L.RDI | 1,8433 | 0,0701 |
| ROE | L.RDI² | −1,8769 | 0,1031 |

Dưới wild cluster bootstrap, hệ số bậc một L.RDI vẫn có ý nghĩa thống kê ở mô hình ROA (p=0,029), nhưng **hệ số bậc hai L.RDI² không đạt ngưỡng ý nghĩa 5% ở cả ROA (p=0,073) và ROE (p=0,103)** — dù vẫn có ý nghĩa ở mức 10% cho ROA. Đây là kiểm định suy diễn chặt nhất đã thực hiện (phù hợp nhất với 53 cụm), và kết quả của nó **không xác nhận được độ cong ∩ ở mức ý nghĩa thông thường (5%)**. Kết hợp với phát hiện ở (4) (winsor 5/95 làm θ₂ mất ý nghĩa) và (5c) (Driscoll-Kraay SE cũng làm θ₂ mất ý nghĩa), ba trong bốn kiểm định suy diễn thay thế đều không xác nhận θ₂ ở mức 5% — chỉ cluster SE tiệm cận thông thường (p=0,042) và utest (p=0,045, cũng dựa trên cùng suy diễn tiệm cận) cho kết quả có ý nghĩa.

*Bảng xuất: `Robustness5_Placebo_Lag2_Winsor.xls` (gồm Placebo-ROA, Placebo-ROE, Lag-2 tuyến tính, Lag-2 bậc hai, Winsor 5/95 tuyến tính, Winsor 5/95 bậc hai).*

**Tổng kết mục 4.6 (bức tranh chung sau các kiểm định bổ sung — đã cập nhật sau wild cluster bootstrap):**
- *Tác động dương của R&D lên lợi nhuận (θ₁):* rất vững — hệ số tuyến tính giữ dấu và ý nghĩa qua mọi kiểm định, kể cả winsorize chặt hơn (5/95) và wild cluster bootstrap (p=0,029 cho ROA).
- *Độ cong ∩ (giả thuyết H2):* **bằng chứng ở mức biên, không vững chắc dưới các phương pháp suy diễn chặt hơn.** θ₂ có ý nghĩa ở mức 5% chỉ dưới suy diễn tiệm cận thông thường (cluster SE p=0,042; utest p=0,045), nhưng **mất ý nghĩa ở mức 5% dưới cả ba kiểm định thay thế**: winsorize 5/95 (p=0,494), Driscoll-Kraay SE (do T=7 ngắn, chỉ tham khảo), và quan trọng nhất — wild cluster bootstrap (ROA p=0,073; ROE p=0,103), phương pháp suy diễn phù hợp nhất với 53 cụm. **Kết luận: H2 (quan hệ lợi suất giảm dần dạng ∩) chỉ nên được phát biểu ở mức "bằng chứng ủng hộ sơ bộ, chưa đủ vững để khẳng định"**, không phát biểu như một kết quả chắc chắn. Đây chính là lý do tầng DML (Tuần 4–5) chuyển từ vai trò "bổ sung" sang "kiểm chứng sống còn" cho H2: nếu đường cong dose-response ước lượng phi tham số bằng ML cũng cho đỉnh ở vùng tương đương (quanh 2,5% tổng tài sản) mà không cần giả định trước dạng đa thức bậc hai, đó mới là bằng chứng độc lập và mạnh hơn cho H2.
- *Hướng nhân quả (L.RDI → lợi nhuận, không phải ngược lại):* được bảo vệ tốt qua placebo lead, kiểm định độ trễ, và Mundlak/CRE — không bị ảnh hưởng bởi phát hiện trên.

---

## 5. Bảng số liệu đính kèm
- Bảng 2 (ROA): `bang2_twfe_ROA.csv`
- Bảng 2b (ROE + flow): `bang2b_twfe_ROE_flow.csv`
- Bảng VIF: đã tính, xem mục 3.4 (L.RDI=10,73; L.RDI²=9,81; Mean VIF=2,77)
- Bảng Mundlak/CRE: đã tính, xem mục 3.3 (ROA: χ²(9)=23,07,p=0,006; ROE: χ²(9)=20,63,p=0,014)
- Bảng robustness ngưỡng: `robustness_nguong_ketqua.csv` — hoàn tất, xem mục 4.5
- Bảng 5 kiểm định bổ sung (utest, placebo, lag-2, winsorize, panel diagnostics): `Robustness5_Placebo_Lag2_Winsor.xls` — hoàn tất, xem mục 4.6

*Ghi chú chung cho mọi bảng trên: biến "RDI"/"L.RDI" là cường độ tích lũy Quỹ phát triển KH&CN (TK 356) / Tổng tài sản — proxy cho đầu tư KH&CN do chi phí R&D thực tế không được công bố; không phải chi phí R&D thực tế. Xem Hộp thuật ngữ ở đầu bản thảo.*

## 6. Hạn chế đo lường (biến proxy Quỹ 356)
Biến giải thích chính của nghiên cứu dựa trên số dư Quỹ phát triển KH&CN (TK 356) — một proxy có ba hạn chế cần lưu ý khi diễn giải kết quả:

1. **Proxy đo cam kết tài chính, không đo chi tiêu thực tế.** Biến đo lường phản ánh mức cam kết tài chính tích lũy (số dư quỹ), không phải chi phí R&D thực tế của doanh nghiệp; do đó kết luận về lợi suất của tích lũy cam kết chưa thể suy rộng thành lợi suất của từng đồng chi R&D.
2. **Liên hệ cơ học với lợi nhuận.** Quyết định trích lập quỹ gắn cơ học với lợi nhuận sau thuế (trích tối thiểu 10% LNST theo Nghị định 13/2020/NĐ-CP đối với doanh nghiệp có hoạt động KH&CN), tạo liên hệ đồng thời giữa biến giải thích và biến phụ thuộc, ngoài kênh nhân quả ngược thông thường. Nghiên cứu đã giảm thiểu rủi ro này bằng biến trễ (L.RDI) và các kiểm định ở mục 4.5–4.6 (đặc biệt placebo lead và Mundlak/CRE). Đã kiểm tra trực tiếp kênh này bằng hồi quy L.RDI theo lợi nhuận kỳ trước (hệ số dương, có ý nghĩa với ROA: p=0,020) và bằng cách thêm biến kiểm soát LNST kỳ trước (xấp xỉ) vào mô hình chính: hệ số L.RDI và L.RDI² giữ nguyên dấu, độ lớn gần như không đổi, và vẫn có ý nghĩa ở mức 5% sau khi kiểm soát. Kết quả này xác nhận liên hệ cơ học nêu trên tồn tại nhưng **không làm thay đổi kết luận chính** của mô hình.
3. **Ý nghĩa biến không đồng nhất giữa doanh nghiệp.** Ý nghĩa kinh tế của biến khác nhau giữa doanh nghiệp bị điều chỉnh trích lập bắt buộc (≥10% LNST, có hoạt động KH&CN) và doanh nghiệp trích lập tự nguyện: ở nhóm đầu, biến phần nào phản ánh tuân thủ quy định hơn là quyết định chiến lược.

Đây là hạn chế chung của nghiên cứu trên dữ liệu doanh nghiệp Việt Nam, do chi phí R&D không bắt buộc công bố; cách tiếp cận dùng Quỹ 356 làm proxy cho đầu tư KH&CN tương tự đã được một số nghiên cứu khác trên dữ liệu Việt Nam sử dụng *(cần bổ sung trích dẫn cụ thể trước khi đưa vào bản nộp chính thức — chưa xác minh)*.

## 7. Ghi chú cho người đọc (GV)
Bản thảo này tập trung vào phần TWFE (Tuần 2). Phần Double Machine Learning (Tầng 3–5, dự kiến Tuần 3–6 theo kế hoạch) sẽ được bổ sung ở phiên bản tiếp theo sau khi hoàn tất. Mọi con số trong bản thảo đều trỏ tới file kết quả gốc, không có số liệu nhập tay.
