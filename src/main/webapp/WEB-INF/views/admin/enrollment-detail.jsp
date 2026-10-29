<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Enrollment Details" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="enrollments" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Enrollment Request #${enrollment.id}</h1>
    <p><span class="badge-status status-${enrollment.status}">${enrollment.status.label}</span></p></div>
    <a class="btn btn-outline-secondary" href="${ctx}/admin/enrollments"><i class="fa-solid fa-arrow-left me-1"></i>Back</a></div>
<div class="row g-4">
<div class="col-lg-6"><div class="card-portal h-100"><div class="card-header-portal">Student</div><div class="card-body-portal"><dl class="detail-grid mb-0">
    <div><dt>Name</dt><dd><a href="${ctx}/admin/students/${enrollment.student.id}"><c:out value="${enrollment.student.fullName}"/></a></dd></div>
    <div><dt>Reg. No.</dt><dd><c:out value="${enrollment.student.registrationNumber}"/></dd></div>
    <div><dt>Department</dt><dd><c:out value="${enrollment.student.department.name}"/></dd></div>
    <div><dt>Semester</dt><dd>${enrollment.student.currentSemester}</dd></div>
    <div><dt>Account</dt><dd>${enrollment.student.active ? 'Active' : 'Inactive'}</dd></div>
</dl></div></div></div>
<div class="col-lg-6"><div class="card-portal h-100"><div class="card-header-portal">Course</div><div class="card-body-portal"><dl class="detail-grid mb-0">
    <div><dt>Course</dt><dd><a href="${ctx}/admin/courses/${enrollment.course.id}"><c:out value="${enrollment.course.code}"/></a> &ndash; <c:out value="${enrollment.course.title}"/></dd></div>
    <div><dt>Department</dt><dd><c:out value="${enrollment.course.department.name}"/></dd></div>
    <div><dt>Semester / credits</dt><dd>${enrollment.course.semester} / ${enrollment.course.credits}</dd></div>
    <div><dt>Seats</dt><dd>${enrollment.course.seatsTaken} of ${enrollment.course.capacity} approved</dd></div>
    <div><dt>Deadline</dt><dd><fmt:formatDate value="${enrollment.course.enrollmentDeadline}" pattern="dd MMM yyyy"/></dd></div>
</dl></div></div></div>
<div class="col-12"><div class="card-portal"><div class="card-header-portal">Decision</div><div class="card-body-portal">
    <dl class="detail-grid ${enrollment.status == 'PENDING' ? 'mb-4' : 'mb-0'}">
        <div><dt>Requested</dt><dd><fmt:formatDate value="${enrollment.requestedAt}" pattern="dd MMM yyyy, hh:mm a"/></dd></div>
        <c:if test="${not empty enrollment.decidedAt}">
            <div><dt>Decided on</dt><dd><fmt:formatDate value="${enrollment.decidedAt}" pattern="dd MMM yyyy, hh:mm a"/></dd></div>
            <div><dt>Decided by</dt><dd><c:out value="${enrollment.decidedBy.fullName}"/></dd></div></c:if>
        <c:if test="${not empty enrollment.remarks}"><div><dt>Remarks</dt><dd><c:out value="${enrollment.remarks}"/></dd></div></c:if>
    </dl>
    <c:if test="${enrollment.status == 'PENDING'}">
    <div class="row g-3">
        <div class="col-md-6"><form method="post" action="${ctx}/admin/enrollments/${enrollment.id}/approve" data-confirm="Approve this enrollment? A seat will be reserved." data-confirm-label="Approve" data-confirm-class="btn-success">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <label class="form-label" for="okRemarks">Remarks (optional)</label><textarea class="form-control mb-2" id="okRemarks" name="remarks" rows="2" maxlength="500"></textarea>
            <button class="btn btn-success" type="submit"><i class="fa-solid fa-check me-1"></i>Approve</button></form></div>
        <div class="col-md-6"><form method="post" action="${ctx}/admin/enrollments/${enrollment.id}/reject" class="needs-validation" novalidate data-confirm="Reject this enrollment request?" data-confirm-label="Reject" data-confirm-class="btn-danger">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <label class="form-label" for="noRemarks">Remarks (required for rejection)</label><textarea class="form-control mb-2" id="noRemarks" name="remarks" rows="2" minlength="3" maxlength="500" required></textarea>
            <div class="invalid-feedback mb-2">Please enter the reason for rejection.</div>
            <button class="btn btn-danger" type="submit"><i class="fa-solid fa-xmark me-1"></i>Reject</button></form></div>
    </div></c:if>
</div></div></div>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
