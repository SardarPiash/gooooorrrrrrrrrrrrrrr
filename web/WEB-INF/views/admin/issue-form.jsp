<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Issue Book"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card narrow">
    <h1>Issue a book</h1>
    <p class="muted">Loan time: ${loanDays} days. A member can hold at most ${maxBooks} books.</p>

    <form method="post" action="${ctx}/admin/borrows">
        <input type="hidden" name="action" value="issue">

        <label for="userId">Member</label>
        <select id="userId" name="userId" required>
            <option value="">-- choose member --</option>
            <c:forEach var="m" items="${members}">
                <option value="${m.id}"><c:out value="${m.fullName}"/> (<c:out value="${m.email}"/>)</option>
            </c:forEach>
        </select>

        <label for="bookId">Book (only books with free copies)</label>
        <select id="bookId" name="bookId" required>
            <option value="">-- choose book --</option>
            <c:forEach var="b" items="${books}">
                <option value="${b.id}"><c:out value="${b.title}"/> - ${b.availableCopies} left</option>
            </c:forEach>
        </select>

        <button type="submit" class="btn btn-full">Issue book</button>
    </form>
    <p><a href="${ctx}/admin/borrows">&larr; Back to borrows</a></p>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
