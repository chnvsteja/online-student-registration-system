<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Change Password" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="password" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Change Password</h1></div></div>
<div class="card-portal form-card" style="margin:0">
<form method="post" action="${ctx}/admin/password" class="needs-validation" novalidate>
    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
    <div class="mb-3"><label class="form-label" for="currentPassword">Current password</label>
        <input type="password" class="form-control ${not empty errors.currentPassword ? 'is-invalid' : ''}" id="currentPassword" name="currentPassword" required autocomplete="current-password">
        <div class="invalid-feedback"><c:out value="${empty errors.currentPassword ? 'Required.' : errors.currentPassword}"/></div></div>
    <div class="mb-3"><label class="form-label" for="newPassword">New password</label>
        <input type="password" class="form-control ${not empty errors.newPassword ? 'is-invalid' : ''}" id="newPassword" name="newPassword" minlength="8" maxlength="72" required autocomplete="new-password" data-match-source>
        <div class="form-hint">8+ characters with letters and digits.</div>
        <div class="invalid-feedback"><c:out value="${empty errors.newPassword ? 'At least 8 characters.' : errors.newPassword}"/></div></div>
    <div class="mb-3"><label class="form-label" for="confirmPassword">Confirm new password</label>
        <input type="password" class="form-control ${not empty errors.confirmPassword ? 'is-invalid' : ''}" id="confirmPassword" name="confirmPassword" required autocomplete="new-password" data-match-target>
        <div class="invalid-feedback"><c:out value="${empty errors.confirmPassword ? 'Passwords do not match.' : errors.confirmPassword}"/></div></div>
    <button class="btn btn-primary" type="submit" data-loading-text="Saving...">Change password</button>
</form></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
