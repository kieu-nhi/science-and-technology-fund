*===============================================================================
* BUOC 9 - 5 KIEM DINH ROBUSTNESS MOI (Phan A, huong_dan_cong_viec_tuan3.md)
* (1) utest Lind-Mehlum   (2) placebo lead F.RDI   (3) lag-2 L2.RDI
* (4) do nhay voi nguong winsorize   (5) panel diagnostics (tu tuong quan,
*     phuong sai thay doi theo nhom)
*
* CHAY FILE NAY BANG "do Buoc9_Robustness5.do" NGAY SAU KHI da chay xong
* Tuan2_TWFE.do TRONG CUNG 1 PHIEN (can l_rdi, l_rdi2, data_clean.dta...)
*===============================================================================

*-------------------------------------------------------------------------------
* CAI DAT GOI CAN THIET (1 lan)
*-------------------------------------------------------------------------------
capture ssc install utest
capture ssc install xtserial
capture ssc install xtscc
capture ssc install xttest3

* KHONG dung "eststo clear" o day - se xoa mat M2_FE, M4_FE_quad da luu tu
* Tuan2_TWFE_FIXED.do (can de so sanh o Buoc (3) va (4) ben duoi).

*===============================================================================
* (1) UTEST (LIND & MEHLUM 2010) - kiem tra dang hinh U/∩ co thuc su "dat"
*     khong, khong chi dua vao dau he so bac hai co y nghia
*===============================================================================
display ""
display "===== (1) UTEST - kiem dinh Lind-Mehlum cho dang ∩ (ROA, mo hinh stock) ====="
quietly xtreg roa l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)
* utest can bien goc (chua binh phuong) va bien da binh phuong, theo dung thu tu
* X, X^2 trong danh sach bien cua mo hinh vua uoc luong
utest l_rdi l_rdi2
* Doc ket qua: utest kiem tra DONG THOI ca 2 dieu kien "do doc o 2 dau mut deu
* co dau nguoc nhau VA diem cuc tri nam trong khoang quan sat". Neu p<0.05 o
* dong "Overall test of H0: ... monotone or U shape" -> bac bo H0 don dieu/U
* gia -> xac nhan dang ∩ (voi he so bac hai am) la THUC SU co y nghia, khong
* chi la mot duong cong gia tao tu da thuc bac hai.

display ""
display "===== (1b) UTEST cho ROE (tham khao, he so bac hai chi co y nghia 10%) ====="
quietly xtreg roe l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)
utest l_rdi l_rdi2

*===============================================================================
* (2) PLACEBO LEAD TEST - dung F.RDI (nam SAU) thay L.RDI; neu he so F.RDI
*     KHONG co y nghia -> cung co bang chung chieu nhan qua dung (RDI nam t-1
*     anh huong ROA nam t, chu khong phai ROA tuong lai "du doan nguoc" RDI)
*===============================================================================
capture drop f_rdi
capture drop f_rdi2
gen f_rdi  = F.rdi
gen f_rdi2 = f_rdi^2
label var f_rdi "Placebo: RDI nam t+1 (dang la F.rdi)"

display ""
display "===== (2) PLACEBO LEAD TEST - F.RDI thay L.RDI (ky vong KHONG co y nghia) ====="
eststo Placebo_Lead_ROA: xtreg roa f_rdi size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)
eststo Placebo_Lead_ROE: xtreg roe f_rdi size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)
esttab Placebo_Lead_ROA Placebo_Lead_ROE, b(%9.4f) se(%9.4f) ///
    star(* 0.1 ** 0.05 *** 0.01) keep(f_rdi) stats(N r2, labels("N" "R-sq")) ///
    mtitles("Placebo-ROA" "Placebo-ROE")
* Doc ket qua: neu f_rdi KHONG co y nghia thong ke (p>0.1) o ca 2 mo hinh ->
* cung co cho lap luan L.RDI thuc su "di truoc" ROA ve mat thoi gian, khong
* phai ngau nhien tuong quan do mot yeu to thu 3 gay ra ca 2 chieu.

*===============================================================================
* (3) LAG-2 (L2.RDI) - kiem tra do ben vung cua do tre duoc chon (t-1)
*===============================================================================
capture drop l2_rdi
capture drop l2_rdi2
gen l2_rdi  = L2.rdi
gen l2_rdi2 = l2_rdi^2
label var l2_rdi "RDI tre 2 ky = RDI(t-2)"

