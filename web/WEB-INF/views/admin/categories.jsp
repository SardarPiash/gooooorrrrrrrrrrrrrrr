<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Categories"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<h1>Categories</h1>

<div class="card">
    <form class="search-form" method="post" action="${ctx}/admin/categories">
        <input type="hidden" name="action" value="add">
        <input type="text" name="name" placeholder="New category name" maxlength="60" required>
        <button type="submit" class="btn btn-success">Add category</button>
    </form>
</div>

<div class="table-wrap">
<table>
    <tr><th>ID</th><th>Name</th><th>Books</th><th>Action</th></tr>
    <c:forEach var="cat" items="${categories}">
        <tr>
            <td>${cat.id}</td>
            <td><c:out value="${cat.name}"/></td>
            <td>${cat.bookCount}</td>
            <td>
                <form class="inline" method="post" action="${ctx}/admin/categories"
                      onsubmit="return confirm('Delete this category?');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="${cat.id}">
                    <button type="submit" class="btn btn-small btn-danger">Delete</button>
                </form>
            </td>
        </tr>
    </c:forEach>
</table>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
