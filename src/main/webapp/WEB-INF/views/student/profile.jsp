<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="My Profile" scope="request"/>
<c:set var="section" value="student" scope="request"/>
<c:set var="active" value="profile" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="page-header"><div><h1 class="section-title">My Profile</h1><p>View your details and update your contact information.</p></div></div>

<div class="row g-4">
<div class="col-lg-5">
    <div class="card-portal mb-4"><div class="card-body-portal">
        <div class="d-flex align-items-center gap-3 mb-3">
            <div class="avatar-circle"><c:out value="${student.firstName.substring(0,1).toUpperCase()}"/></div>
            <div><h5 class="mb-0"><c:out value="${student.fullName}"/></h5><span class="badge-status status-${student.active ? 'ACTIVE' : 'INACTIVE'}">${student.active ? 'Active' : 'Inactive'}</span></div>
        </div>
        <dl class="detail-grid" style="grid-template-columns:1fr 1fr">
            <div><dt>Registration No.</dt><dd><c:out value="${student.registrationNumber}"/></dd></div>
            <div><dt>Academic year</dt><dd><c:out value="${student.academicYear}"/></dd></div>
            <div><dt>Department</dt><dd><c:out value="${student.department.name}"/></dd></div>
            <div><dt>Program</dt><dd><c:out value="${student.program}"/></dd></div>
            <div><dt>Semester</dt><dd>${student.currentSemester}</dd></div>
            <div><dt>Email</dt><dd><c:out value="${student.email}"/></dd></div>
            <div><dt>Registered on</dt><dd><fmt:formatDate value="${student.createdAt}" pattern="dd MMM yyyy"/></dd></div>
        </dl>
        <p class="form-hint mt-3 mb-0"><i class="fa-solid fa-lock me-1"></i>Email, department, program and semester are controlled by the administration office.</p>
    </div></div>

    <div class="card-portal"><div class="card-header-portal">Change password</div><div class="card-body-portal">
        <form method="post" action="${ctx}/student/profile/password" class="needs-validation" novalidate>
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <div class="mb-3"><label class="form-label" for="currentPassword">Current password</label>
                <input type="password" class="form-control ${not empty pwErrors.currentPassword ? 'is-invalid' : ''}" id="currentPassword" name="currentPassword" required autocomplete="current-password">
                <div class="invalid-feedback"><c:out value="${empty pwErrors.currentPassword ? 'Required.' : pwErrors.currentPassword}"/></div></div>
            <div class="mb-3"><label class="form-label" for="newPassword">New password</label>
                <input type="password" class="form-control ${not empty pwErrors.newPassword ? 'is-invalid' : ''}" id="newPassword" name="newPassword" minlength="8" maxlength="72" required autocomplete="new-password" data-match-source>
                <div class="invalid-feedback"><c:out value="${empty pwErrors.newPassword ? 'At least 8 characters.' : pwErrors.newPassword}"/></div></div>
            <div class="mb-3"><label class="form-label" for="confirmPassword">Confirm new password</label>
                <input type="password" class="form-control ${not empty pwErrors.confirmPassword ? 'is-invalid' : ''}" id="confirmPassword" name="confirmPassword" required autocomplete="new-password" data-match-target>
                <div class="invalid-feedback"><c:out value="${empty pwErrors.confirmPassword ? 'Passwords do not match.' : pwErrors.confirmPassword}"/></div></div>
            <button class="btn btn-primary" type="submit" data-loading-text="Saving...">Change password</button>
        </form>
    </div></div>
</div>

<div class="col-lg-7">
    <div class="card-portal"><div class="card-header-portal">Personal information</div><div class="card-body-portal">
        <form method="post" action="${ctx}/student/profile" class="needs-validation" novalidate>
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <div class="row g-3">
                <div class="col-md-6"><label class="form-label" for="firstName">First name *</label>
                    <input type="text" class="form-control ${not empty errors.firstName ? 'is-invalid' : ''}" id="firstName" name="firstName" maxlength="60" required value="<c:out value='${form.firstName}'/>">
                    <div class="invalid-feedback"><c:out value="${empty errors.firstName ? 'Required.' : errors.firstName}"/></div></div>
                <div class="col-md-6"><label class="form-label" for="lastName">Last name *</label>
                    <input type="text" class="form-control ${not empty errors.lastName ? 'is-invalid' : ''}" id="lastName" name="lastName" maxlength="60" required value="<c:out value='${form.lastName}'/>">
                    <div class="invalid-feedback"><c:out value="${empty errors.lastName ? 'Required.' : errors.lastName}"/></div></div>
                <div class="col-md-6"><label class="form-label" for="phone">Phone number *</label>
                    <input type="tel" class="form-control ${not empty errors.phone ? 'is-invalid' : ''}" id="phone" name="phone" pattern="\+?[0-9]{10,13}" required value="<c:out value='${form.phone}'/>">
                    <div class="invalid-feedback"><c:out value="${empty errors.phone ? 'Enter a valid phone number.' : errors.phone}"/></div></div>
                <div class="col-md-6"><label class="form-label" for="gender">Gender *</label>
                    <select class="form-select ${not empty errors.gender ? 'is-invalid' : ''}" id="gender" name="gender" required>
                        <option value="">Select Gender</option>
                        <option value="Male" ${form.gender == 'Male' ? 'selected' : ''}>Male</option>
                        <option value="Female" ${form.gender == 'Female' ? 'selected' : ''}>Female</option>
                        <option value="Other" ${form.gender == 'Other' ? 'selected' : ''}>Other</option></select>
                    <div class="invalid-feedback"><c:out value="${empty errors.gender ? 'Required.' : errors.gender}"/></div></div>
                <div class="col-md-6"><label class="form-label" for="dateOfBirth">Date of birth *</label>
                    <input type="date" class="form-control ${not empty errors.dateOfBirth ? 'is-invalid' : ''}" id="dateOfBirth" name="dateOfBirth" required value="<c:out value='${form.dateOfBirth}'/>">
                    <div class="invalid-feedback"><c:out value="${empty errors.dateOfBirth ? 'Required.' : errors.dateOfBirth}"/></div></div>
                <div class="col-12"><label class="form-label" for="address">Address *</label>
                    <textarea class="form-control ${not empty errors.address ? 'is-invalid' : ''}" id="address" name="address" rows="3" maxlength="500" required><c:out value="${form.address}"/></textarea>
                    <div class="invalid-feedback"><c:out value="${empty errors.address ? 'Required.' : errors.address}"/></div></div>
            </div>
            <button class="btn btn-primary mt-4" type="submit" data-loading-text="Saving...">Save changes</button>
        </form>
    </div></div>
</div>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
