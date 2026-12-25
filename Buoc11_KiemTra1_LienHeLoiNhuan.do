*===============================================================================
* BUOC 11 - KIEM TRA 1 (huong_dan_proxy_quy_356.md, Phan III):
* LIEN HE CO HOC GIUA QUYET DINH TRICH LAP QUY 356 VA LOI NHUAN SAU THUE
*
* Vi sao can: Quy 356 trich tu LNST (toi thieu 10% LNST theo ND 13/2020).
* Quyet dinh trich lap PHU THUOC CO HOC vao loi nhuan ky truoc - day la kenh
* dong thoi (simultaneity) RIENG cua proxy nay, ngoai nhan qua nguoc thong
* thuong. Lag 1 (L.RDI) giam nhung KHONG triet tieu kenh nay vi LNST co
* tinh ben theo thoi gian.
*
* CHAY FILE NAY BANG "do Buoc11_KiemTra1_LienHeLoiNhuan.do" NGAY SAU KHI da
* chay xong Tuan2_TWFE_FIXED.do TRONG CUNG 1 PHIEN.
*
* LUU Y QUAN TRONG VE DU LIEU: data_clean.dta hien chi co cac bien TI LE da
* winsorize (roa, roe, rdi, size=ln(tong tai san)...), KHONG co cac bien
* MUC TUYET DOI goc (LNST, Tong tai san, so du Quy 356, muc trich lap nam).
* Doan code duoi day dung XAP XI tu cac ti le san co:
*   tai_san = exp(size)        (vi size = ln(tai san))
*   lnst    = roa * tai_san    (vi roa = LNST / tai san)
*   delta_quy = drdi * tai_san (xap xi muc TANG/GIAM so du quy trong nam -
*               KHONG phai "muc trich lap" thuc su, vi so du co the giam
*               do chi dung, khong chi do khong trich them)
* Day la xap xi hop ly de co ket qua SO BO ngay, nhung KHONG chinh xac
* tuyet doi nhu dung so lieu muc goc tu BCTC/Tong_hop_1.xlsx. Neu file goc
* con luu rieng LNST/Tong tai san/Quy 356 ở MUC TUYET DOI, NEN doi lai dung
* so goc do truoc khi dua vao manuscript chinh thuc - ghi ro trong
* quyet_dinh_do_luong.md day la xap xi, khong phai so lieu BCTC truc tiep.
*===============================================================================

capture drop tai_san
gen tai_san = exp(size)
label var tai_san "Tong tai san xap xi = exp(size)"

capture drop lnst
gen lnst = roa * tai_san
label var lnst "LNST xap xi = ROA x Tong tai san"

capture drop l_lnst
gen l_lnst = L.lnst
label var l_lnst "LNST(t-1) xap xi - dung lam kiem soat robustness"

*-------------------------------------------------------------------------------
* BUOC 1 - Luong hoa muc do L.RDI (quy nam t-1) phu thuoc vao loi nhuan
*-------------------------------------------------------------------------------
display ""
display "===== (1) L.RDI phu thuoc ROA cung ky (= ROA nam t-1) hay khong? ====="
xtreg l_rdi roa size ln_age lev i.year, fe vce(cluster ma_cp2)
display "Doc ket qua: he so cua 'roa' o day CHINH LA ROA nam t-1 (cung ky voi"
display "L.RDI). Ky vong he so DUONG va co y nghia -> xac nhan quy nam t-1"
display "co lien he co hoc voi loi nhuan nam t-1 (trich lap tu LNST)."

display ""
display "===== (1b) L.RDI phu thuoc ROE cung ky - doi chieu ====="
xtreg l_rdi roe size ln_age lev i.year, fe vce(cluster ma_cp2)

*-------------------------------------------------------------------------------
* BUOC 2a - Them LNST(t-1) xap xi vao mo hinh ROA chinh (robustness)
*-------------------------------------------------------------------------------
display ""
display "===== (2a) Mo hinh ROA chinh (M4_FE_quad) + kiem soat L.LNST xap xi ====="
xtreg roa l_rdi l_rdi2 l_lnst size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)
display ""
display "So sanh voi mo hinh GOC (khong co l_lnst, tu Tuan2_TWFE_FIXED.do):"
display "  l_rdi = 1.994969 (p=0.031) ; l_rdi2 = -39.29267 (p=0.042)"
display "Kich ban A - he so o day GIU NGUYEN dau/do lon/muc y nghia tuong duong:"
display "  ket luan khong doi -> viet 1 cau vao manu: 'khong doi khi kiem soat"
display "  LNST ky truoc'."
display "Kich ban B - he so DOI DANG KE (dau, do lon, hoac mat y nghia):"
display "  BAO CAO GV NGAY, KHONG tu viet van xuoi giai thich."

*-------------------------------------------------------------------------------
* BUOC 2b - Proxy thay the: ty le bien dong quy / LNST cung ky
*-------------------------------------------------------------------------------
* LUU Y: day la xap xi CHO "ty le trich lap/LNST" ma huong dan goc de xuat,
* nhung dung DELTA (bien dong so du) thay vi "muc trich lap" thuc su, vi
* khong co du lieu muc trich lap rieng. Delta co the am (quy giam do chi
* dung) - khac ban chat voi "trich lap" (luon >=0 theo dinh nghia). Phai
* ghi ro han che nay khi dien giai, KHONG goi day la "ty le trich lap".
capture drop delta_quy
gen delta_quy = drdi * tai_san
label var delta_quy "Xap xi muc tang/giam so du Quy 356 trong nam (co the am)"

capture drop trich_lech
gen trich_lech = delta_quy / lnst
label var trich_lech "Xap xi ty le bien dong quy / LNST cung ky (THAM KHAO)"

quietly summarize trich_lech, detail
display ""
display "===== Thong ke trich_lech (xap xi) ====="
display "min=" r(min) "  p50=" r(p50) "  p99=" r(p99) "  max=" r(max)

display ""
display "===== (2b) Mo hinh ROA voi proxy trich_lech (THAM KHAO, khong phai chuan) ====="
xtreg roa trich_lech size ln_age lev liq tang grow i.year, fe vce(cluster ma_cp2)

display ""
display "=================================================================="
display "HOAN TAT KIEM TRA 1. Doc ket qua (1)/(1b) va (2a) truoc; (2b) chi"
display "mang tinh tham khao do han che du lieu (khong co muc trich lap thuc)."
display "=================================================================="
