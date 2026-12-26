<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <meta charset="utf-8">
    <title>恋家短租 - 登录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login_reg.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.bundle.css">
</head>
<body>
<div class="page-wrap">
    <div class="page-main">
        <div class="uoko-nav">
            <div class="container clearfix">
                <div class="uoko-navbar-left">
                    <a href="${pageContext.request.contextPath}/main/toIndex" class="site-logo"><img
                            src="${pageContext.request.contextPath}/img/logo.png" width="218" height="36"></a>
                </div>
                <div class="uoko-navbar-right login-box">
                    <a href="${pageContext.request.contextPath}/main/toShowReg" target="_blank">注册</a>
                </div>
            </div>
        </div>

        <div class="login-wrap" style="max-width:400px;margin:80px auto;padding:30px;background:#fff;border-radius:8px;box-shadow:0 2px 10px rgba(0,0,0,0.1);">
            <h2 style="text-align:center;color:#0fa39f;margin-bottom:30px;">用户登录</h2>
            <form id="loginForm" action="${pageContext.request.contextPath}/user/login" method="post">
                <div style="margin-bottom:20px;">
                    <label style="display:block;margin-bottom:5px;color:#666;">用户名</label>
                    <input type="text" name="username" id="username" placeholder="请输入用户名"
                           style="width:100%;padding:10px;border:1px solid #ddd;border-radius:4px;box-sizing:border-box;">
                </div>
                <div style="margin-bottom:20px;">
                    <label style="display:block;margin-bottom:5px;color:#666;">密码</label>
                    <input type="password" name="password" id="password" placeholder="请输入密码"
                           style="width:100%;padding:10px;border:1px solid #ddd;border-radius:4px;box-sizing:border-box;">
                </div>
                <div style="margin-bottom:20px;">
                    <button type="submit" style="width:100%;padding:12px;background:#0fa39f;color:#fff;border:none;border-radius:4px;cursor:pointer;font-size:16px;">登录</button>
                </div>
                <div id="loginMsg" style="text-align:center;color:#e74c3c;"></div>
            </form>
            <p style="text-align:center;margin-top:15px;">
                还没有账号？<a href="${pageContext.request.contextPath}/main/toShowReg" style="color:#0fa39f;">立即注册</a>
            </p>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/jquery-1.12.3.min.js"></script>
<script>
    $(function(){
        $('#loginForm').on('submit', function(e){
            e.preventDefault();
            var username = $('#username').val();
            var password = $('#password').val();
            if(!username || !password){
                $('#loginMsg').text('请填写用户名和密码');
                return;
            }
            $.ajax({
                url: '${pageContext.request.contextPath}/user/login',
                type: 'POST',
                data: {username: username, password: password},
                dataType: 'json',
                success: function(res){
                    if(res.state == 1){
                        $('#loginMsg').css('color','#0fa39f').text(res.message);
                        window.location.href = '${pageContext.request.contextPath}/main/toIndex';
                    } else {
                        $('#loginMsg').text(res.message);
                    }
                },
                error: function(){
                    $('#loginMsg').text('登录请求失败，请稍后重试');
                }
            });
        });
    });
</script>
</body>
</html>