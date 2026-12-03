<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Admin Dashboard"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<h1>Admin Dashboard</h1>

<div class="stats">
    <div class="stat">
        <div class="number">${totalTitles}</div>
        <div class="label">Total books (titles)</div>
    </div>
    <div class="stat">
        <div class="number">${totalCopies}</div>
        <div class="label">Total copies</div>
    </div>
    <div class="stat green">
        <div class="number">${availableCopies}</div>
        <div class="label">Available copies</div>
    </div>
    <div class="stat">
        <div class="number">${totalMembers}</div>
        <div class="label">Total members</div>
    </div>
    <div class="stat">
        <div class="number">${issuedCount}</div>
        <div class="label">Currently issued</div>
    </div>
    <div class="stat red">
        <div class="number">${overdueCount}</div>
        <div class="label">Overdue</div>
    </div>
</div>

<h2>Quick actions</h2>
<p>
    <a class="btn" href="${ctx}/admin/borrows?action=issue">Issue a book</a>
    <a class="btn btn-grey" href="${ctx}/admin/borrows">Return a book</a>
    <a class="btn btn-success" href="${ctx}/admin/books?action=add">Add a book</a>
</p>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
