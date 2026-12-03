<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Register"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card narrow">
    <h1>Create a member account</h1>
    <form method="post" action="${ctx}/register">
        <label for="fullName">Full name</label>
        <input type="text" id="fullName" name="fullName" value="<c:out value='${fullName}'/>" maxlength="100" required>

        <label for="email">E-mail</label>
        <input type="email" id="email" name="email" value="<c:out value='${email}'/>" maxlength="120" required>

        <label for="phone">Phone</label>
        <input type="text" id="phone" name="phone" value="<c:out value='${phone}'/>" maxlength="20" required>

        <label for="password">Password (at least 6 characters)</label>
        <input type="password" id="password" name="password" required>

        <label for="confirmPassword">Confirm password</label>
        <input type="password" id="confirmPassword" name="confirmPassword" required>

        <button type="submit" class="btn btn-success btn-full">Register</button>
    </form>
    <p class="muted">Already registered? <a href="${ctx}/login">Login here</a></p>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
