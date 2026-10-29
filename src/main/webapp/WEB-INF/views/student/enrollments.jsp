<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="My Enrollments" scope="request"/>
<c:set var="section" value="student" scope="request"/>
<c:set var="active" value="enrollments" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="page-header"><div><h1 class="section-title">My Enrollments</h1><p>Your course enrollment requests and their status.</p></div>
    <a href="${ctx}/student/courses" class="btn btn-primary"><i class="fa-solid fa-plus me-1"></i>Enroll in a course</a></div>
<div class="card-portal">
<c:choose>
<c:when test="${empty enrollments}"><div class="empty-state"><i class="fa-regular fa-clipboard"></i><h5>You have not enrolled in any course</h5><p class="mb-0">Browse the available courses to get started.</p></div></c:when>
<c:otherwise>
<div class="table-responsive"><table class="table table-portal js-table" data-page-size="10">
<thead><tr><th>Course</th><th>Department</th><th>Credits</th><th>Requested</th><th>Status</th><th>Remarks</th><th></th></tr></thead><tbody>
<c:forEach items="${enrollments}" var="e"><tr>
    <td><strong><c:out value="${e.course.code}"/></strong><div class="small text-muted"><c:out value="${e.course.title}"/></div></td>
    <td><c:out value="${e.course.department.name}"/></td><td>${e.course.credits}</td>
    <td><fmt:formatDate value="${e.requestedAt}" pattern="dd MMM yyyy"/></td>
    <td><span class="badge-status status-${e.status}">${e.status.label}</span></td>
    <td><c:out value="${e.remarks}"/></td>
    <td class="text-end"><c:if test="${e.status == 'PENDING' or e.status == 'APPROVED'}">
        <form method="post" action="${ctx}/student/enrollments/cancel" class="d-inline" data-confirm="Cancel your enrollment in <c:out value='${e.course.code}'/>?" data-confirm-label="Yes, cancel" data-confirm-class="btn-danger">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <input type="hidden" name="enrollmentId" value="${e.id}">
            <button class="btn btn-sm btn-outline-danger" type="submit">Cancel</button></form></c:if></td></tr></c:forEach>
</tbody></table></div>
</c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
