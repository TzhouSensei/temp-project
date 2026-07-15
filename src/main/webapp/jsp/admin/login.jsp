<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/jsp/common/header.jspf" %>

<style>
    .admin-login-container {
        background: #0D47A1;
        min-height: calc(100vh - 200px);
        padding: 60px 0;
    }
    .login-card {
        border: none;
        border-radius: 16px;
        box-shadow: 0 10px 40px rgba(255,255,255,0.2);
        overflow: hidden;
        background: #0D47A1;
        color: white;
    }
    .login-header {
        background: linear-gradient(135deg, var(--primary-dark) 0%, #000051 100%);
        color: white;
        padding: 30px;
        text-align: center;
    }
    .login-header i {
        font-size: 3rem;
        margin-bottom: 15px;
    }
    .login-header h2 {
        font-weight: 700;
        margin: 0;
    }
    .login-header p {
        margin: 10px 0 0 0;
        opacity: 0.9;
    }
    .login-body {
        padding: 40px 30px;
        background: #0D47A1;
        color: white;
    }
    .form-label {
        font-weight: 600;
        color: white;
        margin-bottom: 8px;
    }
    .form-control {
        border: 2px solid #01579B;
        border-radius: 8px;
        padding: 12px 15px;
        transition: all 0.3s ease;
        background: #01579B;
        color: white;
    }
    .form-control:focus {
        border-color: #42A5F5;
        box-shadow: 0 0 0 3px rgba(66, 165, 245, 0.3);
    }
    .btn-login {
        background: linear-gradient(135deg, var(--primary-dark) 0%, #000051 100%);
        border: none;
        padding: 12px 20px;
        font-weight: 600;
        border-radius: 8px;
        transition: all 0.3s ease;
    }
    .btn-login:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 20px rgba(255,255,255,0.3);
    }
    .btn-auto-login {
        border: 2px solid #42A5F5;
        color: #42A5F5;
        padding: 12px 20px;
        font-weight: 600;
        border-radius: 8px;
        transition: all 0.3s ease;
    }
    .btn-auto-login:hover {
        background: #42A5F5;
        color: #0D47A1;
    }
    .alert-danger {
        border: none;
        border-radius: 8px;
        background: #01579B;
        color: #FFEB3B;
        font-weight: 500;
    }
    .back-link {
        color: #42A5F5;
        font-weight: 600;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        transition: all 0.3s ease;
    }
    .back-link:hover {
        color: #90CAF9;
        transform: translateX(-5px);
    }
</style>

<div class="admin-login-container">
    <main class="container">
        <div class="row justify-content-center">
            <div class="col-md-5">
                <div class="card login-card">
                    <div class="login-header">
                        <i class="fa-solid fa-user-shield"></i>
                        <h2>Đăng nhập Quản trị</h2>
                        <p>Sân Bóng Hoa Sen — Hệ thống quản lý</p>
                    </div>
                    
                    <div class="login-body">
                        <c:if test="${not empty error}">
                            <div class="alert alert-danger mb-4">
                                <i class="fa-solid fa-exclamation-circle me-2"></i>${error}
                            </div>
                        </c:if>
                        
                        <form method="post">
                            <div class="mb-3">
                                <label class="form-label">
                                    <i class="fa-solid fa-phone me-1"></i>Số điện thoại
                                </label>
                                <input type="tel" class="form-control form-control-lg" name="sdt"
                                       value="${empty sdt ? '0365365113' : sdt}" placeholder="0365365113" required>
                            </div>
                            
                            <div class="mb-4">
                                <label class="form-label">
                                    <i class="fa-solid fa-lock me-1"></i>Mật khẩu
                                </label>
                                <input type="password" class="form-control form-control-lg" name="password"
                                       value="1" placeholder="Mật khẩu" required>
                            </div>
                            
                            <button type="submit" class="btn btn-login btn-lg w-100 mb-3">
                                <i class="fa-solid fa-sign-in-alt me-2"></i>Đăng nhập
                            </button>
                            
                            <button type="button" id="manualLogin" class="btn btn-auto-login w-100">
                                <i class="fa-solid fa-bolt me-2"></i>Tự động đăng nhập
                            </button>
                        </form>
                        
                        <p class="text-center mt-4 mb-0 small text-muted">
                            <i class="fa-solid fa-info-circle me-1"></i>
                            Tự động đăng nhập với: <code>0365365113</code> / <code>1</code>
                        </p>
                        
                        <div class="text-center mt-4">
                            <a href="${pageContext.request.contextPath}/home" class="back-link">
                                <i class="fa-solid fa-arrow-left me-2"></i>Về trang chủ
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<script>
    document.getElementById('manualLogin').addEventListener('click', function () {
        document.querySelector('form').submit();
    });
    // Tắt autologin mặc định để tránh lỗi
    // if (new URLSearchParams(window.location.search).get('autologin') !== 'false') {
    //     document.querySelector('form').submit();
    // }
</script>

<%@ include file="/jsp/common/footer.jspf" %>
