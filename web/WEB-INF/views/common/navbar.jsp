<%-- Navigation bar. The links depend on the role of the logged-in user. --%>
<nav class="navbar">
    <a class="brand" href="${ctx}/">&#128218; Library</a>

    <div class="nav-links">
        <c:choose>
            <c:when test="${not empty sessionScope.user and sessionScope.user.admin}">
                <a href="${ctx}/admin/dashboard">Dashboard</a>
                <a href="${ctx}/admin/books">Books</a>
                <a href="${ctx}/admin/categories">Categories</a>
                <a href="${ctx}/admin/members">Members</a>
                <a href="${ctx}/admin/borrows">Borrows</a>
                <a href="${ctx}/search">Search</a>
            </c:when>
            <c:when test="${not empty sessionScope.user}">
                <a href="${ctx}/member/dashboard">Dashboard</a>
                <a href="${ctx}/member/my-books">My Books</a>
                <a href="${ctx}/search">Catalogue</a>
            </c:when>
            <c:otherwise>
                <a href="${ctx}/login">Login</a>
                <a href="${ctx}/register">Register</a>
            </c:otherwise>
        </c:choose>
    </div>

    <c:if test="${not empty sessionScope.user}">
        <div class="nav-user">
            <a href="${ctx}/profile">&#128100; <c:out value="${sessionScope.user.fullName}"/></a>
            <span class="badge"><c:out value="${sessionScope.user.role}"/></span>
            <a class="btn btn-small" href="${ctx}/logout">Logout</a>
        </div>
    </c:if>
</nav>
