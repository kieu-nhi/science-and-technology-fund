*===============================================================================
* TUẦN 2 — POOLED OLS / TWFE VỚI L.RDI, CLUSTER SE, MUNDLAK/CRE
* Tích hợp toàn bộ phản hồi của GV (Phản_hồi_tuần_1.md, Phần 1-2)
* BẢN ĐÃ FIX Điều 1 (VIF có l_rdi2) và Điều 2 (Mundlak có m_ln_age, df=9)
* Điều kiện tiên quyết: đã chạy xong lam_sach_du_lieu.do (data_clean.dta)
*===============================================================================

clear all
set more off
cd "C:\Users\pc\Downloads"

use "data_clean.dta", clear
xtset ma_cp2 year

* --- Don dep phong ngua: tung dong capture drop rieng (khong gop list) ---
capture drop l_rdi
capture drop l_rdi2
capture drop l_drdi
capture drop l_drdi2
capture drop l_rdi_x_covid
capture drop l_rdi_x_covid_2021
capture drop ln_age
capture drop l_rdi_imputed
capture drop l_drdi_imputed
capture drop sach
capture drop sach_flow
capture drop m_l_rdi
capture drop m_l_rdi2
capture drop m_l_rdi_x_covid
capture drop m_size
capture drop m_ln_age
capture drop m_lev
capture drop m_liq
capture drop m_tang
capture drop m_grow

*-------------------------------------------------------------------------------
* BƯỚC 0. CÀI ĐẶT GÓI CẦN THIẾT (1 lần)
*-------------------------------------------------------------------------------
capture ssc install xtoverid
capture ssc install estout
capture ssc install outreg2

*-------------------------------------------------------------------------------
* BƯỚC 1. CẬP NHẬT BIẾN THEO PHẢN HỒI CỦA GV
*-------------------------------------------------------------------------------
* --- 1.1. COVID: 'covid' (2020-2022, chinh), 'covid_2021' (robustness) -------
capture confirm variable covid
if _rc != 0 {
    display as error "LOI: bien 'covid' chua co - chay lai lam_sach_du_lieu.do truoc."
    exit 111
}
capture confirm variable covid_2021
if _rc != 0 {
    display as error "LOI: bien 'covid_2021' chua co - kiem tra lai lam_sach_du_lieu.do."
    exit 111
}

* --- 1.2. L.RDI lam bien giai thich chinh (muc 2.1) --------------------------
gen l_rdi   = L.rdi
gen l_rdi2  = L.rdi2
gen l_drdi  = L.drdi
gen l_drdi2 = L.drdi2
label var l_rdi  "RDI tre 1 ky = RDI(t-1)"
label var l_rdi2 "RDI(t-1) binh phuong"

* --- 1.3. Tuong tac L.RDI x COVID --------------------------------------------
gen l_rdi_x_covid = l_rdi * covid
label var l_rdi_x_covid "L.RDI x COVID(2020-2022)"

* --- 1.4. age dang log --------------------------------------------------------
gen ln_age = ln(age)
label var ln_age "ln(Age) - thay the ban age dang muc"

* --- 1.5. rdi_imputed PHAI LAG theo L.RDI ------------------------------------
gen l_rdi_imputed = L.rdi_imputed
label var l_rdi_imputed "rdi_imputed cua nam t-1 - dung cho robustness voi L.RDI"

count if l_rdi_imputed == 1 & !missing(l_rdi)
local n_imp_lag = r(N)
count if !missing(l_rdi)
local n_total_lag = r(N)
display "Ty le L.RDI la so suy dien: " %5.2f (`n_imp_lag'/`n_total_lag'*100) "% (N=" `n_total_lag' ")"

*-------------------------------------------------------------------------------
* BƯỚC 2. MÔ HÌNH CHÍNH — ROA, STOCK, L.RDI
*-------------------------------------------------------------------------------
eststo clear

* Pooled OLS (COVID dung duoc o day vi khong co year FE) ---------------------
eststo M1_OLS: reg roa l_rdi size ln_age lev liq tang grow covid i.year, ///
    vce(cluster ma_cp2)

* TWFE (COVID KHONG dua vao day - se tu bi omit do cong tuyen hoan hao voi
* year dummies; chi dua bien tuong tac L.RDI x COVID) -------------------------
eststo M2_FE: xtreg roa l_rdi size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)

* Random Effects (nen cho kiem dinh Mundlak/CRE) ------------------------------
eststo M3_RE: xtreg roa l_rdi size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    re vce(cluster ma_cp2)

*-------------------------------------------------------------------------------
* >>> ĐIỀU 1 ĐÃ FIX: VIF phải tính TRÊN MÔ HÌNH CÓ L_RDI2 <<<
*     (ban cu thieu l_rdi2 -> Mean VIF=1.63 sai; ban nay dung -> VIF cao o
*     l_rdi/l_rdi2 la BINH THUONG do cong tuyen co hoc X va X^2)
*-------------------------------------------------------------------------------
quietly reg roa l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid i.year
display ""
display "===== VIF - kiem tra da cong tuyen (DA FIX, co l_rdi2) ====="
estat vif
display "Quy tac: VIF > 10 la dau hieu dang lo; VIF > 5 can luu y."
display ""

