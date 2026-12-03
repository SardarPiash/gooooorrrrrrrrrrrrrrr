<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Welcome"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card hero">
    <h1>Library Management System</h1>
    <p>Search the catalogue, borrow books and keep track of due dates and fines.</p>

    <c:choose>
        <c:when test="${not empty sessionScope.user}">
            <a class="btn" href="${ctx}/login">Go to my dashboard</a>
        </c:when>
        <c:otherwise>
            <a class="btn" href="${ctx}/login">Login</a>
            <a class="btn btn-success" href="${ctx}/register">Register as a member</a>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
