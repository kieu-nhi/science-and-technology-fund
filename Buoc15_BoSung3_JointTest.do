*===============================================================================
* BUOC 15 - BO SUNG 3, PHAN TIEP THEO (theo huong dan dien giai cua GV
* 06/10/2026, file "tong_ket_bosung2_3_va_huong_dan_dien_giai.md"):
* KIEM DINH DONG THOI (JOINT TEST) 2 HE SO LAG-2 TRONG MO HINH PHAN PHOI LAG
*
* VI SAO CAN: GV noi ro - voi VIF cao (~28-39) giua cac bien do tre, KHONG
* duoc dien giai he so rieng le cua L2.RDI/L2.RDI2 (khong on dinh). Cau hoi
* dung la "do tre 2 co them giai thich duoc gi ngoai do tre 1 khong?" - tra
* loi bang joint test (test dong thoi ca 2 he so lag-2 = 0), KHONG phai
* p-value tung he so rieng le.
*
* GV du doan: joint test SE KHONG co y nghia (vi ca 2 he so lag-2 deu khong
* y nghia rieng le va cung dau khong ro rang). "Neu ket qua khac du doan,
* bao cao GV truoc khi viet."
*
* CHAY FILE NAY BANG "do Buoc15_BoSung3_JointTest.do" NGAY SAU KHI da chay
* Tuan2_TWFE_FIXED.do VA Buoc14_BoSung3_LagDist.do TRONG CUNG 1 PHIEN (can
* l_rdi, l_rdi2, l2_rdi, l2_rdi2 trong memory). Neu chua co l2_rdi/l2_rdi2,
* file se tu tao lai (giong Buoc14).
*===============================================================================

display ""
display "===== (0) Kiem tra/tao bien L2.RDI, L2.RDI2 (phong truong hop chay doc lap) ====="
capture confirm variable l2_rdi
if _rc != 0 {
    display "Chua co l2_rdi trong memory - tao lai tu L2.rdi"
    capture drop l2_rdi
    gen l2_rdi = L2.rdi
    label var l2_rdi "RDI tre 2 ky"
}
capture confirm variable l2_rdi2
if _rc != 0 {
    capture drop l2_rdi2
    gen l2_rdi2 = l2_rdi^2
    label var l2_rdi2 "RDI tre 2 ky, binh phuong"
}

*-------------------------------------------------------------------------------
* (1) Mo hinh ROA - phan phoi lag, roi joint test cho 2 he so lag-2
*-------------------------------------------------------------------------------
display ""
display "===== (1) Mo hinh ROA - phan phoi lag (giong Buoc14, chay lai de co ket qua moi nhat trong memory) ====="
xtreg roa l_rdi l_rdi2 l2_rdi l2_rdi2 size ln_age lev liq tang grow ///
    l_rdi_x_covid i.year, fe vce(cluster ma_cp2)

display ""
display "--- JOINT TEST: H0: l2_rdi = 0 VA l2_rdi2 = 0 (dong thoi), mo hinh ROA ---"
test l2_rdi l2_rdi2

*-------------------------------------------------------------------------------
* (2) Mo hinh ROE - tuong tu
*-------------------------------------------------------------------------------
display ""
display "===== (2) Mo hinh ROE - phan phoi lag (giong Buoc14) ====="
xtreg roe l_rdi l_rdi2 l2_rdi l2_rdi2 size ln_age lev liq tang grow ///
    l_rdi_x_covid i.year, fe vce(cluster ma_cp2)

display ""
display "--- JOINT TEST: H0: l2_rdi = 0 VA l2_rdi2 = 0 (dong thoi), mo hinh ROE ---"
test l2_rdi l2_rdi2

display ""
display "=================================================================="
display "Doc ket qua: nhin dong 'F(...)=...' va 'Prob > F = ...' cua tung joint"
display "test (ROA va ROE). Day la ket luan CHUAN theo huong dan GV, khong"
display "phai p-value tung he so rieng le."
display "GV du doan joint test SE KHONG co y nghia (p >= 0.05). Neu p < 0.05"
display "(khac du doan), DUNG LAI, KHONG tu viet doan van, bao cao GV truoc."
display "=================================================================="
