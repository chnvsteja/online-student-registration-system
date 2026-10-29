<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Student Registration" scope="request"/>
<c:set var="active" value="register" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<h1 class="page-title">Student Registration</h1>
<div class="card-portal form-card">
<form method="post" action="${ctx}/register" class="needs-validation" novalidate>
    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
    <div class="row g-4">
        <div class="col-md-6">
            <label class="form-label" for="firstName">First Name <span class="req">*</span></label>
            <div class="input-icon">
                <input type="text" class="form-control ${not empty errors.firstName ? 'is-invalid' : ''}" id="firstName" name="firstName"
                       placeholder="First Name" maxlength="60" required value="<c:out value='${form.firstName}'/>">
                <i class="fa-solid fa-user" aria-hidden="true"></i>
            </div>
            <div class="invalid-feedback"><c:out value="${empty errors.firstName ? 'First name is required.' : errors.firstName}"/></div>
        </div>
        <div class="col-md-6">
            <label class="form-label" for="lastName">Last Name <span class="req">*</span></label>
            <div class="input-icon">
                <input type="text" class="form-control ${not empty errors.lastName ? 'is-invalid' : ''}" id="lastName" name="lastName"
                       placeholder="Last Name" maxlength="60" required value="<c:out value='${form.lastName}'/>">
                <i class="fa-solid fa-user" aria-hidden="true"></i>
            </div>
            <div class="invalid-feedback"><c:out value="${empty errors.lastName ? 'Last name is required.' : errors.lastName}"/></div>
        </div>

        <div class="col-md-6">
            <label class="form-label" for="email">Email Address <span class="req">*</span></label>
            <div class="input-icon">
                <input type="email" class="form-control ${not empty errors.email ? 'is-invalid' : ''}" id="email" name="email"
                       placeholder="student@abhyas.edu" maxlength="150" required value="<c:out value='${form.email}'/>">
                <i class="fa-solid fa-envelope" aria-hidden="true"></i>
            </div>
            <div class="invalid-feedback"><c:out value="${empty errors.email ? 'Enter a valid email address.' : errors.email}"/></div>
        </div>
        <div class="col-md-6">
            <label class="form-label" for="phone">Phone Number <span class="req">*</span></label>
            <div class="input-icon">
                <input type="tel" class="form-control ${not empty errors.phone ? 'is-invalid' : ''}" id="phone" name="phone"
                       placeholder="Phone Number" pattern="\+?[0-9]{10,13}" maxlength="14" required value="<c:out value='${form.phone}'/>">
                <i class="fa-solid fa-phone" aria-hidden="true"></i>
            </div>
            <div class="invalid-feedback"><c:out value="${empty errors.phone ? 'Enter a valid phone number (10-13 digits).' : errors.phone}"/></div>
        </div>

        <div class="col-md-6">
            <label class="form-label" for="gender">Gender <span class="req">*</span></label>
            <select class="form-select ${not empty errors.gender ? 'is-invalid' : ''}" id="gender" name="gender" required>
                <option value="">Select Gender</option>
                <option value="Male" ${form.gender == 'Male' ? 'selected' : ''}>Male</option>
                <option value="Female" ${form.gender == 'Female' ? 'selected' : ''}>Female</option>
                <option value="Other" ${form.gender == 'Other' ? 'selected' : ''}>Other</option>
            </select>
            <div class="invalid-feedback"><c:out value="${empty errors.gender ? 'Please select a gender.' : errors.gender}"/></div>
        </div>
        <div class="col-md-6">
            <label class="form-label" for="dateOfBirth">Date of Birth <span class="req">*</span></label>
            <input type="date" class="form-control ${not empty errors.dateOfBirth ? 'is-invalid' : ''}" id="dateOfBirth" name="dateOfBirth"
                   min="1940-01-01" required value="<c:out value='${form.dateOfBirth}'/>">
            <div class="invalid-feedback"><c:out value="${empty errors.dateOfBirth ? 'Date of birth is required.' : errors.dateOfBirth}"/></div>
        </div>

        <div class="col-md-6">
            <label class="form-label" for="departmentId">Department <span class="req">*</span></label>
            <select class="form-select ${not empty errors.departmentId ? 'is-invalid' : ''}" id="departmentId" name="departmentId" required>
                <option value="">Select Department</option>
                <c:forEach items="${departments}" var="d">
                    <option value="${d.id}" ${form.departmentId == d.id.toString() ? 'selected' : ''}><c:out value="${d.name}"/></option>
                </c:forEach>
            </select>
            <div class="invalid-feedback"><c:out value="${empty errors.departmentId ? 'Please select a department.' : errors.departmentId}"/></div>
        </div>
        <div class="col-md-6">
            <label class="form-label" for="program">Course / Specialization <span class="req">*</span></label>
            <div class="input-icon">
                <input type="text" class="form-control ${not empty errors.program ? 'is-invalid' : ''}" id="program" name="program"
                       placeholder="e.g. B.Tech CSE" maxlength="120" required value="<c:out value='${form.program}'/>">
                <i class="fa-solid fa-graduation-cap" aria-hidden="true"></i>
            </div>
            <div class="invalid-feedback"><c:out value="${empty errors.program ? 'Course / specialization is required.' : errors.program}"/></div>
        </div>

        <div class="col-md-6">
            <label class="form-label" for="currentSemester">Semester <span class="req">*</span></label>
            <select class="form-select ${not empty errors.currentSemester ? 'is-invalid' : ''}" id="currentSemester" name="currentSemester" required>
                <option value="">Select Semester</option>
                <c:forEach begin="1" end="12" var="s">
                    <option value="${s}" ${form.currentSemester == s.toString() ? 'selected' : ''}>Semester ${s}</option>
                </c:forEach>
            </select>
            <div class="invalid-feedback"><c:out value="${empty errors.currentSemester ? 'Please select your semester.' : errors.currentSemester}"/></div>
        </div>
        <div class="col-md-6 d-none d-md-block"></div>

        <div class="col-12">
            <label class="form-label" for="address">Address <span class="req">*</span></label>
            <textarea class="form-control ${not empty errors.address ? 'is-invalid' : ''}" id="address" name="address" rows="2"
                      placeholder="Residential Address" maxlength="500" required><c:out value="${form.address}"/></textarea>
            <div class="invalid-feedback"><c:out value="${empty errors.address ? 'Address is required.' : errors.address}"/></div>
        </div>

        <div class="col-md-6">
            <label class="form-label" for="password">Account Password <span class="req">*</span></label>
            <div class="input-icon">
                <input type="password" class="form-control ${not empty errors.password ? 'is-invalid' : ''}" id="password" name="password"
                       placeholder="Password" minlength="8" maxlength="72" required autocomplete="new-password" data-match-source>
                <i class="fa-solid fa-lock" aria-hidden="true"></i>
            </div>
            <div class="form-hint">8+ characters with letters and digits.</div>
            <div class="invalid-feedback"><c:out value="${empty errors.password ? 'Password must be 8-72 characters.' : errors.password}"/></div>
        </div>
        <div class="col-md-6">
            <label class="form-label" for="confirmPassword">Confirm Password <span class="req">*</span></label>
            <div class="input-icon">
                <input type="password" class="form-control ${not empty errors.confirmPassword ? 'is-invalid' : ''}" id="confirmPassword" name="confirmPassword"
                       placeholder="Confirm Password" maxlength="72" required autocomplete="new-password" data-match-target>
                <i class="fa-solid fa-lock" aria-hidden="true"></i>
            </div>
            <div class="invalid-feedback"><c:out value="${empty errors.confirmPassword ? 'Passwords do not match.' : errors.confirmPassword}"/></div>
        </div>
    </div>

    <div class="d-flex justify-content-between align-items-center mt-4">
        <button type="submit" class="btn btn-primary" data-loading-text="Registering...">Register</button>
        <a href="${ctx}/login" class="link-accent">Already registered? Sign In</a>
    </div>
</form>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
