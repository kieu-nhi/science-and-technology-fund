*===============================================================================
* BUOC 13 - BO SUNG 2 (muc 10.5 quyet_dinh_do_luong.md):
* UTEST SAU KHI CENTER L.RDI (truoc khi binh phuong)
*
* VI SAO CAN: utest (Lind-Mehlum 2010) kiem dinh dang ∩/∪ thuc su co y nghia
* tai CA HAI dau mut cua khoang gia tri bien, khong chi dua vao dau/y nghia
* cua he so bac hai. Centering L.RDI truoc khi binh phuong (L.RDI_c = L.RDI -
* trung binh mau) giup on dinh so hoc khi tinh turning point va giam tuong
* quan gay nhieu giua L.RDI va L.RDI^2 (tuy ban chat utest khong doi khi
* doi truc, day la kiem tra do vung ve mat tinh toan, khong phai kiem dinh
* kinh te moi).
*
* CHAY FILE NAY BANG "do Buoc13_BoSung2_UtestCenter.do" NGAY SAU KHI da chay
* xong Tuan2_TWFE_FIXED.do TRONG CUNG 1 PHIEN (can bien l_rdi, l_rdi2 trong
* memory).
*===============================================================================

capture which utest
if _rc != 0 {
    display as error "Lenh 'utest' chua duoc cai. Thu cai dat..."
    capture ssc install utest
}

display ""
display "===== (0) Thong ke L.RDI truoc khi center ====="
quietly summarize l_rdi
display "Mean L.RDI = " r(mean) "   SD = " r(sd)

*-------------------------------------------------------------------------------
* Tao bien L.RDI da center va binh phuong lai
*-------------------------------------------------------------------------------
capture drop l_rdi_c
quietly summarize l_rdi
gen l_rdi_c = l_rdi - r(mean)
label var l_rdi_c "L.RDI da center (tru trung binh mau)"

capture drop l_rdi_c2
gen l_rdi_c2 = l_rdi_c^2
label var l_rdi_c2 "L.RDI da center, binh phuong"

*-------------------------------------------------------------------------------
* (1) Mo hinh ROA voi bien da center - so sanh he so voi ban goc
*-------------------------------------------------------------------------------
display ""
display "===== (1) Mo hinh ROA voi L.RDI da center ====="
xtreg roa l_rdi_c l_rdi_c2 size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)

display ""
display "--- utest cho mo hinh ROA (centered) ---"
capture noisily utest l_rdi_c l_rdi_c2

display ""
display "===== (2) Mo hinh ROE voi L.RDI da center ====="
xtreg roe l_rdi_c l_rdi_c2 size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)

display ""
display "--- utest cho mo hinh ROE (centered) ---"
capture noisily utest l_rdi_c l_rdi_c2

display ""
display "=================================================================="
display "Doc ket qua: CHI BAO CAO SO THAT (p-value, turning point) cho GV."
display "KHONG tu dien giai ket luan truoc khi GV xem - gui nguyen log nay."
display "So sanh voi utest ban goc (chua center, tu Buoc9): ROA p=0.0449;"
display "ROE p=0.0491 - neu p-value o day lech dang ke, ghi chu lai, khong"
display "tu suy doan nguyen nhan."
display "=================================================================="
