<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jspf" %>
<main class="container my-5" style="background: #ffffff; padding: 30px; border-radius: 16px;">
    <c:choose>
        <c:when test="${empty invoice}">
            <div class="alert alert-warning">Không tìm thấy hóa đơn.</div>
        </c:when>
        <c:otherwise>
            <c:if test="${param.paid=='1'}">
                <div class="alert alert-success no-print">Thanh toán cọc thành công. Lịch đã chuyển sang <b>ĐÃ ĐẶT</b>.</div>
            </c:if>

            <div class="invoice card shadow-sm mx-auto">
                <div class="card-body p-4 p-md-5">
                    <div class="invoice-header d-flex justify-content-between align-items-start flex-wrap gap-2">
                        <div>
                            <h2 class="mb-1" style="color: var(--primary);">⚽ SÂN BÓNG HOA SEN</h2>
                            <p class="text-muted mb-0">Hóa đơn đặt sân trực tuyến</p>
                        </div>
                        <div class="text-end">
                            <h5 class="mb-0">Mã HĐ: <span style="color: var(--primary);">${invoice.ma_hd}</span></h5>
                            <small class="text-muted">${invoice.ngay_lap}</small>
                        </div>
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-md-6">
                            <p class="mb-1"><b>Khách hàng:</b> ${invoice.ho_ten}</p>
                            <p class="mb-1"><b>Số điện thoại:</b> ${invoice.sdt}</p>
                            <p class="mb-0"><b>Tên sân:</b> ${invoice.ten_san} (${invoice.loai_san})</p>
                        </div>
                        <div class="col-md-6">
                            <p class="mb-1"><b>Ngày:</b> ${invoice.ngay_dat}</p>
                            <p class="mb-1"><b>Buổi:</b> ${invoice.buoi}</p>
                            <p class="mb-0"><b>Ca:</b> ${invoice.ca}</p>
                        </div>
                    </div>

                    <div class="invoice-row"><span>Giá sân (2 giờ)</span><span><fmt:formatNumber value="${invoice.tong_tien}" type="number"/> VNĐ</span></div>
                    <div class="invoice-row"><span>Tiền cọc</span><span><fmt:formatNumber value="${invoice.tien_coc}" type="number"/> VNĐ</span></div>
                    <div class="invoice-row"><span>Tiền còn lại (thanh toán tại sân)</span><span><fmt:formatNumber value="${invoice.so_tien_con_lai}" type="number"/> VNĐ</span></div>

                    <div class="mt-3 mb-4">
                        <b>Trạng thái:</b>
                        <span class="badge ${invoice.trang_thai=='ĐÃ THANH TOÁN' ? 'bg-success' : invoice.trang_thai=='ĐÃ HỦY' ? 'bg-secondary' : invoice.trang_thai=='ĐANG XỬ LÝ' ? 'bg-info' : 'bg-warning text-dark'}">
                            ${invoice.trang_thai}
                        </span>
                    </div>

                    <c:if test="${invoice.trang_thai=='CHƯA THANH TOÁN'}">
                        <div class="countdown-box mb-4 no-print">
                            <p class="mb-1">Giữ sân — thanh toán cọc trong</p>
                            <div id="timer" data-deadline="${invoice.han_thanh_toan}">60:00</div>
                            <p class="small text-muted mb-0">Quá 1 tiếng hệ thống tự hủy và giải phóng sân</p>
                        </div>
                        <form method="post" class="no-print">
                            <input type="hidden" name="id" value="${invoice.ma_hd}">
                            <input type="hidden" name="op" value="cancel">
                            <button class="btn btn-lg w-100 fw-bold mb-2" style="background: var(--primary); color: white;">
                                <i class="fa-solid fa-credit-card me-2"></i>Thanh toán ngay 200.000 VNĐ
                            </button>
                        </form>
                        <form method="post" class="no-print" onsubmit="return confirm('Xác nhận hủy sân?')" action="${pageContext.request.contextPath}/invoice">
                            <input type="hidden" name="id" value="${invoice.ma_hd}">
                            <input type="hidden" name="op" value="cancel">
                            <button class="btn btn-lg w-100" style="background: #dc3545; color: white;">
                                <i class="fa-solid fa-times me-2"></i>Hủy sân
                            </button>
                        </form>
                    </c:if>
                    
                    <c:if test="${invoice.trang_thai=='ĐANG XỬ LÝ'}">
                        <div class="alert alert-info mb-4 no-print">
                            <h5 class="alert-heading"><i class="fa-solid fa-clock me-2"></i>Đang kiểm tra thanh toán</h5>
                            <p class="mb-0">Hệ thống đang kiểm tra việc chuyển khoản của bạn. Vui lòng chờ admin xác nhận.</p>
                            <p class="small text-muted mb-0 mt-2">Liên hệ: <strong>0365365113</strong> để được hỗ trợ nhanh chóng.</p>
                        </div>
                    </c:if>

                    <div class="mt-4 d-flex flex-wrap gap-2 no-print">
                        <button onclick="window.print()" class="btn btn-outline-dark">
                            <i class="fa-solid fa-print me-1"></i>In / Xuất PDF
                        </button>
                        <a href="${pageContext.request.contextPath}/booking" class="btn" style="background: var(--primary); color: white;">Đặt thêm</a>
                        <a href="${pageContext.request.contextPath}/home" class="btn btn-link">Trang chủ</a>
                    </div>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</main>
<%@ include file="/jsp/common/footer.jspf" %>
