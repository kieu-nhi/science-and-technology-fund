*===============================================================================
* BUOC 10 - WILD CLUSTER BOOTSTRAP (Bo sung 1, UU TIEN SO 1 theo phan hoi GV)
* Muc tieu: kiem tra do tin cay cua he so bac hai (l_rdi2) voi 53 cum (DN),
* dung phuong phap chuan hien dai khi so cum huu han/khong lon, thay the cho
* suy dien tiem can (asymptotic) thong thuong cua vce(cluster).
*
* CHAY FILE NAY BANG "do Buoc10_WildBootstrap.do" NGAY SAU KHI da chay xong
* Tuan2_TWFE_FIXED.do TRONG CUNG 1 PHIEN (can l_rdi, l_rdi2, data_clean.dta...)
*===============================================================================

capture ssc install boottest

*-------------------------------------------------------------------------------
* MO HINH ROA (mo hinh chinh, Bang 2 cot 4 - M4_FE_quad)
*-------------------------------------------------------------------------------
display ""
display "===== WILD CLUSTER BOOTSTRAP - ROA (mo hinh bac hai chinh) ====="
quietly xtreg roa l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)

display ""
display "--- boottest cho l_rdi2 (he so bac hai - trong tam cua H2) ---"
boottest l_rdi2, cluster(ma_cp2) boottype(wild) reps(999) seed(12345)

display ""
display "--- boottest cho l_rdi (he so bac 1, de doi chieu) ---"
boottest l_rdi, cluster(ma_cp2) boottype(wild) reps(999) seed(12345)

*-------------------------------------------------------------------------------
* MO HINH ROE (Bang 2b cot 2 - M6_FE_ROE_quad) - chay them de doi chieu
*-------------------------------------------------------------------------------
display ""
display "===== WILD CLUSTER BOOTSTRAP - ROE (mo hinh bac hai, doi chieu) ====="
quietly xtreg roe l_rdi l_rdi2 size ln_age lev liq tang grow l_rdi_x_covid i.year, ///
    fe vce(cluster ma_cp2)

display ""
display "--- boottest cho l_rdi2 (ROE) ---"
boottest l_rdi2, cluster(ma_cp2) boottype(wild) reps(999) seed(12345)

display ""
display "--- boottest cho l_rdi (ROE) ---"
boottest l_rdi, cluster(ma_cp2) boottype(wild) reps(999) seed(12345)

display ""
display "=================================================================="
display "Doc ket qua: nhin dong 'p-value' cua tung boottest."
display "Kich ban A - p < 0.05 cho l_rdi2 (ROA): he so bac hai duoc cung co them"
display "  bang chung, viet vao manu: 'duoc xac nhan duoi wild cluster bootstrap"
display "  (p=...), phuong phap phu hop voi so cum huu han.'"
display "Kich ban B - p >= 0.05: do manh cua H2 can duoc viet lai ngay trong ban"
display "  thao theo huong 'bang chung o muc bien', va bao cao GV ngay."
display "=================================================================="
