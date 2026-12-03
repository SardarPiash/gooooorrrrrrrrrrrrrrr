<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Error"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card hero">
    <h1>Something went wrong</h1>
    <p>Sorry, the server had a problem with your request. Please try again.</p>
    <p class="muted">If it keeps happening, tell the librarian. (The details are in the Tomcat log.)</p>
    <a class="btn" href="${ctx}/">Go to home page</a>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
