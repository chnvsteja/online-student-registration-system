<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Browse Courses" scope="request"/>
<c:set var="section" value="student" scope="request"/>
<c:set var="active" value="courses" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="page-header"><div><h1 class="section-title">Available Courses</h1>
    <p>You are in semester <strong>${student.currentSemester}</strong>. You can enroll in courses offered for your semester.</p></div></div>
<div class="card-portal">
<c:choose>
<c:when test="${empty courses}"><div class="empty-state"><i class="fa-regular fa-folder-open"></i><h5>No courses are open right now</h5><p class="mb-0">Please check back later.</p></div></c:when>
<c:otherwise>
<div class="table-responsive"><table class="table table-portal js-table" data-page-size="10">
<thead><tr><th>Code</th><th>Title</th><th>Department</th><th>Credits</th><th>Sem</th><th>Seats left</th><th>Deadline</th><th>Status</th><th></th></tr></thead><tbody>
<c:forEach items="${courses}" var="v"><tr>
    <td><strong><c:out value="${v.course.code}"/></strong></td>
    <td><c:out value="${v.course.title}"/></td>
    <td><c:out value="${v.course.department.name}"/></td>
    <td>${v.course.credits}</td><td>${v.course.semester}</td>
    <td>${v.course.seatsAvailable} / ${v.course.capacity}</td>
    <td><fmt:formatDate value="${v.course.enrollmentDeadline}" pattern="dd MMM yyyy"/></td>
    <td><c:if test="${not empty v.enrollmentStatus}"><span class="badge-status status-${v.enrollmentStatus}">${v.enrollmentStatus.label}</span></c:if></td>
    <td class="text-end">
        <c:choose>
        <c:when test="${v.eligible}">
            <form method="post" action="${ctx}/student/enroll" class="d-inline" data-confirm="Request enrollment in <c:out value='${v.course.code}'/> - <c:out value='${v.course.title}'/>?" data-confirm-label="Enroll">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="courseId" value="${v.course.id}">
                <button class="btn btn-sm btn-primary" type="submit">Enroll</button>
            </form>
        </c:when>
        <c:otherwise><span class="small text-muted"><c:out value="${v.note}"/></span></c:otherwise>
        </c:choose>
    </td></tr></c:forEach>
</tbody></table></div>
</c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