*-------------------------------------------------------------------------------
* >>> ĐIỀU 2 ĐÃ FIX: Mundlak/CRE phải có đủ m_ln_age (df=9, không phải 8) <<<
*     ln_age VAN bien doi theo thoi gian (tuoi DN tang dan moi nam), khong
*     the coi la time-invariant nhu comment cu da nham lan.
*-------------------------------------------------------------------------------
egen m_l_rdi          = mean(l_rdi),          by(ma_cp2)
egen m_l_rdi2         = mean(l_rdi2),         by(ma_cp2)
egen m_l_rdi_x_covid  = mean(l_rdi_x_covid),  by(ma_cp2)
egen m_size           = mean(size),           by(ma_cp2)
egen m_ln_age         = mean(ln_age),         by(ma_cp2)
egen m_lev            = mean(lev),            by(ma_cp2)
egen m_liq            = mean(liq),            by(ma_cp2)
egen m_tang           = mean(tang),           by(ma_cp2)
egen m_grow           = mean(grow),           by(ma_cp2)

display ""
display "===== MUNDLAK / CRE TEST (DA FIX, co m_ln_age) - mo hinh ROA bac hai ====="
quietly xtreg roa l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid ///
    m_l_rdi m_l_rdi2 m_size m_ln_age m_lev m_liq m_tang m_grow m_l_rdi_x_covid i.year, ///
    re vce(cluster ma_cp2)
test m_l_rdi m_l_rdi2 m_size m_ln_age m_lev m_liq m_tang m_grow m_l_rdi_x_covid
display "Doc ket qua: Prob>chi2 < 0.05 -> bac bo H0 -> firm effect tuong quan"
display "voi regressor -> dung FE (dung nhu Bang 2 dang dung)."
display ""

*-------------------------------------------------------------------------------
* BƯỚC 3. MÔ HÌNH BẬC HAI — RDI² LÀ KIỂM ĐỊNH PHỤ
*-------------------------------------------------------------------------------
eststo M4_FE_quad: xtreg roa l_rdi l_rdi2 size ln_age lev liq tang grow ///
    l_rdi_x_covid i.year, fe vce(cluster ma_cp2)

* Turning point: ty so 2 he so -> KHONG TUYEN TINH -> phai dung nlcom
* (lincom se bao loi "not possible with test") ---
nlcom -_b[l_rdi]/(2*_b[l_rdi2])
quietly summarize l_rdi
display "L.RDI quan sat: [" %6.4f r(min) " ; " %6.4f r(max) "]"

*-------------------------------------------------------------------------------
* BƯỚC 4. ROE (song song) + MÔ HÌNH FLOW (ΔRDI)
*-------------------------------------------------------------------------------
eststo M5_FE_ROE: xtreg roe l_rdi size ln_age lev liq tang grow ///
    l_rdi_x_covid i.year, fe vce(cluster ma_cp2)

eststo M6_FE_ROE_quad: xtreg roe l_rdi l_rdi2 size ln_age lev liq tang grow ///
    l_rdi_x_covid i.year, fe vce(cluster ma_cp2)

* --- Mundlak/CRE cho ROE (DA FIX, co m_ln_age - BAT BUOC lam ca ROA va ROE) --
display ""
display "===== MUNDLAK / CRE TEST (DA FIX, co m_ln_age) - mo hinh ROE bac hai ====="
quietly xtreg roe l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid ///
    m_l_rdi m_l_rdi2 m_size m_ln_age m_lev m_liq m_tang m_grow m_l_rdi_x_covid i.year, ///
    re vce(cluster ma_cp2)
test m_l_rdi m_l_rdi2 m_size m_ln_age m_lev m_liq m_tang m_grow m_l_rdi_x_covid
display ""

* Mo hinh flow - vai tro robustness/phu cho mo hinh stock ---------------------
eststo M7_FE_flow: xtreg roa l_drdi size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)
eststo M8_FE_flow_ROE: xtreg roe l_drdi size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)

* Mo hinh flow BAC HAI -----------------------------------------------------
eststo M9_FE_flow_quad: xtreg roa l_drdi l_drdi2 size ln_age lev liq tang grow ///
    i.year, fe vce(cluster ma_cp2)
eststo M10_FE_flow_ROE_quad: xtreg roe l_drdi l_drdi2 size ln_age lev liq tang grow ///
    i.year, fe vce(cluster ma_cp2)

