<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Student Details" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="students" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title"><c:out value="${student.fullName}"/></h1><p>Reg. No. <c:out value="${student.registrationNumber}"/></p></div>
    <div class="d-flex gap-2"><a class="btn btn-outline-secondary" href="${ctx}/admin/students"><i class="fa-solid fa-arrow-left me-1"></i>Back</a>
        <a class="btn btn-primary" href="${ctx}/admin/students/${student.id}/edit"><i class="fa-solid fa-pen me-1"></i>Edit</a></div></div>
<div class="row g-4">
<div class="col-lg-8"><div class="card-portal mb-4"><div class="card-header-portal"><span>Profile</span>
    <span class="badge-status status-${student.active ? 'ACTIVE' : 'INACTIVE'}">${student.active ? 'Active' : 'Inactive'}</span></div>
    <div class="card-body-portal"><dl class="detail-grid mb-0">
        <div><dt>Email</dt><dd><c:out value="${student.email}"/></dd></div>
        <div><dt>Phone</dt><dd><c:out value="${student.phone}"/></dd></div>
        <div><dt>Gender</dt><dd><c:out value="${student.gender}"/></dd></div>
        <div><dt>Date of birth</dt><dd><fmt:formatDate value="${student.dateOfBirth}" pattern="dd MMM yyyy"/></dd></div>
        <div><dt>Department</dt><dd><c:out value="${student.department.name}"/></dd></div>
        <div><dt>Program</dt><dd><c:out value="${student.program}"/></dd></div>
        <div><dt>Semester</dt><dd>${student.currentSemester}</dd></div>
        <div><dt>Academic year</dt><dd><c:out value="${student.academicYear}"/></dd></div>
        <div><dt>Registered on</dt><dd><fmt:formatDate value="${student.createdAt}" pattern="dd MMM yyyy, hh:mm a"/></dd></div>
        <div style="grid-column:1/-1"><dt>Address</dt><dd><c:out value="${student.address}"/></dd></div>
    </dl></div></div>
    <div class="card-portal"><div class="card-header-portal">Enrollments &amp; registration history</div>
    <c:choose><c:when test="${empty enrollments}"><div class="empty-state"><i class="fa-regular fa-clipboard"></i><h5>No enrollments</h5></div></c:when>
    <c:otherwise><div class="table-responsive"><table class="table table-portal"><thead><tr><th>Requested</th><th>Course</th><th>Sem</th><th>Status</th><th>Decided by</th><th>Remarks</th></tr></thead><tbody>
    <c:forEach items="${enrollments}" var="e"><tr><td><fmt:formatDate value="${e.requestedAt}" pattern="dd MMM yyyy"/></td>
        <td><strong><c:out value="${e.course.code}"/></strong> <c:out value="${e.course.title}"/></td><td>${e.course.semester}</td>
        <td><span class="badge-status status-${e.status}">${e.status.label}</span></td><td><c:out value="${e.decidedBy.fullName}"/></td><td><c:out value="${e.remarks}"/></td></tr></c:forEach>
    </tbody></table></div></c:otherwise></c:choose></div></div>
<div class="col-lg-4">
    <div class="card-portal mb-4"><div class="card-header-portal">Account</div><div class="card-body-portal">
        <form method="post" action="${ctx}/admin/students/${student.id}/status" data-confirm="${student.active ? 'Deactivate' : 'Activate'} this student account?" data-confirm-label="${student.active ? 'Deactivate' : 'Activate'}" data-confirm-class="${student.active ? 'btn-danger' : 'btn-success'}">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="active" value="${!student.active}">
            <button class="btn ${student.active ? 'btn-outline-danger' : 'btn-success'} w-100" type="submit"><i class="fa-solid ${student.active ? 'fa-user-slash' : 'fa-user-check'} me-1"></i>${student.active ? 'Deactivate account' : 'Activate account'}</button></form>
        <p class="form-hint mt-2 mb-0">Accounts are never deleted; deactivated students cannot log in.</p></div></div>
    <div class="card-portal"><div class="card-header-portal">Reset password</div><div class="card-body-portal">
        <form method="post" action="${ctx}/admin/students/${student.id}/password" class="needs-validation" novalidate data-confirm="Set a new password for this student?" data-confirm-label="Reset password">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <input type="password" class="form-control mb-2" name="newPassword" placeholder="New password" minlength="8" maxlength="72" required autocomplete="new-password">
            <button class="btn btn-outline-brand w-100" type="submit">Reset password</button></form></div></div>
</div></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
