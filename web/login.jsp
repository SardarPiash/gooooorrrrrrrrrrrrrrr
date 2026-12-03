<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Login"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card narrow">
    <h1>Login</h1>
    <form method="post" action="${ctx}/login">
        <label for="email">E-mail</label>
        <input type="email" id="email" name="email" value="<c:out value='${email}'/>" required autofocus>

        <label for="password">Password</label>
        <input type="password" id="password" name="password" required>

        <button type="submit" class="btn btn-full">Login</button>
    </form>
    <p class="muted">No account yet? <a href="${ctx}/register">Register here</a></p>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
