<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Registration History" scope="request"/>
<c:set var="section" value="student" scope="request"/>
<c:set var="active" value="history" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="page-header"><div><h1 class="section-title">Registration History</h1>
    <p>Registered on <fmt:formatDate value="${student.createdAt}" pattern="dd MMM yyyy"/> &middot; Reg. No. <c:out value="${student.registrationNumber}"/></p></div></div>
<div class="card-portal">
<c:choose>
<c:when test="${empty enrollments}"><div class="empty-state"><i class="fa-solid fa-clock-rotate-left"></i><h5>No history yet</h5><p class="mb-0">Your enrollment activity will be listed here.</p></div></c:when>
<c:otherwise>
<div class="table-responsive"><table class="table table-portal js-table" data-page-size="10">
<thead><tr><th>Requested</th><th>Academic year</th><th>Semester</th><th>Course</th><th>Status</th><th>Decision date</th><th>Decided by</th><th>Remarks</th></tr></thead><tbody>
<c:forEach items="${enrollments}" var="e"><tr>
    <td><fmt:formatDate value="${e.requestedAt}" pattern="dd MMM yyyy, hh:mm a"/></td>
    <td><c:out value="${e.course.academicYear}"/></td><td>${e.course.semester}</td>
    <td><strong><c:out value="${e.course.code}"/></strong> <c:out value="${e.course.title}"/></td>
    <td><span class="badge-status status-${e.status}">${e.status.label}</span></td>
    <td><fmt:formatDate value="${e.decidedAt}" pattern="dd MMM yyyy"/></td>
    <td><c:out value="${e.decidedBy.fullName}"/></td>
    <td><c:out value="${e.remarks}"/></td></tr></c:forEach>
</tbody></table></div>
</c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
