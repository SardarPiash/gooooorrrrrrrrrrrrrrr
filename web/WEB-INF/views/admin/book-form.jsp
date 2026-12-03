<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%-- One form for both "add" (book.id = 0) and "edit" (book.id > 0) --%>
<c:set var="isEdit" value="${book.id > 0}"/>
<c:set var="pageTitle" value="${isEdit ? 'Edit Book' : 'Add Book'}"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="card" style="max-width: 720px; margin: 0 auto;">
    <h1>${isEdit ? 'Edit Book' : 'Add Book'}</h1>

    <form method="post" action="${ctx}/admin/books">
        <input type="hidden" name="action" value="save">
        <input type="hidden" name="id" value="${book.id}">

        <label for="title">Title *</label>
        <input type="text" id="title" name="title" maxlength="200" required value="${fn:escapeXml(book.title)}">

        <div class="form-row">
            <div>
                <label for="author">Author *</label>
                <input type="text" id="author" name="author" maxlength="150" required value="${fn:escapeXml(book.author)}">
            </div>
            <div>
                <label for="isbn">ISBN *</label>
                <input type="text" id="isbn" name="isbn" maxlength="20" required value="${fn:escapeXml(book.isbn)}">
            </div>
        </div>

        <div class="form-row">
            <div>
                <label for="categoryId">Category *</label>
                <select id="categoryId" name="categoryId" required>
                    <option value="">-- choose --</option>
                    <c:forEach var="cat" items="${categories}">
                        <option value="${cat.id}" ${cat.id == book.categoryId ? 'selected' : ''}>
                            <c:out value="${cat.name}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div>
                <label for="publisher">Publisher</label>
                <input type="text" id="publisher" name="publisher" maxlength="120" value="${fn:escapeXml(book.publisher)}">
            </div>
        </div>

        <div class="form-row">
            <div>
                <label for="publishYear">Publish year *</label>
                <input type="number" id="publishYear" name="publishYear" required
                       value="${book.publishYear > 0 ? book.publishYear : ''}">
            </div>
            <div>
                <label for="totalCopies">Total copies *</label>
                <input type="number" id="totalCopies" name="totalCopies" min="1" required
                       value="${book.totalCopies > 0 ? book.totalCopies : 1}">
            </div>
        </div>

        <c:if test="${isEdit}">
            <p class="muted">Available copies are worked out automatically (total minus borrowed).</p>
        </c:if>

        <button type="submit" class="btn btn-full">${isEdit ? 'Save changes' : 'Add book'}</button>
    </form>
    <p><a href="${ctx}/admin/books">&larr; Back to books</a></p>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
