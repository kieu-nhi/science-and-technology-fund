*===============================================================================
* BUOC 14 - BO SUNG 3 (muc 10.6 quyet_dinh_do_luong.md):
* MO HINH PHAN PHOI LAG - KET HOP L.RDI VA L2.RDI TRONG CUNG 1 HOI QUY
*
* VI SAO CAN: Buoc9 (lag-2 robustness) chay L2.RDI MOT MINH (thay L.RDI),
* khong kiem tra xem L.RDI va L2.RDI co da cong tuyen voi nhau hay khong khi
* dua CA HAI vao cung mot mo hinh. Day la kiem dinh bo sung GV yeu cau de
* xac dinh hieu ung co "lan" tu lag 1 sang lag 2 hay khong, tach biet voi
* viec chi thay the lag.
*
* LUU Y VE N: mo hinh nay mat THEM 1 nam dau tien so voi mo hinh L.RDI
* chinh (vi can ca L2.RDI), nen N se giam so voi N=371 cua mo hinh chinh.
* Da co guard clause kiem tra bien L2.RDI/L2.RDI2 co san truoc khi chay.
*
* CHAY FILE NAY BANG "do Buoc14_BoSung3_LagDist.do" NGAY SAU KHI da chay
* xong Tuan2_TWFE_FIXED.do VA phan lag-2 trong Buoc9_Robustness5.do (can
* L2.RDI, L2.RDI2 co san, hoac se duoc tao lai o duoi).
*===============================================================================

display ""
display "===== (0) Kiem tra/tao bien L2.RDI, L2.RDI2 ====="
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

quietly count if !missing(l_rdi, l2_rdi)
display "So quan sat co ca L.RDI va L2.RDI (khong missing): " r(N)

*-------------------------------------------------------------------------------
* (1) Mo hinh ROA: dua CA L.RDI/L.RDI2 VA L2.RDI/L2.RDI2 vao cung 1 hoi quy
*-------------------------------------------------------------------------------
display ""
display "===== (1) Mo hinh ROA - phan phoi lag (L.RDI + L2.RDI cung luc) ====="
xtreg roa l_rdi l_rdi2 l2_rdi l2_rdi2 size ln_age lev liq tang grow ///
    l_rdi_x_covid i.year, fe vce(cluster ma_cp2)

display ""
display "--- estat vif (kiem tra da cong tuyen giua L.RDI, L2.RDI va cac bac hai) ---"
* estat vif chi dung sau 'regress' thuong (khong sau xtreg truc tiep trong ban
* Stata thap hon), nen chay lai bang reg tuong duong de lay VIF tham khao.
capture noisily quietly regress roa l_rdi l_rdi2 l2_rdi l2_rdi2 size ln_age ///
    lev liq tang grow l_rdi_x_covid i.year
capture noisily estat vif

*-------------------------------------------------------------------------------
* (2) Mo hinh ROE - tuong tu
*-------------------------------------------------------------------------------
display ""
display "===== (2) Mo hinh ROE - phan phoi lag (L.RDI + L2.RDI cung luc) ====="
xtreg roe l_rdi l_rdi2 l2_rdi l2_rdi2 size ln_age lev liq tang grow ///
    l_rdi_x_covid i.year, fe vce(cluster ma_cp2)

display ""
display "--- estat vif (ROE) ---"
capture noisily quietly regress roe l_rdi l_rdi2 l2_rdi l2_rdi2 size ln_age ///
    lev liq tang grow l_rdi_x_covid i.year
capture noisily estat vif

display ""
display "=================================================================="
display "Doc ket qua: CHI BAO CAO SO THAT (he so, p-value, N, VIF) cho GV."
display "KHONG tu dien giai 'hieu ung co lan sang lag 2 hay khong' truoc khi"
display "GV xem - gui nguyen log nay. Luu y N o day THAP HON N=371 cua mo"
display "hinh chinh vi mat them 1 nam dau cho L2.RDI."
display "=================================================================="
