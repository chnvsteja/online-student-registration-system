<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Edit Student" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="students" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Edit Student</h1><p>Reg. No. <c:out value="${student.registrationNumber}"/></p></div></div>
<div class="card-portal form-card wide" style="margin:0">
<form method="post" action="${ctx}/admin/students/${student.id}/edit" class="needs-validation" novalidate>
    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
    <div class="row g-3">
        <div class="col-md-6"><label class="form-label" for="firstName">First name *</label><input type="text" class="form-control ${not empty errors.firstName ? 'is-invalid' : ''}" id="firstName" name="firstName" maxlength="60" required value="<c:out value='${form.firstName}'/>"><div class="invalid-feedback"><c:out value="${empty errors.firstName ? 'Required.' : errors.firstName}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="lastName">Last name *</label><input type="text" class="form-control ${not empty errors.lastName ? 'is-invalid' : ''}" id="lastName" name="lastName" maxlength="60" required value="<c:out value='${form.lastName}'/>"><div class="invalid-feedback"><c:out value="${empty errors.lastName ? 'Required.' : errors.lastName}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="email">Email *</label><input type="email" class="form-control ${not empty errors.email ? 'is-invalid' : ''}" id="email" name="email" maxlength="150" required value="<c:out value='${form.email}'/>"><div class="invalid-feedback"><c:out value="${empty errors.email ? 'Valid email required.' : errors.email}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="phone">Phone *</label><input type="tel" class="form-control ${not empty errors.phone ? 'is-invalid' : ''}" id="phone" name="phone" pattern="\+?[0-9]{10,13}" required value="<c:out value='${form.phone}'/>"><div class="invalid-feedback"><c:out value="${empty errors.phone ? 'Valid phone required.' : errors.phone}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="gender">Gender *</label><select class="form-select ${not empty errors.gender ? 'is-invalid' : ''}" id="gender" name="gender" required>
            <option value="">Select Gender</option><option value="Male" ${form.gender == 'Male' ? 'selected' : ''}>Male</option><option value="Female" ${form.gender == 'Female' ? 'selected' : ''}>Female</option><option value="Other" ${form.gender == 'Other' ? 'selected' : ''}>Other</option></select><div class="invalid-feedback"><c:out value="${errors.gender}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="dateOfBirth">Date of birth *</label><input type="date" class="form-control ${not empty errors.dateOfBirth ? 'is-invalid' : ''}" id="dateOfBirth" name="dateOfBirth" required value="<c:out value='${form.dateOfBirth}'/>"><div class="invalid-feedback"><c:out value="${empty errors.dateOfBirth ? 'Required.' : errors.dateOfBirth}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="departmentId">Department *</label><select class="form-select ${not empty errors.departmentId ? 'is-invalid' : ''}" id="departmentId" name="departmentId" required>
            <option value="">Select Department</option><c:forEach items="${departments}" var="d"><option value="${d.id}" ${form.departmentId == d.id.toString() ? 'selected' : ''}><c:out value="${d.name}"/></option></c:forEach></select><div class="invalid-feedback"><c:out value="${errors.departmentId}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="program">Course / specialization *</label><input type="text" class="form-control ${not empty errors.program ? 'is-invalid' : ''}" id="program" name="program" maxlength="120" required value="<c:out value='${form.program}'/>"><div class="invalid-feedback"><c:out value="${empty errors.program ? 'Required.' : errors.program}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="currentSemester">Semester *</label><select class="form-select ${not empty errors.currentSemester ? 'is-invalid' : ''}" id="currentSemester" name="currentSemester" required>
            <c:forEach begin="1" end="12" var="s"><option value="${s}" ${form.currentSemester == s.toString() ? 'selected' : ''}>Semester ${s}</option></c:forEach></select><div class="invalid-feedback"><c:out value="${errors.currentSemester}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="academicYear">Academic year *</label><input type="text" class="form-control ${not empty errors.academicYear ? 'is-invalid' : ''}" id="academicYear" name="academicYear" pattern="20[0-9]{2}-[0-9]{2}" placeholder="2026-27" required value="<c:out value='${form.academicYear}'/>"><div class="invalid-feedback"><c:out value="${empty errors.academicYear ? 'Use the format 2026-27.' : errors.academicYear}"/></div></div>
        <div class="col-12"><label class="form-label" for="address">Address *</label><textarea class="form-control ${not empty errors.address ? 'is-invalid' : ''}" id="address" name="address" rows="2" maxlength="500" required><c:out value="${form.address}"/></textarea><div class="invalid-feedback"><c:out value="${empty errors.address ? 'Required.' : errors.address}"/></div></div>
    </div>
    <div class="d-flex gap-2 mt-4"><button class="btn btn-primary" type="submit" data-loading-text="Saving...">Save changes</button><a class="btn btn-outline-secondary" href="${ctx}/admin/students/${student.id}">Cancel</a></div>
</form></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
