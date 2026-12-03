<%-- Top of every page: <head>, navbar and flash messages.
     Before including this file a page may set:  <c:set var="pageTitle" value="..."/> --%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${empty pageTitle ? 'Library' : pageTitle}"/> - Library Management System</title>
    <link rel="stylesheet" href="${ctx}/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/views/common/navbar.jsp" %>
<main class="container">

    <%-- flash messages saved in the session by a servlet (shown once, then removed) --%>
    <c:if test="${not empty sessionScope.success}">
        <div class="alert alert-success"><c:out value="${sessionScope.success}"/></div>
        <c:remove var="success" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.error}">
        <div class="alert alert-error"><c:out value="${sessionScope.error}"/></div>
        <c:remove var="error" scope="session"/>
    </c:if>

    <%-- form errors put in the request (when a servlet forwards back to a form) --%>
    <c:if test="${not empty requestScope.error}">
        <div class="alert alert-error"><c:out value="${requestScope.error}"/></div>
    </c:if>
