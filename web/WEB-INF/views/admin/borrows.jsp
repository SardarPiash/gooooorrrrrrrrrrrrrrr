<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Borrows"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="toolbar">
    <h1>Books out right now (${fn:length(borrows)})</h1>
    <a class="btn btn-success" href="${ctx}/admin/borrows?action=issue">+ Issue a book</a>
</div>
<p class="muted">Rows in red are overdue. Fine: ${finePerDay} BDT per late day.</p>

<div class="table-wrap">
<table>
    <tr><th>#</th><th>Member</th><th>Book</th><th>Issued</th><th>Due</th><th>Late days</th><th>Fine so far</th><th>Action</th></tr>
    <c:forEach var="br" items="${borrows}">
        <tr class="${br.overdue ? 'overdue' : ''}">
            <td>${br.id}</td>
            <td><c:out value="${br.userName}"/></td>
            <td><c:out value="${br.bookTitle}"/></td>
            <td>${br.issueDate}</td>
            <td>${br.dueDate}</td>
            <td>${br.lateDays}</td>
            <td>${br.lateDays * finePerDay} BDT</td>
            <td>
                <form class="inline" method="post" action="${ctx}/admin/borrows"
                      onsubmit="return confirm('Mark this book as returned?');">
                    <input type="hidden" name="action" value="return">
                    <input type="hidden" name="id" value="${br.id}">
                    <button type="submit" class="btn btn-small">Return</button>
                </form>
            </td>
        </tr>
    </c:forEach>
    <c:if test="${empty borrows}">
        <tr><td colspan="8" class="muted">No books are out right now.</td></tr>
    </c:if>
</table>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
