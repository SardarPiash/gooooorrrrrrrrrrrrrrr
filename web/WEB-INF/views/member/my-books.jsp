<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="en_US"/>
<c:set var="pageTitle" value="My Books"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<h1>My Books</h1>

<h2>Borrowed now</h2>
<div class="table-wrap">
<table>
    <tr><th>Book</th><th>Issued</th><th>Due</th><th>Status</th><th>Fine so far</th></tr>
    <c:forEach var="br" items="${current}">
        <tr class="${br.overdue ? 'overdue' : ''}">
            <td><c:out value="${br.bookTitle}"/></td>
            <td>${br.issueDate}</td>
            <td>${br.dueDate}</td>
            <td>
                <c:choose>
                    <c:when test="${br.overdue}">Overdue by ${br.lateDays} day(s)</c:when>
                    <c:otherwise><span class="green">On time</span></c:otherwise>
                </c:choose>
            </td>
            <td>${br.lateDays * finePerDay} BDT</td>
        </tr>
    </c:forEach>
    <c:if test="${empty current}">
        <tr><td colspan="5" class="muted">You have no books right now.</td></tr>
    </c:if>
</table>
</div>

<h2>History</h2>
<div class="table-wrap">
<table>
    <tr><th>Book</th><th>Issued</th><th>Due</th><th>Returned</th><th>Fine</th></tr>
    <c:forEach var="br" items="${history}">
        <tr>
            <td><c:out value="${br.bookTitle}"/></td>
            <td>${br.issueDate}</td>
            <td>${br.dueDate}</td>
            <td>${br.returnDate}</td>
            <td class="${br.fine > 0 ? 'red' : ''}"><fmt:formatNumber value="${br.fine}" pattern="0.00"/> BDT</td>
        </tr>
    </c:forEach>
    <c:if test="${empty history}">
        <tr><td colspan="5" class="muted">No returned books yet.</td></tr>
    </c:if>
</table>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
