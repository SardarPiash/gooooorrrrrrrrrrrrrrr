<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Members"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<h1>Members</h1>

<div class="table-wrap">
<table>
    <tr><th>ID</th><th>Name</th><th>E-mail</th><th>Phone</th><th>Books now</th><th>Status</th><th>Action</th></tr>
    <c:forEach var="m" items="${members}">
        <tr>
            <td>${m.id}</td>
            <td><c:out value="${m.fullName}"/></td>
            <td><c:out value="${m.email}"/></td>
            <td><c:out value="${m.phone}"/></td>
            <td>${m.borrowCount}</td>
            <td>
                <c:choose>
                    <c:when test="${m.active}"><span class="green">Active</span></c:when>
                    <c:otherwise><span class="red">Deactivated</span></c:otherwise>
                </c:choose>
            </td>
            <td>
                <form class="inline" method="post" action="${ctx}/admin/members">
                    <input type="hidden" name="id" value="${m.id}">
                    <c:choose>
                        <c:when test="${m.active}">
                            <button type="submit" class="btn btn-small btn-danger">Deactivate</button>
                        </c:when>
                        <c:otherwise>
                            <button type="submit" class="btn btn-small btn-success">Activate</button>
                        </c:otherwise>
                    </c:choose>
                </form>
            </td>
        </tr>
    </c:forEach>
    <c:if test="${empty members}">
        <tr><td colspan="7" class="muted">No members yet.</td></tr>
    </c:if>
</table>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