display ""
display "===== (3) LAG-2 (L2.RDI) - so sanh voi L.RDI(t-1) ====="
eststo Lag2_ROA_lin:  xtreg roa l2_rdi size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)
eststo Lag2_ROA_quad: xtreg roa l2_rdi l2_rdi2 size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)
esttab M2_FE Lag2_ROA_lin M4_FE_quad Lag2_ROA_quad, b(%9.4f) se(%9.4f) ///
    star(* 0.1 ** 0.05 *** 0.01) stats(N r2, labels("N" "R-sq")) ///
    mtitles("L.RDI tuyen tinh" "L2.RDI tuyen tinh" "L.RDI bac hai" "L2.RDI bac hai") ///
    keep(l_rdi l_rdi2 l2_rdi l2_rdi2)
* Doc ket qua: neu dau va do lon he so L2.RDI gan giong L.RDI -> ket qua khong
* qua nhay voi lua chon do tre cu the; neu khac han -> can giai thich them.

*===============================================================================
* (4) DO NHAY VOI NGUONG WINSORIZE - so sanh 1%/99% (dang dung) voi 5%/95%
*     va voi du lieu KHONG winsorize (raw), tren bien goc roa/rdi/rdi2 truoc
*     khi winsorize trong lam_sach_du_lieu.do.
*     LUU Y: file data_clean.dta da winsorize san o muc 1/99 - de kiem tra
*     nguong khac, PHAI tinh lai tu dau tren bien raw (truoc winsorize). Neu
*     file goc (truoc winsorize) khong con luu rieng, doan nay chi lam duoc
*     khi quay lai lam_sach_du_lieu.do them 1 nhanh winsorize 5%.
*     --> Cach don gian hon, lam duoc NGAY tren data_clean.dta: dung residual
*     threshold winsorize THEM 1 lan nua len chinh bien da winsorize 1/99 o
*     muc chat hon (ví du 5/95) de xem huong thay doi khi "winsorize manh tay
*     hon" - day la kiem tra do nhay theo HUONG tang muc winsorize, khong
*     phai thay the hoan toan cho ban 1/99 goc.
*-------------------------------------------------------------------------------
capture drop roa_w5 rdi_w5 rdi_w5_sq l_rdi_w5 l_rdi_w5_sq
* Ban winsor2 dang cai KHONG ho tro option gen() -> dung suffix() thay the.
* suffix() tao bien moi ten la "<tenbien><suffix>", vd: roa_w5, rdi_w5.
winsor2 roa, cuts(5 95) suffix(_w5)
winsor2 rdi, cuts(5 95) suffix(_w5)
gen rdi_w5_sq = rdi_w5^2
gen l_rdi_w5    = L.rdi_w5
gen l_rdi_w5_sq = l_rdi_w5^2

display ""
display "===== (4) DO NHAY VOI NGUONG WINSORIZE - 1/99 (hien dung) vs 5/95 ====="
eststo Winsor5_ROA_lin:  xtreg roa_w5 l_rdi_w5 size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)
eststo Winsor5_ROA_quad: xtreg roa_w5 l_rdi_w5 l_rdi_w5_sq size ln_age lev liq tang grow i.year, ///
    fe vce(cluster ma_cp2)
esttab M2_FE Winsor5_ROA_lin M4_FE_quad Winsor5_ROA_quad, b(%9.4f) se(%9.4f) ///
    star(* 0.1 ** 0.05 *** 0.01) stats(N r2, labels("N" "R-sq")) ///
    mtitles("Winsor 1/99 (chinh)" "Winsor 5/95 - tuyen tinh" "Winsor 1/99 bac hai (chinh)" "Winsor 5/95 - bac hai")

