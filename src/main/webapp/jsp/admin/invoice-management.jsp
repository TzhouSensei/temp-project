<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/jsp/common/header.jspf" %>

<style>
    .invoice-management-container {
        background: #ffffff;
        min-height: calc(100vh - 200px);
        padding: 40px 0;
    }
    .page-header {
        background: #f5f5f5;
        border-radius: 12px;
        padding: 25px 30px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
        margin-bottom: 25px;
    }
    .page-title {
        color: var(--primary-dark);
        font-weight: 700;
        margin: 0;
    }
    .filter-section {
        background: #e3f2fd;
        border-radius: 12px;
        padding: 20px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.06);
        margin-bottom: 25px;
    }
    .invoice-table-container {
        background: #ffffff;
        border-radius: 12px;
        overflow: hidden;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
    }
    .invoice-table {
        width: 100%;
        border-collapse: collapse;
    }
    .invoice-table thead {
        background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        color: white;
    }
    .invoice-table th {
        padding: 15px;
        font-weight: 600;
        border: none;
    }
    .invoice-table td {
        padding: 12px 15px;
        border-bottom: 1px solid #eceff1;
    }
    .invoice-table tbody tr:hover {
        background-color: #f5f5f5;
    }
    .status-badge {
        padding: 6px 12px;
        border-radius: 20px;
        font-size: 0.85rem;
        font-weight: 600;
    }
    .status-pending { background: #fff3cd; color: #856404; }
    .status-processing { background: #cce5ff; color: #004085; }
    .status-paid { background: #d4edda; color: #155724; }
    .status-cancelled { background: #f8d7da; color: #721c24; }
    .btn-action {
        background: var(--primary);
        border: none;
        color: white;
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 0.85rem;
        transition: all 0.3s ease;
    }
    .btn-action:hover { background: var(--primary-dark); }
    .form-control, .form-select {
        border: 2px solid #90CAF9;
        border-radius: 8px;
        padding: 10px 15px;
        background: white;
    }
    .btn-filter {
        background: var(--primary);
        border: none;
        color: white;
        padding: 10px 20px;
        border-radius: 8px;
        font-weight: 600;
    }
</style>

<div class="invoice-management-container">
    <main class="container">
        <div class="page-header">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">
                <div>
                    <a href="${pageContext.request.contextPath}/admin" class="text-decoration-none" style="color: var(--primary-dark); font-weight: 600;">
                        <i class="fa-solid fa-arrow-left me-2"></i> Bảng điều khiển
                    </a>
                    <h2 class="page-title mt-2">
                        <i class="fa-solid fa-file-invoice-dollar me-2"></i>Quản lý Hóa đơn & Đặt sân
                    </h2>
                </div>
            </div>
        </div>

        <div class="filter-section">
            <form class="row g-3" method="GET">
                <div class="col-md-4">
                    <input type="text" class="form-control" name="search" placeholder="Tìm kiếm mã HĐ, tên KH..." value="${param.search}">
                </div>
                <div class="col-md-4">
                    <select class="form-select" name="status">
                        <option value="">Tất cả trạng thái</option>
                        <option value="CHƯA THANH TOÁN" ${param.status == 'CHƯA THANH TOÁN' ? 'selected' : ''}>Chưa thanh toán</option>
                        <option value="ĐANG XỬ LÝ" ${param.status == 'ĐANG XỬ LÝ' ? 'selected' : ''}>Đang xử lý</option>
                        <option value="ĐÃ THANH TOÁN" ${param.status == 'ĐÃ THANH TOÁN' ? 'selected' : ''}>Đã thanh toán</option>
                        <option value="ĐÃ HỦY" ${param.status == 'ĐÃ HỦY' ? 'selected' : ''}>Đã hủy</option>
                    </select>
                </div>
                <div class="col-md-4">
                    <button type="submit" class="btn btn-filter w-100">
                        <i class="fa-solid fa-search me-2"></i>Lọc
                    </button>
                </div>
            </form>
        </div>

        <div class="invoice-table-container">
            <div class="table-responsive">
                <table class="invoice-table">
                    <thead>
                        <tr>
                            <th>Mã HĐ</th>
                            <th>Khách hàng</th>
                            <th>Số điện thoại</th>
                            <th>Sân</th>
                            <th>Ngày đặt</th>
                            <th>Ca</th>
                            <th>Khung giờ</th>
                            <th>Tổng tiền</th>
                            <th>Tiền cọc</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${rows}" var="row">
                            <tr>
                                <td><strong>${row.ma_hd}</strong></td>
                                <td>${row.ho_ten}</td>
                                <td>${row.sdt}</td>
                                <td>${row.ten_san}</td>
                                <td>${row.ngay_dat}</td>
                                <td>${row.so_ca}</td>
                                <td><fmt:formatDate value="${row.gio_bat_dau}" pattern="HH:mm"/> - <fmt:formatDate value="${row.gio_ket_thuc}" pattern="HH:mm"/></td>
                                <td><fmt:formatNumber value="${row.tong_tien}" type="number" groupingUsed="true"/> VNĐ</td>
                                <td><fmt:formatNumber value="${row.tien_coc}" type="number" groupingUsed="true"/> VNĐ</td>
                                <td><span class="status-badge ${row.trang_thai == 'CHƯA THANH TOÁN' ? 'status-pending' : row.trang_thai == 'ĐANG XỬ LÝ' ? 'status-processing' : row.trang_thai == 'ĐÃ THANH TOÁN' ? 'status-paid' : 'status-cancelled'}">${row.trang_thai}</span></td>
                                <td>
                                    <c:if test="${row.trang_thai == 'CHƯA THANH TOÁN' || row.trang_thai == 'ĐANG XỬ LÝ'}">
                                        <form method="post" class="d-inline" action="?entity=HoaDon">
                                            <input type="hidden" name="op" value="setProcessing">
                                            <input type="hidden" name="id" value="${row.ma_hd}">
                                            <button class="btn btn-action" type="submit" title="Đánh dấu đã chuyển">
                                                <i class="fa-solid fa-check"></i>
                                            </button>
                                        </form>
                                    </c:if>
                                    <c:if test="${row.trang_thai == 'ĐANG XỬ LÝ'}">
                                        <form method="post" class="d-inline" action="?entity=HoaDon">
                                            <input type="hidden" name="op" value="pay">
                                            <input type="hidden" name="id" value="${row.ma_hd}">
                                            <button class="btn btn-action" type="submit" title="Xác nhận thanh toán">
                                                <i class="fa-solid fa-circle-check"></i>
                                            </button>
                                        </form>
                                    </c:if>
                                    <c:if test="${row.trang_thai != 'ĐÃ HỦY' && row.trang_thai != 'ĐÃ THANH TOÁN'}">
                                        <form method="post" class="d-inline" action="?entity=HoaDon" onsubmit="return confirm('Xác nhận hủy sân?')">
                                            <input type="hidden" name="op" value="cancel">
                                            <input type="hidden" name="id" value="${row.ma_hd}">
                                            <button class="btn btn-action" type="submit" style="background:#dc3545;" title="Hủy sân">
                                                <i class="fa-solid fa-trash"></i>
                                            </button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty rows}">
                            <tr>
                                <td colspan="11" class="text-center py-5">
                                    <i class="fa-solid fa-inbox fa-3x mb-3 text-muted"></i>
                                    <p class="text-muted">Chưa có hóa đơn nào</p>
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <nav class="pagination-container" style="margin-top: 25px;">
            <c:forEach begin="1" end="${totalPages}" var="n">
                <a class="${n==page?'active':''}" href="?entity=HoaDon&page=${n}&search=${param.search}&status=${param.status}">${n}</a>
            </c:forEach>
        </nav>
    </main>
</div>

<%@ include file="/jsp/common/footer.jspf" %>