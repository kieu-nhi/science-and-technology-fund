*===============================================================================
* BUOC 12 - KIEM TRA 2 (huong_dan_proxy_quy_356.md, Phan III):
* TRAN QUY DINH (30% VON DIEU LE) VA CHUAN HOA THAY THE (Quy/VDL)
*
* ****************  CHAN TRUOC KHI CHAY  ****************
* File nay KHONG chay duoc tren data_clean.dta hien tai, vi thieu bien
* "Von dieu le" (VDL) cua tung DN-nam. data_clean.dta hien chi co cac
* bien ti le da chuan hoa theo TONG TAI SAN (roa, rdi, size=ln(tai san)),
* khong co VDL o muc tuyet doi.
*
* VIEC CAN LAM TRUOC (ngoai Stata):
*   1. Quay lai file du lieu goc (Tong_hop_1.xlsx hoac nguon BCTC) de lay
*      cot "Von dieu le" (hoac "Von co phan") cho tung ma_cp2 + year.
*   2. Ghep (merge) cot nay vao data_clean.dta theo khoa ma_cp2 + year,
*      luu lai thanh data_clean.dta (hoac ban moi, roi sua dong "use" duoi
*      day cho dung ten file).
*   3. Can them bien "quy356" (SO DU TUYET DOI cua Quy 356, khong phai ty
*      le) va "tai_san" (TONG TAI SAN TUYET DOI) - neu chua co san, co the
*      xap xi tai_san = exp(size) va quy356 = rdi * tai_san (xem Buoc11 de
*      biet vi sao day la xap xi, khong phai so goc BCTC).
*
* SAU KHI CO VON_DIEU_LE TRONG DU LIEU, BO DAU "*" o cac dong code mau duoi
* day (hien dang COMMENT HOA TOAN BO vi chua chay duoc) va chay lai.
*===============================================================================

display ""
display "===== KIEM TRA BIEN von_dieu_le CO TON TAI CHUA ====="
capture confirm variable von_dieu_le
if _rc != 0 {
    display as error "CHUA CO bien 'von_dieu_le' trong du lieu dang mo."
    display as error "-> KHONG THE chay Kiem tra 2. Xem huong dan o dau file nay"
    display as error "   de bo sung du lieu Von dieu le truoc, roi chay lai."
    display as error "-> Bao cao tinh trang nay (thieu du lieu VDL) khi gui GV."
    exit 0
}

*-------------------------------------------------------------------------------
* Tu day chi chay duoc SAU KHI da co von_dieu_le trong du lieu
*-------------------------------------------------------------------------------
capture drop tai_san
gen tai_san = exp(size)

capture drop quy356
gen quy356 = rdi * tai_san
label var quy356 "So du Quy 356 xap xi = RDI x Tong tai san"

*-------------------------------------------------------------------------------
* (1) Kiem tra tran 30% von dieu le
*-------------------------------------------------------------------------------
display ""
display "===== (1) Ty le Quy 356 / Von dieu le - kiem tra tran 30% ====="
capture drop ty_le_vdl
gen ty_le_vdl = quy356 / von_dieu_le
quietly summarize ty_le_vdl, detail
display "Ty le Quy356/VDL: min=" r(min) "  p50=" r(p50) "  p99=" r(p99) "  max=" r(max)

count if ty_le_vdl >= 0.30
display "So quan sat CHAM/VUOT tran 30% VDL: " r(N)
display "Doc ket qua: neu r(N)=0 -> khong DN nao bi rang buoc tran, viet 1 cau"
display "trong manu: 'khong co doanh nghiep nao chiu rang buoc tran trich lap"
display "30% von dieu le'. Neu r(N)>0 -> ghi nhan so luong, xem cac DN nay nam"
display "o dau tren duong cong turning point (so sanh voi RDI quan sat)."

*-------------------------------------------------------------------------------
* (2) Chuan hoa thay the: chay lai mo hinh chinh voi Quy/VDL thay Quy/Tai san
*-------------------------------------------------------------------------------
capture drop rdi_vdl
gen rdi_vdl = quy356 / von_dieu_le

capture drop l_rdi_vdl
gen l_rdi_vdl = L.rdi_vdl
label var l_rdi_vdl "RDI chuan hoa theo VDL, tre 1 ky"

capture drop l_rdi_vdl2
gen l_rdi_vdl2 = l_rdi_vdl^2

display ""
display "===== (2) Mo hinh ROA voi chuan hoa thay the (Quy/Von dieu le) ====="
xtreg roa l_rdi_vdl l_rdi_vdl2 size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)

display ""
display "--- Turning point theo chuan hoa VDL (can nlcom, ty so khong tuyen tinh) ---"
capture noisily nlcom -_b[l_rdi_vdl]/(2*_b[l_rdi_vdl2])

display ""
display "=================================================================="
display "Doc ket qua (2): so sanh DAU va MUC Y NGHIA cua l_rdi_vdl/l_rdi_vdl2"
display "voi mo hinh chinh (Quy/Tai san): l_rdi=1.994969(p=0.031),"
display "l_rdi2=-39.29267(p=0.042)."
display "Kich ban A - ket luan giu nguyen duoi ca 2 don vi chuan hoa: ghi 1 cau"
display "  'ket luan khong phu thuoc don vi chuan hoa (tong tai san hay von"
display "  dieu le)'."
display "Kich ban B - ket luan doi khi doi don vi: BAO CAO GV NGAY."
display "=================================================================="