*===============================================================================
* (5) PANEL DIAGNOSTICS - tu tuong quan va phuong sai thay doi theo nhom
*===============================================================================
display ""
display "===== (5a) XTSERIAL - kiem dinh tu tuong quan bac 1 (Wooldridge 2002) ====="
* xtserial yeu cau bien khong co L. (dung bien goc), tu dong xtset
capture which xtserial
if _rc != 0 {
    display as error "Goi xtserial chua co tren may - thu cai qua 'net' (nguon Stata Journal):"
    capture net install st0039_2, from("http://www.stata-journal.com/software/sj19-1")
    if _rc != 0 {
        display as error "Van khong cai duoc xtserial (co the do khong co mang)."
        display as error "-> Bo qua (5a), van co the ket luan dua vao (5b)/(5c) va vce(cluster) dang dung."
    }
}
capture which xtserial
if _rc == 0 {
    xtserial roa l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid
    display "Doc ket qua: H0 = khong co tu tuong quan bac 1. Neu p<0.05 -> CO tu"
    display "tuong quan -> SE cum theo DN (dang dung) van la lua chon phu hop vi"
    display "no da tinh den tu tuong quan trong noi bo DN theo thoi gian."
}
else {
    display as error "(5a) BO QUA - xtserial khong cai duoc tren may nay."
}

display ""
display "===== (5b) XTTEST3 - kiem dinh phuong sai thay doi theo nhom (modified Wald) ====="
capture which xttest3
if _rc != 0 {
    display as error "Goi xttest3 chua co - thu cai lai qua ssc:"
    capture ssc install xttest3, replace
}
quietly xtreg roa l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid i.year, fe
capture noisily xttest3
if _rc == 0 {
    display "Doc ket qua: H0 = phuong sai dong nhat giua cac DN. Neu p<0.05 -> CO"
    display "phuong sai thay doi theo nhom -> cung la ly do de tiep tuc dung SE cum"
    display "theo doanh nghiep (vce cluster) nhu dang lam, vi no mien nhiem voi ca"
    display "heteroskedasticity LAN tu tuong quan trong cum."
}
else {
    display as error "(5b) BO QUA - xttest3 khong cai duoc tren may nay."
}

display ""
display "===== (5c) XTSCC (Driscoll-Kraay SE) - doi chieu neu (5a)/(5b) phat hien van de ====="
capture xtscc roa l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid i.year, fe
if _rc == 0 {
    eststo DK_ROA
    esttab M4_FE_quad DK_ROA, b(%9.4f) se(%9.4f) star(* 0.1 ** 0.05 *** 0.01) ///
        mtitles("Cluster SE (chinh)" "Driscoll-Kraay SE") keep(l_rdi l_rdi2) ///
        stats(N r2, labels("N" "R-sq"))
    display "Doc ket qua: neu he so l_rdi/l_rdi2 van giu dau va muc y nghia tuong"
    display "duong voi SE cum ban dau -> ket qua KHONG nhay voi cach xu ly tu"
    display "tuong quan/phuong sai thay doi theo nhom."
}
else {
    display as error "xtscc khong chay duoc (co the chua cai dat thanh cong qua ssc)."
}

*-------------------------------------------------------------------------------
* XUAT BANG TONG HOP 5 KIEM DINH RA EXCEL
*-------------------------------------------------------------------------------
estimates restore Placebo_Lead_ROA
outreg2 using Robustness5_Placebo_Lag2_Winsor.xls, replace ctitle("Placebo lead - ROA")
estimates restore Placebo_Lead_ROE
outreg2 using Robustness5_Placebo_Lag2_Winsor.xls, append ctitle("Placebo lead - ROE")
estimates restore Lag2_ROA_lin
outreg2 using Robustness5_Placebo_Lag2_Winsor.xls, append ctitle("Lag-2 tuyen tinh")
estimates restore Lag2_ROA_quad
outreg2 using Robustness5_Placebo_Lag2_Winsor.xls, append ctitle("Lag-2 bac hai")
estimates restore Winsor5_ROA_lin
outreg2 using Robustness5_Placebo_Lag2_Winsor.xls, append ctitle("Winsor 5/95 tuyen tinh")
estimates restore Winsor5_ROA_quad
outreg2 using Robustness5_Placebo_Lag2_Winsor.xls, append ctitle("Winsor 5/95 bac hai")

display ""
display "=================================================================="
display "HOAN TAT BUOC 9. Xem ket qua (1) va (5a)(5b)(5c) tren man hinh/log,"
display "bang (2)(3)(4) da xuat ra Robustness5_Placebo_Lag2_Winsor.xls"
display "=================================================================="
