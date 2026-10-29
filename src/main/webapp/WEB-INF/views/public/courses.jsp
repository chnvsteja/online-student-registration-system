<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Available Courses" scope="request"/>
<c:set var="active" value="courses" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<h1 class="page-title">Available Courses</h1>
<div class="card-portal">
<c:choose>
<c:when test="${empty courses}">
    <div class="empty-state"><i class="fa-regular fa-folder-open"></i><h5>No courses are open right now</h5><p class="mb-0">Please check back later.</p></div>
</c:when>
<c:otherwise>
<div class="table-responsive">
<table class="table table-portal js-table" data-page-size="10">
    <thead><tr><th>Code</th><th>Title</th><th>Department</th><th>Credits</th><th>Semester</th><th>Seats left</th><th>Deadline</th></tr></thead>
    <tbody>
    <c:forEach items="${courses}" var="c">
        <tr>
            <td><strong><c:out value="${c.code}"/></strong></td>
            <td><c:out value="${c.title}"/></td>
            <td><c:out value="${c.department.name}"/></td>
            <td>${c.credits}</td>
            <td>${c.semester}</td>
            <td><c:choose><c:when test="${c.seatsAvailable > 0}">${c.seatsAvailable} / ${c.capacity}</c:when><c:otherwise><span class="badge-status status-REJECTED">Full</span></c:otherwise></c:choose></td>
            <td><fmt:formatDate value="${c.enrollmentDeadline}" pattern="dd MMM yyyy"/></td>
        </tr>
    </c:forEach>
    </tbody>
</table>
</div>
</c:otherwise>
</c:choose>
</div>
<p class="text-center mt-3 text-muted"><a href="${ctx}/register" class="link-accent">Register</a> or <a href="${ctx}/login" class="link-accent">log in</a> to enroll.</p>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
