<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Search Books"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<h1>Search the catalogue</h1>

<form class="search-form" method="get" action="${ctx}/search">
    <input type="text" name="q" placeholder="Title, author or ISBN" value="${fn:escapeXml(q)}">
    <select name="categoryId">
        <option value="0">All categories</option>
        <c:forEach var="cat" items="${categories}">
            <option value="${cat.id}" ${cat.id == categoryId ? 'selected' : ''}><c:out value="${cat.name}"/></option>
        </c:forEach>
    </select>
    <button type="submit" class="btn">Search</button>
</form>

<p class="muted">${fn:length(books)} book(s) found.</p>

<div class="table-wrap">
<table>
    <tr><th>Title</th><th>Author</th><th>ISBN</th><th>Category</th><th>Year</th><th>Availability</th></tr>
    <c:forEach var="b" items="${books}">
        <tr>
            <td><c:out value="${b.title}"/></td>
            <td><c:out value="${b.author}"/></td>
            <td><c:out value="${b.isbn}"/></td>
            <td><c:out value="${b.categoryName}"/></td>
            <td>${b.publishYear}</td>
            <td>
                <c:choose>
                    <c:when test="${b.availableCopies > 0}">
                        <span class="green">${b.availableCopies} of ${b.totalCopies} available</span>
                    </c:when>
                    <c:otherwise><span class="red">All copies borrowed</span></c:otherwise>
                </c:choose>
            </td>
        </tr>
    </c:forEach>
    <c:if test="${empty books}">
        <tr><td colspan="6" class="muted">No books match your search.</td></tr>
    </c:if>
</table>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
