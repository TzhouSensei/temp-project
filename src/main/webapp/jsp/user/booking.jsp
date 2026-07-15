<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jspf" %>
<fmt:setLocale value="vi_VN"/>
<main class="schedule-page">
    <div class="schedule-header">
        <div class="container-fluid px-3 d-flex justify-content-between align-items-center">
            <a href="${pageContext.request.contextPath}/home" class="btn-back text-white"><i class="fa-solid fa-chevron-left"></i></a>
            <h1 class="schedule-title">Đặt lịch ngày trực quan</h1>
            <div class="date-selector">
                <input type="date" id="booking-date" min="${today}" value="${viewDate}">
                <i class="fa-solid fa-calendar-days"></i>
            </div>
        </div>
    </div>

    <div class="container-fluid px-3 schedule-body">
        <div class="legend-bar">
            <div class="legend-item"><span class="dot free"></span><span>Trống</span></div>
            <div class="legend-item"><span class="dot pending"></span><span>Đang giữ</span></div>
            <div class="legend-item"><span class="dot booked"></span><span>Đã đặt</span></div>
            <div class="legend-item"><span class="dot event">!</span><span>Sự kiện</span></div>
        </div>

        <a href="${pageContext.request.contextPath}/home" class="link-pricing">Xem sân &amp; bảng giá</a>

        <c:if test="${not empty error}">
            <div class="alert alert-danger py-2 small">${error}</div>
        </c:if>

        <c:choose>
            <c:when test="${empty fields}">
                <div class="alert alert-warning">Chưa có dữ liệu sân. Chạy <code>database/football_booking.sql</code> trong SSMS.</div>
            </c:when>
            <c:otherwise>
                <div class="schedule-table-wrap">
                    <!-- Timeline 6:00 → 24:00 -->
                    <div class="timeline-bar">
                        <div class="timeline-label-col"></div>
                        <div class="timeline-track">
                            <span>6:00</span><span>8:00</span><span>10:00</span><span>12:00</span>
                            <span>14:00</span><span>16:00</span><span>18:00</span><span>20:00</span><span>22:00</span><span>24:00</span>
                        </div>
                    </div>

                    <div class="table-scroll">
                        <table class="schedule-table" id="schedule-table">
                            <thead>
                                <tr class="buoi-row">
                                    <th class="sticky-col"></th>
                                    <th colspan="3" class="buoi-th sang">Sáng</th>
                                    <th colspan="3" class="buoi-th chieu">Chiều</th>
                                    <th colspan="3" class="buoi-th toi">Tối</th>
                                </tr>
                                <tr class="hour-row">
                                    <th class="sticky-col corner-th">Sân</th>
                                    <c:forEach items="${headers}" var="h">
                                        <th class="hour-th">${h.label}</th>
                                    </c:forEach>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${fields}" var="f">
                                    <tr>
                                        <th class="sticky-col field-th">${f.ten_san}</th>
                                        <c:set var="rowSlots" value="${schedule[f.ma_san]}"/>
                                        <c:forEach items="${rowSlots}" var="s">
                                            <c:set var="sc" value="${s.status_code}"/>
                                            <td class="slot-td ${sc == 0 ? 'free' : sc == 1 ? 'pending' : sc == 2 ? 'booked' : 'event'}"
                                                data-field="${f.ma_san}"
                                                data-field-name="${f.ten_san}"
                                                data-slot="${s.so_ca}"
                                                data-time="${s.nhan_ca}"
                                                data-status="${sc}"
                                                title="${f.ten_san} · ${s.nhan_ca}">
                                                <c:choose>
                                                    <c:when test="${sc == 4}"><span class="event-mark">!</span></c:when>
                                                    <c:when test="${sc == 0}"><span class="slot-hint">${s.gio_bat_dau}</span></c:when>
                                                    <c:otherwise><span class="slot-hint">${s.gio_bat_dau}</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                        </c:forEach>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="footer-action" id="footer-action">
        <div class="footer-progress"><div id="footer-progress-bar"></div></div>
        <button type="button" id="btn-next" class="btn-next" disabled>TIẾP THEO</button>
    </div>
</main>

<!-- Modal -->
<div class="modal fade" id="bookingModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content booking-modal">
            <div class="modal-header booking-modal-header">
                <h5 class="modal-title fw-bold">Thông tin đặt sân</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body p-4">
                <div class="booking-summary">
                    <p class="mb-1"><i class="fa-regular fa-futbol me-2" style="color: var(--primary);"></i><b>Sân:</b> <span id="modal-field"></span></p>
                    <p class="mb-1"><i class="fa-regular fa-calendar me-2" style="color: var(--primary);"></i><b>Ngày:</b> <span id="modal-date"></span></p>
                    <p class="mb-0"><i class="fa-regular fa-clock me-2" style="color: var(--primary);"></i><b>Thời gian:</b> <span id="modal-time"></span></p>
                </div>
                <div id="modal-error" class="alert alert-danger py-2 small d-none mt-3"></div>
                <form id="booking-form" class="mt-3">
                    <input type="hidden" id="form-field" name="field">
                    <input type="hidden" id="form-date" name="date" value="${viewDate}">
                    <input type="hidden" id="form-slot" name="slot">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="form-name" name="name" placeholder="Nhập họ và tên" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Số điện thoại <span class="text-danger">*</span></label>
                        <input type="tel" class="form-control" id="form-phone" name="phone" placeholder="Nhập số điện thoại" required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label fw-semibold">Ghi chú <span class="text-muted fw-normal">(không bắt buộc)</span></label>
                        <textarea class="form-control" id="form-note" rows="2" placeholder="Nhập ghi chú nếu có"></textarea>
                    </div>
                    <div class="modal-actions">
                        <button type="button" class="btn btn-cancel" data-bs-dismiss="modal">HỦY</button>
                        <button type="submit" class="btn btn-confirm" id="btn-confirm">XÁC NHẬN ĐẶT</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    window.BOOKING_CTX = '${pageContext.request.contextPath}';
    window.BOOKING_DATE = '${viewDate}';
</script>
<%@ include file="/jsp/common/footer.jspf" %>
<script src="${pageContext.request.contextPath}/js/booking.js"></script>
