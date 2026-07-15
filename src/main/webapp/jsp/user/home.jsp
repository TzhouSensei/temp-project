<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/jsp/common/header.jspf" %>

<section class="hero text-white text-center py-5">
    <div class="container py-5">
        <h1 class="display-5 fw-bold">Sân Bóng Hoa Sen</h1>
        <p class="lead">Đặt sân, sẵn sàng bùng nổ — chọn khung giờ chỉ trong vài giây.</p>
        <a class="btn btn-warning btn-lg fw-bold px-4" href="${pageContext.request.contextPath}/booking">
            <i class="fa-solid fa-calendar-check me-2"></i>Đặt lịch trực quan
        </a>
    </div>
</section>

<main class="container my-5">
    <h2 class="text-center mb-4 fw-bold">Sân đang phục vụ</h2>
    <div class="row g-4 justify-content-center">
        <c:forEach items="${fields}" var="f" varStatus="st">
            <c:if test="${st.index < 4}">
                <div class="col-md-6 col-lg-6 col-xl-3">
                    <div class="card field-card h-100">
                        <div class="card-body">
                            <i class="fa-solid fa-futbol fa-2x" style="color: var(--primary);"></i>
                            <h4 class="mt-3">${f.ten_san}</h4>
                            <p class="text-muted mb-1">${f.loai_san}</p>
                            <h5 class="mb-2" style="color: var(--primary);">${f.gia_theo_gio} VNĐ/giờ</h5>
                            <span class="badge" style="background: var(--primary);">${f.trang_thai}</span>
                        </div>
                        <div class="card-footer bg-white border-0 pb-3">
                            <a class="btn w-100" style="background: var(--primary); color: white;" href="${pageContext.request.contextPath}/booking">Đặt sân</a>
                        </div>
                    </div>
                </div>
            </c:if>
        </c:forEach>
    </div>
</main>

<%@ include file="/jsp/common/footer.jspf" %>