* >>> ĐIỀU 3: turning point flow CHỈ TÍNH ĐỂ THAM KHẢO, KHÔNG BÁO CÁO
*     trong manu vi l_drdi2 khong co y nghia (p=0.639 ROA; p=0.674 ROE) <<<
capture noisily nlcom -_b[l_drdi]/(2*_b[l_drdi2])
quietly summarize l_drdi
display "L.dRDI quan sat: [" %6.4f r(min) " ; " %6.4f r(max) "]"
display "LUU Y: turning point flow TREN KHONG duoc dua vao manu (he so bac hai"
display "khong co y nghia) - xem Dieu 3 da fix trong V1_Manu_Tuan2.md muc 4.4."

*-------------------------------------------------------------------------------
* BƯỚC 5. XUẤT BẢNG (N=371, khong phai 424)
*-------------------------------------------------------------------------------
esttab M1_OLS M2_FE M3_RE M4_FE_quad using "bang2_twfe_ROA.csv", replace ///
    b(%9.4f) se(%9.4f) star(* 0.1 ** 0.05 *** 0.01) ///
    mtitles("Pooled OLS" "FE" "RE" "FE+quadratic") ///
    stats(N r2, labels("Số quan sát (N)" "R-squared")) ///
    title("Bảng 2: TWFE với L.RDI - ROA (N tham chiếu, không phải 424)")

esttab M5_FE_ROE M6_FE_ROE_quad M7_FE_flow M8_FE_flow_ROE M9_FE_flow_quad M10_FE_flow_ROE_quad ///
    using "bang2b_twfe_ROE_flow.csv", replace ///
    b(%9.4f) se(%9.4f) star(* 0.1 ** 0.05 *** 0.01) ///
    mtitles("FE-ROE" "FE-ROE+quad" "FE-flow-ROA" "FE-flow-ROE" "FE-flow-ROA+quad" "FE-flow-ROE+quad") ///
    stats(N r2, labels("Số quan sát (N)" "R-squared"))

*===============================================================================
* BƯỚC 6. ROBUSTNESS THEO PHẢN HỒI GV
*===============================================================================

* R-a. Robustness nguong loai DN thieu Quy 356 - chay rieng trong
*      Ra_Robustness_Nguong.do (can lam lai tu dau tren Tong_hop_1.xlsx) -----
display "R-a: chạy trong file riêng Ra_Robustness_Nguong.do"

* R-b. Robustness loai quan sat dung so suy dien (BAT BUOC) -------------------
gen sach = (rdi_imputed == 0 & l_rdi_imputed == 0)
label var sach "1 neu ca RDI(t) va L.RDI(t-1) deu la so that"

count if sach == 1 & !missing(l_rdi)
display "So quan sat 'sach hoan toan': " r(N)

eststo Rb_ROA: xtreg roa l_rdi size ln_age lev liq tang grow l_rdi_x_covid i.year ///
    if sach == 1, fe vce(cluster ma_cp2)

esttab M2_FE Rb_ROA, b(%9.4f) se(%9.4f) star(* 0.1 ** 0.05 *** 0.01) ///
    mtitles("Full sample" "Chi mau 'sach' (loai imputed)") ///
    stats(N r2, labels("N" "R-sq")) keep(l_rdi)

gen l_drdi_imputed = L.rdi_imputed
gen sach_flow = (rdi_imputed == 0 & l_drdi_imputed == 0)
eststo Rb_flow: xtreg roa l_drdi size ln_age lev liq tang grow i.year ///
    if sach_flow == 1, fe vce(cluster ma_cp2)

* R-c. Robustness COVID goc 2020-2021 ------------------------------------------
gen l_rdi_x_covid_2021 = l_rdi * covid_2021
eststo Rc_covidold: xtreg roa l_rdi size ln_age lev liq tang grow ///
    l_rdi_x_covid_2021 i.year, fe vce(cluster ma_cp2)

esttab M2_FE Rc_covidold, b(%9.4f) se(%9.4f) star(* 0.1 ** 0.05 *** 0.01) ///
    mtitles("COVID 2020-2022" "COVID 2020-2021 (goc)") ///
    stats(N r2, labels("N" "R-sq")) keep(l_rdi *covid*)

*-------------------------------------------------------------------------------
* BƯỚC 7. GHI CHÚ TỔNG KẾT
*-------------------------------------------------------------------------------
display ""
display "=================================================================="
display "GHI NHO CAP NHAT quyet_dinh_do_luong.md:"
display "1. Bien chinh doi sang L.RDI, N mo hinh chinh = " e(N) " (khong phai 424)"
display "2. Ty le L.RDI la so suy dien (sau lag): xem dong 'Ty le L.RDI...' o tren"
display "3. COVID dummy: 2020-2022 la dinh nghia chinh; TWFE dung tuong tac L.RDI x covid"
display "4. [DA FIX] VIF tinh dung tren mo hinh co l_rdi2: L.RDI=10.73, L.RDI2=9.81, Mean=2.77"
display "5. [DA FIX] Mundlak/CRE co m_ln_age, df=9: ROA chi2=23.07,p=0.0060; ROE chi2=20.63,p=0.0144"
display "6. [DA FIX] Turning point flow KHONG duoc bao cao (he so bac hai khong co y nghia)"
display "=================================================================="
