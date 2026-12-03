<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="My Profile"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card narrow">
    <h1>My Profile</h1>
    <table>
        <tr><th>Name</th><td><c:out value="${sessionScope.user.fullName}"/></td></tr>
        <tr><th>E-mail</th><td><c:out value="${sessionScope.user.email}"/></td></tr>
        <tr><th>Phone</th><td><c:out value="${sessionScope.user.phone}"/></td></tr>
        <tr><th>Role</th><td><c:out value="${sessionScope.user.role}"/></td></tr>
    </table>
</div>

<div class="card narrow">
    <h1>Change password</h1>
    <form method="post" action="${ctx}/profile">
        <label for="oldPassword">Old password</label>
        <input type="password" id="oldPassword" name="oldPassword" required>

        <label for="newPassword">New password (at least 6 characters)</label>
        <input type="password" id="newPassword" name="newPassword" required>

        <label for="confirmPassword">Confirm new password</label>
        <input type="password" id="confirmPassword" name="confirmPassword" required>

        <button type="submit" class="btn btn-full">Change password</button>
    </form>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
