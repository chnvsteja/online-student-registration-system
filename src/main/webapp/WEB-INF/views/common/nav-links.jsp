<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Role-aware menu. The role shown here only changes which links are displayed;
     every URL is still authorised on the server by SecurityInterceptor. --%>
<c:set var="u" value="${sessionScope.sessionUser}"/>
<nav class="portal-nav" aria-label="Main navigation">
<ul class="nav flex-column">
<c:choose>
    <c:when test="${u.role == 'ADMIN'}">
        <li class="sidebar-heading">Administration</li>
        <li><a class="nav-link ${active == 'dashboard' ? 'active' : ''}" href="${ctx}/admin/dashboard"><i class="fa-solid fa-gauge-high"></i>Dashboard</a></li>
        <li><a class="nav-link ${active == 'students' ? 'active' : ''}" href="${ctx}/admin/students"><i class="fa-solid fa-user-graduate"></i>Students</a></li>
        <li><a class="nav-link ${active == 'departments' ? 'active' : ''}" href="${ctx}/admin/departments"><i class="fa-solid fa-building-columns"></i>Departments</a></li>
        <li><a class="nav-link ${active == 'courses' ? 'active' : ''}" href="${ctx}/admin/courses"><i class="fa-solid fa-book-open"></i>Courses</a></li>
        <li><a class="nav-link ${active == 'enrollments' ? 'active' : ''}" href="${ctx}/admin/enrollments"><i class="fa-solid fa-clipboard-check"></i>Enrollments</a></li>
        <li><a class="nav-link ${active == 'announcements' ? 'active' : ''}" href="${ctx}/admin/announcements"><i class="fa-solid fa-bullhorn"></i>Announcements</a></li>
        <li class="nav-divider"></li>
        <li><a class="nav-link ${active == 'password' ? 'active' : ''}" href="${ctx}/admin/password"><i class="fa-solid fa-key"></i>Change Password</a></li>
    </c:when>
    <c:when test="${u.role == 'STUDENT'}">
        <li class="sidebar-heading">Student Portal</li>
        <li><a class="nav-link ${active == 'dashboard' ? 'active' : ''}" href="${ctx}/student/dashboard"><i class="fa-solid fa-house"></i>Dashboard</a></li>
        <li><a class="nav-link ${active == 'profile' ? 'active' : ''}" href="${ctx}/student/profile"><i class="fa-solid fa-id-card"></i>My Profile</a></li>
        <li><a class="nav-link ${active == 'courses' ? 'active' : ''}" href="${ctx}/student/courses"><i class="fa-solid fa-book-open"></i>Browse Courses</a></li>
        <li><a class="nav-link ${active == 'enrollments' ? 'active' : ''}" href="${ctx}/student/enrollments"><i class="fa-solid fa-list-check"></i>My Enrollments</a></li>
        <li><a class="nav-link ${active == 'history' ? 'active' : ''}" href="${ctx}/student/history"><i class="fa-solid fa-clock-rotate-left"></i>Registration History</a></li>
        <li><a class="nav-link ${active == 'announcements' ? 'active' : ''}" href="${ctx}/student/announcements"><i class="fa-solid fa-bullhorn"></i>Announcements</a></li>
        <li class="nav-divider"></li>
        <li><a class="nav-link" href="${ctx}/help"><i class="fa-solid fa-circle-question"></i>Help &amp; Contact</a></li>
    </c:when>
    <c:otherwise>
        <li class="sidebar-heading">Menu</li>
        <li><a class="nav-link ${active == 'home' ? 'active' : ''}" href="${ctx}/"><i class="fa-solid fa-house"></i>Home</a></li>
        <li><a class="nav-link ${active == 'courses' ? 'active' : ''}" href="${ctx}/courses"><i class="fa-solid fa-book-open"></i>Available Courses</a></li>
        <li><a class="nav-link ${active == 'register' ? 'active' : ''}" href="${ctx}/register"><i class="fa-solid fa-user-plus"></i>Student Registration</a></li>
        <li><a class="nav-link ${active == 'login' ? 'active' : ''}" href="${ctx}/login"><i class="fa-solid fa-right-to-bracket"></i>Student Login</a></li>
        <li><a class="nav-link ${active == 'adminlogin' ? 'active' : ''}" href="${ctx}/admin/login"><i class="fa-solid fa-user-shield"></i>Administrator Login</a></li>
        <li><a class="nav-link ${active == 'help' ? 'active' : ''}" href="${ctx}/help"><i class="fa-solid fa-circle-question"></i>Help &amp; Contact</a></li>
    </c:otherwise>
</c:choose>
<c:if test="${not empty u}">
    <li class="nav-divider"></li>
    <li>
        <form method="post" action="${ctx}/logout" class="m-0">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <button type="submit" class="nav-btn"><i class="fa-solid fa-right-from-bracket"></i>Logout</button>
        </form>
    </li>
</c:if>
</ul>
</nav>
