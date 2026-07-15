<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/jsp/common/header.jspf" %>

<style>
    .admin-list-container {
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
    .back-link {
        color: var(--primary-dark);
        font-weight: 600;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        transition: all 0.3s ease;
    }
    .back-link:hover {
        color: var(--primary);
        transform: translateX(-5px);
    }
    .page-title {
        color: var(--primary-dark);
        font-weight: 700;
        margin: 10px 0 0 0;
    }
    .btn-add {
        background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        border: none;
        padding: 10px 25px;
        font-weight: 600;
        border-radius: 8px;
        transition: all 0.3s ease;
    }
    .btn-add:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 20px rgba(13, 71, 161, 0.3);
    }
    .admin-tabs {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
        margin-bottom: 20px;
    }
    .admin-tabs a {
        padding: 8px 16px;
        border-radius: 20px;
        text-decoration: none;
        background: #e3f2fd;
        color: var(--primary-dark);
        font-weight: 500;
        font-size: 0.9rem;
        transition: all 0.3s ease;
        border: 2px solid transparent;
    }
    .admin-tabs a:hover, .admin-tabs a.active {
        background: var(--primary);
        color: white;
    }
    .search-form {
        background: #e3f2fd;
        border-radius: 12px;
        padding: 20px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.06);
        margin-bottom: 25px;
    }
    .form-control, .form-select {
        border: 2px solid #90CAF9;
        border-radius: 8px;
        padding: 10px 15px;
        background: white;
    }
    .form-control:focus, .form-select:focus {
        border-color: var(--primary);
        box-shadow: 0 0 0 3px rgba(13, 71, 161, 0.1);
    }
    .btn-search {
        background: var(--primary);
        border: none;
        font-weight: 600;
        border-radius: 8px;
        color: white;
    }
    .data-table-container {
        background: #ffffff;
        border-radius: 12px;
        overflow: hidden;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
    }
    .table thead {
        background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        color: white;
    }
    .table thead th {
        border: none;
        font-weight: 600;
        padding: 15px;
        color: white;
    }
    .table thead th a {
        color: white;
        text-decoration: none;
    }
    .table thead th a:hover {
        text-decoration: underline;
    }
    .table tbody tr {
        transition: all 0.3s ease;
    }
    .table tbody tr:hover {
        background-color: #BBDEFB;
    }
    .table td {
        padding: 12px 15px;
        vertical-align: middle;
    }
    .btn-edit {
        background: var(--primary);
        border: none;
        color: white;
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 0.85rem;
        transition: all 0.3s ease;
    }
    .btn-edit:hover {
        background: var(--primary-dark);
    }
    .btn-delete {
        background: #ef5350;
        border: none;
        color: white;
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 0.85rem;
        transition: all 0.3s ease;
    }
    .btn-delete:hover {
        background: #c62828;
    }
    .pagination-container {
        display: flex;
        justify-content: center;
        gap: 8px;
        margin-top: 25px;
    }
    .pagination-container a {
        padding: 8px 16px;
        border-radius: 8px;
        text-decoration: none;
        background: #BBDEFB;
        color: var(--primary-dark);
        font-weight: 600;
        transition: all 0.3s ease;
        border: 2px solid #90CAF9;
    }
    .pagination-container a:hover {
        background: var(--primary);
        color: white;
        border-color: var(--primary);
    }
    .pagination-container a.active {
        background: var(--primary);
        color: white;
        border-color: var(--primary);
    }
</style>

