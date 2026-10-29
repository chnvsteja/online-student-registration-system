<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Course" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="courses" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<c:choose><c:when test="${empty course}"><c:set var="formAction" value="${ctx}/admin/courses/new"/></c:when><c:otherwise><c:set var="formAction" value="${ctx}/admin/courses/${course.id}/edit"/></c:otherwise></c:choose>
<div class="page-header"><div><h1 class="section-title">${empty course ? 'Add Course' : 'Edit Course'}</h1></div></div>
<div class="card-portal form-card wide" style="margin:0">
<form method="post" action="${formAction}" class="needs-validation" novalidate>
    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
    <div class="row g-3">
        <div class="col-md-4"><label class="form-label" for="code">Course code *</label><input type="text" class="form-control ${not empty errors.code ? 'is-invalid' : ''}" id="code" name="code" maxlength="20" pattern="[A-Za-z0-9][A-Za-z0-9-]{1,19}" style="text-transform:uppercase" required value="<c:out value='${form.code}'/>"><div class="invalid-feedback"><c:out value="${empty errors.code ? 'Use 2-20 letters, digits or hyphen.' : errors.code}"/></div></div>
        <div class="col-md-8"><label class="form-label" for="title">Title *</label><input type="text" class="form-control ${not empty errors.title ? 'is-invalid' : ''}" id="title" name="title" minlength="3" maxlength="150" required value="<c:out value='${form.title}'/>"><div class="invalid-feedback"><c:out value="${empty errors.title ? 'Title is required.' : errors.title}"/></div></div>
        <div class="col-12"><label class="form-label" for="description">Description</label><textarea class="form-control ${not empty errors.description ? 'is-invalid' : ''}" id="description" name="description" rows="2" maxlength="500"><c:out value="${form.description}"/></textarea><div class="invalid-feedback"><c:out value="${errors.description}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="departmentId">Department *</label><select class="form-select ${not empty errors.departmentId ? 'is-invalid' : ''}" id="departmentId" name="departmentId" required>
            <option value="">Select Department</option><c:forEach items="${departments}" var="d"><option value="${d.id}" ${form.departmentId == d.id.toString() ? 'selected' : ''}><c:out value="${d.name}"/><c:if test="${!d.active}"> (inactive)</c:if></option></c:forEach></select><div class="invalid-feedback"><c:out value="${empty errors.departmentId ? 'Select a department.' : errors.departmentId}"/></div></div>
        <div class="col-md-3"><label class="form-label" for="credits">Credits *</label><input type="number" class="form-control ${not empty errors.credits ? 'is-invalid' : ''}" id="credits" name="credits" min="1" max="10" required value="<c:out value='${form.credits}'/>"><div class="invalid-feedback"><c:out value="${empty errors.credits ? '1-10.' : errors.credits}"/></div></div>
        <div class="col-md-3"><label class="form-label" for="semester">Semester *</label><input type="number" class="form-control ${not empty errors.semester ? 'is-invalid' : ''}" id="semester" name="semester" min="1" max="12" required value="<c:out value='${form.semester}'/>"><div class="invalid-feedback"><c:out value="${empty errors.semester ? '1-12.' : errors.semester}"/></div></div>
        <div class="col-md-4"><label class="form-label" for="academicYear">Academic year *</label><input type="text" class="form-control ${not empty errors.academicYear ? 'is-invalid' : ''}" id="academicYear" name="academicYear" pattern="20[0-9]{2}-[0-9]{2}" placeholder="2026-27" required value="<c:out value='${form.academicYear}'/>"><div class="invalid-feedback"><c:out value="${empty errors.academicYear ? 'Use the format 2026-27.' : errors.academicYear}"/></div></div>
        <div class="col-md-4"><label class="form-label" for="capacity">Capacity (seats) *</label><input type="number" class="form-control ${not empty errors.capacity ? 'is-invalid' : ''}" id="capacity" name="capacity" min="1" max="1000" required value="<c:out value='${form.capacity}'/>"><div class="invalid-feedback"><c:out value="${empty errors.capacity ? '1-1000.' : errors.capacity}"/></div></div>
        <div class="col-md-4"><label class="form-label" for="enrollmentDeadline">Enrollment deadline *</label><input type="date" class="form-control ${not empty errors.enrollmentDeadline ? 'is-invalid' : ''}" id="enrollmentDeadline" name="enrollmentDeadline" required value="<c:out value='${form.enrollmentDeadline}'/>"><div class="invalid-feedback"><c:out value="${empty errors.enrollmentDeadline ? 'Required.' : errors.enrollmentDeadline}"/></div></div>
    </div>
    <div class="d-flex gap-2 mt-4"><button class="btn btn-primary" type="submit" data-loading-text="Saving...">Save course</button><a class="btn btn-outline-secondary" href="${ctx}/admin/courses">Cancel</a></div>
</form></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
