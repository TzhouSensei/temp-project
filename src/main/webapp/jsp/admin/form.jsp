<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/jsp/common/header.jspf" %>

<style>
    .admin-form-container {
        background: #ffffff;
        min-height: calc(100vh - 200px);
        padding: 40px 0;
    }
    .form-card {
        border: none;
        border-radius: 16px;
        box-shadow: 0 10px 40px rgba(0,0,0,0.1);
        overflow: hidden;
    }
    .form-header {
        background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        color: white;
        padding: 25px 30px;
    }
    .form-header h2 {
        margin: 0;
        font-weight: 700;
        font-size: 1.5rem;
    }
    .form-body {
        padding: 30px;
        background: #ffffff;
    }
    .form-label {
        font-weight: 600;
        color: var(--primary-dark);
        margin-bottom: 8px;
    }
    .form-control, .form-select {
        border: 2px solid #90CAF9;
        border-radius: 8px;
        padding: 12px 15px;
        transition: all 0.3s ease;
        background: white;
    }
    .form-control:focus, .form-select:focus {
        border-color: var(--primary);
        box-shadow: 0 0 0 3px rgba(13, 71, 161, 0.1);
    }
    .btn-save {
        background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        border: none;
        padding: 12px 40px;
        font-weight: 600;
        border-radius: 8px;
        transition: all 0.3s ease;
    }
    .btn-save:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 20px rgba(13, 71, 161, 0.3);
    }
    .back-link {
        color: var(--primary-dark);
        font-weight: 600;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        margin-bottom: 20px;
        transition: all 0.3s ease;
    }
    .back-link:hover {
        color: var(--primary);
        transform: translateX(-5px);
    }
    .alert-danger {
        border: none;
        border-radius: 8px;
        background: #BBDEFB;
        color: var(--primary-dark);
        font-weight: 500;
    }
</style>

<div class="admin-form-container">
    <main class="container">
        <a href="${pageContext.request.contextPath}/admin/manage?entity=${meta.table}" class="back-link">
            <i class="fa-solid fa-arrow-left me-2"></i> Quay lại danh sách
        </a>
        
        <div class="card form-card">
            <div class="form-header">
                <h2><i class="fa-solid fa-${isNew ? 'plus-circle' : 'edit'} me-2"></i>${isNew ? 'Thêm mới' : 'Cập nhật'} ${L[meta.table]}</h2>
            </div>
            
            <div class="form-body">
                <c:if test="${not empty error}">
                    <div class="alert alert-danger mb-4">
                        <i class="fa-solid fa-exclamation-circle me-2"></i>${error}
                    </div>
                </c:if>
                
                <form method="post" class="row g-4">
                    <input type="hidden" name="entity" value="${meta.table}">
                    <input type="hidden" name="op" value="${isNew ? 'create' : 'update'}">
                    
                    <c:forEach items="${meta.cols}" var="col">
                        <div class="col-md-6">
                            <label class="form-label">
                                <i class="fa-solid fa-tag me-1"></i>${L[col] != null ? L[col] : col}
                            </label>
                            <c:choose>
                                <c:when test="${!isNew && col==meta.pk}">
                                    <input class="form-control bg-light" name="${col}" value="${record[col]}" readonly>
                                </c:when>
                                <c:when test="${col=='trang_thai'}">
                                    <select class="form-select" name="${col}">
                                        <option value="${record[col]}">${empty record[col] ? 'Chọn trạng thái' : record[col]}</option>
                                        <option>CÒN TRỐNG</option>
                                        <option>ĐANG GIỮ CHỖ</option>
                                        <option>ĐÃ ĐẶT</option>
                                        <option>CHƯA THANH TOÁN</option>
                                        <option>ĐÃ THANH TOÁN</option>
                                        <option>ĐÃ HỦY</option>
                                        <option>HOẠT ĐỘNG</option>
                                        <option>BẢO TRÌ</option>
                                    </select>
                                </c:when>
                                <c:when test="${col=='email'}">
                                    <input type="email" class="form-control" name="${col}" value="${record[col]}" placeholder="email@example.com">
                                </c:when>
                                <c:when test="${col=='ngay_dat'}">
                                    <input type="date" class="form-control" name="${col}" value="${record[col]}">
                                </c:when>
                                <c:otherwise>
                                    <input class="form-control" name="${col}" value="${record[col]}" ${isNew ? 'required' : ''} placeholder="Nhập ${L[col] != null ? L[col] : col}">
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:forEach>
                    
                    <div class="col-12 mt-4">
                        <button type="submit" class="btn btn-save text-white">
                            <i class="fa-solid fa-save me-2"></i>Lưu dữ liệu
                        </button>
                        <a href="${pageContext.request.contextPath}/admin/manage?entity=${meta.table}" class="btn btn-outline-secondary ms-2">
                            <i class="fa-solid fa-times me-2"></i>Hủy bỏ
                        </a>
                    </div>
                </form>
            </div>
        </div>
    </main>
</div>

<%@ include file="/jsp/common/footer.jspf" %>
