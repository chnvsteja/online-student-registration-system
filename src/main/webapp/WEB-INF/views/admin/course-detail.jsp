<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Course Details" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="courses" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title"><c:out value="${course.code}"/> &ndash; <c:out value="${course.title}"/></h1>
    <p><c:out value="${course.department.name}"/> &middot; <span class="badge-status status-${course.active ? 'ACTIVE' : 'INACTIVE'}">${course.active ? 'Active' : 'Inactive'}</span></p></div>
    <div class="d-flex gap-2"><a class="btn btn-outline-secondary" href="${ctx}/admin/courses"><i class="fa-solid fa-arrow-left me-1"></i>Back</a><a class="btn btn-primary" href="${ctx}/admin/courses/${course.id}/edit"><i class="fa-solid fa-pen me-1"></i>Edit</a></div></div>
<div class="card-portal mb-4"><div class="card-body-portal"><dl class="detail-grid mb-0">
    <div><dt>Credits</dt><dd>${course.credits}</dd></div><div><dt>Semester</dt><dd>${course.semester}</dd></div><div><dt>Academic year</dt><dd><c:out value="${course.academicYear}"/></dd></div>
    <div><dt>Seats approved</dt><dd>${course.seatsTaken} of ${course.capacity} (${course.seatsAvailable} left)</dd></div>
    <div><dt>Enrollment deadline</dt><dd><fmt:formatDate value="${course.enrollmentDeadline}" pattern="dd MMM yyyy"/></dd></div>
    <c:if test="${not empty course.description}"><div style="grid-column:1/-1"><dt>Description</dt><dd><c:out value="${course.description}"/></dd></div></c:if>
</dl></div></div>
<div class="card-portal"><div class="card-header-portal">Enrolled students and requests</div>
<c:choose><c:when test="${empty enrollments}"><div class="empty-state"><i class="fa-solid fa-user-graduate"></i><h5>No enrollment requests for this course</h5></div></c:when>
<c:otherwise><div class="table-responsive"><table class="table table-portal js-table" data-page-size="10"><thead><tr><th>Reg. No.</th><th>Student</th><th>Requested</th><th>Status</th><th>Remarks</th><th></th></tr></thead><tbody>
<c:forEach items="${enrollments}" var="e"><tr><td><a href="${ctx}/admin/students/${e.student.id}"><c:out value="${e.student.registrationNumber}"/></a></td><td><c:out value="${e.student.fullName}"/></td>
    <td><fmt:formatDate value="${e.requestedAt}" pattern="dd MMM yyyy"/></td><td><span class="badge-status status-${e.status}">${e.status.label}</span></td><td><c:out value="${e.remarks}"/></td>
    <td class="text-end"><a class="btn btn-sm btn-outline-brand" href="${ctx}/admin/enrollments/${e.id}">Details</a></td></tr></c:forEach>
</tbody></table></div></c:otherwise></c:choose></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
