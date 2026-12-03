<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="en_US"/>
<c:set var="pageTitle" value="My Dashboard"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<h1>Welcome, <c:out value="${sessionScope.user.fullName}"/></h1>

<div class="stats">
    <div class="stat">
        <div class="number">${borrowedCount} / ${maxBooks}</div>
        <div class="label">Books borrowed now</div>
    </div>
    <div class="stat ${overdueCount > 0 ? 'red' : 'green'}">
        <div class="number">${overdueCount}</div>
        <div class="label">Overdue books</div>
    </div>
    <div class="stat ${totalFine > 0 ? 'red' : 'green'}">
        <div class="number"><fmt:formatNumber value="${totalFine}" pattern="0.00"/></div>
        <div class="label">Total unpaid fine (BDT)</div>
    </div>
</div>

<p class="muted">The fine includes fines from late returns and the fine still growing on overdue books.</p>

<h2>What next?</h2>
<p>
    <a class="btn" href="${ctx}/member/my-books">See my books</a>
    <a class="btn btn-success" href="${ctx}/search">Browse the catalogue</a>
</p>
<p class="muted">To borrow a book, find it in the catalogue and ask the librarian at the desk to issue it.</p>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
