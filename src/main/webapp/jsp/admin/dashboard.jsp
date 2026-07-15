<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/jsp/common/header.jspf" %>

<style>
    .admin-dashboard-container {
        background: #ffffff;
        min-height: calc(100vh - 200px);
        padding: 40px 0;
        color: #212121;
    }
    .dashboard-header {
        background: #f5f5f5;
        border-radius: 12px;
        padding: 25px 30px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
        margin-bottom: 30px;
    }
    .dashboard-title {
        color: #0D47A1;
        font-weight: 700;
        margin: 0;
    }
    .welcome-text {
        color: #546e7a;
        margin: 5px 0 0 0;
    }
    .stat-card {
        border: none;
        border-radius: 12px;
        background: #ffffff;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
        transition: all 0.3s ease;
        overflow: hidden;
    }
    .stat-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 8px 25px rgba(0,0,0,0.12);
    }
    .stat-card .card-body {
        padding: 20px;
        background: #01579B;
        color: white;
    }
    .stat-label {
        color: #BBDEFB;
        font-weight: 500;
        font-size: 0.9rem;
    }
    .stat-value {
        color: white;
        font-weight: 700;
        font-size: 2rem;
        margin: 10px 0 0 0;
    }
    .manage-link {
        border: none;
        border-radius: 12px;
        background: #ffffff;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
        transition: all 0.3s ease;
        overflow: hidden;
        color: #212121;
    }
    .manage-link:hover {
        transform: translateY(-5px);
        box-shadow: 0 8px 25px rgba(0,0,0,0.12);
    }
    .manage-link .card-body {
        padding: 20px;
    }
    .manage-link b {
        color: #0D47A1;
        font-weight: 700;
    }
    .manage-link small {
        color: #546e7a;
    }
    .section-title {
        color: #0D47A1;
        font-weight: 700;
        margin-bottom: 20px;
    }
    .btn-logout {
        background: linear-gradient(135deg, #ef5350 0%, #c62828 100%);
        border: none;
        padding: 10px 20px;
        font-weight: 600;
        border-radius: 8px;
        transition: all 0.3s ease;
    }
    .btn-logout:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 20px rgba(198, 40, 40, 0.3);
    }
</style>

<div class="admin-dashboard-container">
    <main class="container">
        <div class="dashboard-header">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">
                <div>
                    <h2 class="dashboard-title">
                        <i class="fa-solid fa-gauge-high me-2"></i>Bảng điều khiển quản trị
                    </h2>
                    <p class="welcome-text">Xin chào, <b>${sessionScope.adminUser}</b> 👋</p>
                </div>
                <a href="${pageContext.request.contextPath}/admin/logout" class="btn btn-logout text-white">
                    <i class="fa-solid fa-right-from-bracket me-2"></i>Đăng xuất
                </a>
            </div>
        </div>

        <div class="row g-4 mb-5">
            <c:forEach items="${stats}" var="x">
                <div class="col-6 col-lg-3">
                    <div class="card stat-card h-100">
                        <div class="card-body">
                            <div class="stat-label">
                                <i class="fa-solid fa-chart-simple me-1"></i>${L[x.key] != null ? L[x.key] : x.key}
                            </div>
                            <div class="stat-value">${x.value}</div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <h3 class="section-title">
            <i class="fa-solid fa-folder-open me-2"></i>Danh mục quản lý (CRUD)
        </h3>
        
        <div class="row g-4">
            <c:forEach items="${['San','LichSan','KhachHang','NhanVien','DichVu','HoaDon','CTHD']}" var="e">
                <div class="col-md-4">
                    <a class="card card-body manage-link text-decoration-none"
                       href="${pageContext.request.contextPath}/admin/manage?entity=${e}">
                        <div class="d-flex align-items-center">
                            <div class="me-3">
                                <i class="fa-solid fa-folder fa-2x" style="color: var(--primary);"></i>
                            </div>
                            <div>
                                <b>Quản lý ${L[e]}</b>
                                <small class="d-block">Thêm · Sửa · Xóa · Tìm kiếm · Phân trang</small>
                            </div>
                        </div>
                    </a>
                </div>
            </c:forEach>
        </div>

        <h3 class="section-title mt-5">
            <i class="fa-solid fa-file-invoice-dollar me-2"></i>Quản lý Đặt sân & Thanh toán
        </h3>
        
        <div class="row g-4">
            <div class="col-md-6">
                <a class="card card-body manage-link text-decoration-none"
                   href="${pageContext.request.contextPath}/admin/invoice-management">
                    <div class="d-flex align-items-center">
                        <div class="me-3">
                            <i class="fa-solid fa-credit-card fa-2x" style="color: var(--primary);"></i>
                        </div>
                        <div>
                            <b>Quản lý Hóa đơn & Đặt sân</b>
                            <small class="d-block">Xác nhận chuyển khoản · Check thanh toán · Quản lý booking</small>
                        </div>
                    </div>
                </a>
            </div>
        </div>
    </main>
</div>

<%@ include file="/jsp/common/footer.jspf" %>
