<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Enrollments" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="enrollments" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Enrollment Requests</h1><p>Review, approve or reject student enrollments.</p></div></div>
<div class="card-portal mb-3"><div class="card-body-portal">
<form method="get" action="${ctx}/admin/enrollments" class="row g-2 align-items-end">
    <div class="col-lg-3"><label class="form-label" for="student">Student</label><input type="search" class="form-control" id="student" name="student" placeholder="Name, reg. no. or email" value="<c:out value='${student}'/>"></div>
    <div class="col-lg-2"><label class="form-label" for="course">Course</label><input type="search" class="form-control" id="course" name="course" placeholder="Code or title" value="<c:out value='${course}'/>"></div>
    <div class="col-lg-3"><label class="form-label" for="departmentId">Department</label><select class="form-select" id="departmentId" name="departmentId"><option value="">All departments</option>
        <c:forEach items="${departments}" var="d"><option value="${d.id}" ${departmentId == d.id ? 'selected' : ''}><c:out value="${d.name}"/></option></c:forEach></select></div>
    <div class="col-lg-1"><label class="form-label" for="semester">Sem</label><input type="number" min="1" max="12" class="form-control" id="semester" name="semester" value="${semester}"></div>
    <div class="col-lg-1"><label class="form-label" for="status">Status</label><select class="form-select" id="status" name="status"><option value="">Any</option>
        <c:forEach items="${statuses}" var="st"><option value="${st}" ${status == st.name() ? 'selected' : ''}>${st.label}</option></c:forEach></select></div>
    <div class="col-lg-2 d-flex gap-2"><button class="btn btn-primary" type="submit">Filter</button><a class="btn btn-outline-secondary" href="${ctx}/admin/enrollments">Reset</a></div>
</form></div></div>
<div class="card-portal">
<c:choose><c:when test="${result.total == 0}"><div class="empty-state"><i class="fa-solid fa-clipboard-check"></i><h5>No enrollment requests found</h5><p class="mb-0">Try changing your filters.</p></div></c:when>
<c:otherwise><div class="table-responsive"><table class="table table-portal">
<thead><tr><th>Requested</th><th>Student</th><th>Course</th><th>Department</th><th>Sem</th><th>Status</th><th class="text-end">Actions</th></tr></thead><tbody>
<c:forEach items="${result.items}" var="e"><tr>
    <td><fmt:formatDate value="${e.requestedAt}" pattern="dd MMM yyyy"/></td>
    <td><c:out value="${e.student.fullName}"/><div class="small text-muted"><c:out value="${e.student.registrationNumber}"/></div></td>
    <td><strong><c:out value="${e.course.code}"/></strong><div class="small text-muted"><c:out value="${e.course.title}"/></div></td>
    <td><c:out value="${e.course.department.code}"/></td><td>${e.course.semester}</td>
    <td><span class="badge-status status-${e.status}">${e.status.label}</span></td>
    <td class="text-end"><a class="btn btn-sm ${e.status == 'PENDING' ? 'btn-primary' : 'btn-outline-brand'}" href="${ctx}/admin/enrollments/${e.id}">${e.status == 'PENDING' ? 'Review' : 'View'}</a></td></tr></c:forEach>
</tbody></table></div>
<c:set var="pageUrl" value="${ctx}/admin/enrollments" scope="request"/>
<jsp:include page="/WEB-INF/views/common/pagination.jsp"/></c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
