<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Page not found"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card hero">
    <h1>404 - Page not found</h1>
    <p>The page you are looking for does not exist.</p>
    <a class="btn" href="${ctx}/">Go to home page</a>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