<div class="admin-list-container">
    <main class="container">
        <div class="page-header">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <a href="${pageContext.request.contextPath}/admin" class="back-link">
                        <i class="fa-solid fa-arrow-left me-2"></i> Bảng điều khiển
                    </a>
                    <h2 class="page-title">
                        <i class="fa-solid fa-table-list me-2"></i>Quản lý ${L[meta.table]}
                    </h2>
                </div>
                <a class="btn btn-add text-white" href="${pageContext.request.contextPath}/admin/manage?entity=${meta.table}&action=form">
                    <i class="fa-solid fa-plus-circle me-2"></i>Thêm mới
                </a>
            </div>
        </div>

        <div class="admin-tabs">
            <a href="?entity=San" ${meta.table == 'San' ? 'class="active"' : ''}>Sân</a>
            <a href="?entity=LichSan" ${meta.table == 'LichSan' ? 'class="active"' : ''}>Lịch sân</a>
            <a href="?entity=KhachHang" ${meta.table == 'KhachHang' ? 'class="active"' : ''}>Khách hàng</a>
            <a href="?entity=NhanVien" ${meta.table == 'NhanVien' ? 'class="active"' : ''}>Nhân viên</a>
            <a href="?entity=DichVu" ${meta.table == 'DichVu' ? 'class="active"' : ''}>Dịch vụ</a>
            <a href="?entity=HoaDon" ${meta.table == 'HoaDon' ? 'class="active"' : ''}>Hóa đơn</a>
            <a href="?entity=CTHD" ${meta.table == 'CTHD' ? 'class="active"' : ''}>CT hóa đơn</a>
        </div>

        <form class="search-form row g-3">
            <input type="hidden" name="entity" value="${meta.table}">
            <div class="col-md-6">
                <input class="form-control" name="search" value="${param.search}" placeholder="🔍 Tìm kiếm mọi trường...">
            </div>
            <c:if test="${hasStatus}">
                <div class="col-md-3">
                    <select class="form-select" name="status">
                        <option value="">Tất cả trạng thái</option>
                        <option>CÒN TRỐNG</option>
                        <option>ĐANG GIỮ CHỖ</option>
                        <option>ĐÃ ĐẶT</option>
                        <option>CHƯA THANH TOÁN</option>
                        <option>ĐÃ THANH TOÁN</option>
                        <option>ĐÃ HỦY</option>
                    </select>
                </div>
            </c:if>
            <div class="col-md-3">
                <button class="btn btn-search w-100">Tìm kiếm</button>
            </div>
        </form>

        <div class="data-table-container">
            <div class="table-responsive">
                <table class="table table-hover mb-0">
                    <thead>
                        <tr>
                            <c:forEach items="${meta.cols}" var="col">
                                <th>
                                    <a class="text-white text-decoration-none" href="?entity=${meta.table}&sort=${col}&dir=${param.dir=='asc'?'desc':'asc'}">
                                        ${L[col] != null ? L[col] : col} <i class="fa-solid fa-sort ms-1"></i>
                                    </a>
                                </th>
                            </c:forEach>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${rows}" var="row">
                            <tr>
                                <c:forEach items="${meta.cols}" var="col">
                                    <td>${row[col]}</td>
                                </c:forEach>
                                <td class="text-nowrap">
                                    <a class="btn btn-edit" href="?entity=${meta.table}&action=form&id=${row[meta.pk]}">
                                        <i class="fa-solid fa-edit me-1"></i>Sửa
                                    </a>
                                    <form method="post" class="d-inline" action="?entity=${meta.table}" onsubmit="return confirm('Bạn có chắc chắn muốn xóa bản ghi này?')">
                                        <input type="hidden" name="op" value="delete">
                                        <input type="hidden" name="${meta.pk}" value="${row[meta.pk]}">
                                        <button class="btn btn-delete" type="submit">
                                            <i class="fa-solid fa-trash me-1"></i>Xóa
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty rows}">
                            <tr>
                                <td colspan="20" class="text-center py-5 text-muted">
                                    <i class="fa-solid fa-inbox fa-3x mb-3"></i>
                                    <p class="mb-0">Chưa có dữ liệu</p>
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <nav class="pagination-container">
            <c:forEach begin="1" end="${totalPages}" var="n">
                <a class="${n==page?'active':''}" href="?entity=${meta.table}&page=${n}&search=${param.search}">${n}</a>
            </c:forEach>
        </nav>
    </main>
</div>

<%@ include file="/jsp/common/footer.jspf" %>