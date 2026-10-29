<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Administrator Login" scope="request"/>
<c:set var="active" value="adminlogin" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<h1 class="page-title">Administrator Login</h1>
<c:if test="${param.loggedOut == '1'}"><div class="alert alert-info form-card py-2" style="max-width:542px;padding:.75rem 1rem">You have been logged out.</div></c:if>
<c:if test="${param.reason == 'deactivated'}"><div class="alert alert-warning form-card py-2" style="max-width:542px;padding:.75rem 1rem">This administrator account is no longer active.</div></c:if>
<div class="card-portal form-card">
<form method="post" action="${ctx}/admin/login" class="needs-validation" novalidate>
    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
    <div class="mb-4">
        <label class="form-label" for="username">Username <span class="req">*</span></label>
        <div class="input-icon">
            <input type="text" class="form-control" id="username" name="username" placeholder="Username"
                   required maxlength="50" autocomplete="username" value="<c:out value='${username}'/>">
            <i class="fa-solid fa-user-shield" aria-hidden="true"></i>
        </div>
        <div class="invalid-feedback">Username is required.</div>
    </div>
    <div class="mb-4">
        <label class="form-label" for="password">Password <span class="req">*</span></label>
        <div class="input-icon">
            <input type="password" class="form-control" id="password" name="password" placeholder="Password"
                   required maxlength="72" autocomplete="current-password">
            <i class="fa-solid fa-lock" aria-hidden="true"></i>
        </div>
        <div class="invalid-feedback">Password is required.</div>
    </div>
    <button type="submit" class="btn btn-primary" data-loading-text="Signing in...">Login</button>
</form>
<hr class="my-4">
<div class="text-center small"><a href="${ctx}/login" class="link-accent">Student login</a></div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
