<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <meta charset="utf-8">
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=Edge">
    <title>关于恋家 - 恋家月租房，非中介！</title>
    <meta name="keywords" content="恋家,月租房,非中介"/>
    <meta name="description" content="恋家月租房，非中介，提供真实房源"/>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/favicon.png" type="image/x-icon">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.bundle.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/about_migrate.css">
</head>
<body>
<div class="page-wrap">
    <div class="page-main" id="page-main">
        <jsp:include page="header.jsp"></jsp:include>

        <div class="body_back_f back_box">
            <div class="container container-backtop">
                <div class="breadcrumb mt30">
                    <a href="${pageContext.request.contextPath}/main/toIndex">首页</a>><span>关于恋家</span>
                </div>
                <div class="about-content">
                    <h2>关于恋家</h2>
                    <p>恋家是一个专注于月租房的租房平台，我们不是中介，我们提供真实的房源信息。</p>
                    <p>我们的使命是让每一位租客都能找到满意的家。</p>
                    <div class="about-section">
                        <h3>我们的理念</h3>
                        <p>真实房源，透明价格，优质服务。</p>
                    </div>
                    <div class="about-section">
                        <h3>联系我们</h3>
                        <p>如有任何问题，请通过<a href="${pageContext.request.contextPath}/main/toShowPushMessage">留言建议</a>联系我们。</p>
                    </div>
                </div>
            </div>
        </div>

        <jsp:include page="footer.jsp"></jsp:include>
    </div>
</div>
</body>
</html>