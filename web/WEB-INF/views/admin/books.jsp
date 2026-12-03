<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Books"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="toolbar">
    <h1>Books (${fn:length(books)})</h1>
    <a class="btn btn-success" href="${ctx}/admin/books?action=add">+ Add book</a>
</div>

<div class="table-wrap">
<table>
    <tr>
        <th>ID</th><th>Title</th><th>Author</th><th>ISBN</th><th>Category</th>
        <th>Publisher</th><th>Year</th><th>Total</th><th>Available</th><th>Actions</th>
    </tr>
    <c:forEach var="b" items="${books}">
        <tr>
            <td>${b.id}</td>
            <td><c:out value="${b.title}"/></td>
            <td><c:out value="${b.author}"/></td>
            <td><c:out value="${b.isbn}"/></td>
            <td><c:out value="${b.categoryName}"/></td>
            <td><c:out value="${b.publisher}"/></td>
            <td>${b.publishYear}</td>
            <td>${b.totalCopies}</td>
            <td class="${b.availableCopies == 0 ? 'red' : 'green'}">${b.availableCopies}</td>
            <td>
                <a class="btn btn-small" href="${ctx}/admin/books?action=edit&id=${b.id}">Edit</a>
                <form class="inline" method="post" action="${ctx}/admin/books"
                      onsubmit="return confirm('Delete this book?');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="${b.id}">
                    <button type="submit" class="btn btn-small btn-danger">Delete</button>
                </form>
            </td>
        </tr>
    </c:forEach>
    <c:if test="${empty books}">
        <tr><td colspan="10" class="muted">No books yet.</td></tr>
    </c:if>
</table>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
