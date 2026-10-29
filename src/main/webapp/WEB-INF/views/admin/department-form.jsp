<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Department" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="departments" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">${empty department ? 'Add Department' : 'Edit Department'}</h1></div></div>
<c:choose><c:when test="${empty department}"><c:set var="formAction" value="${ctx}/admin/departments/new"/></c:when><c:otherwise><c:set var="formAction" value="${ctx}/admin/departments/${department.id}/edit"/></c:otherwise></c:choose>
<div class="card-portal form-card" style="margin:0">
<form method="post" action="${formAction}" class="needs-validation" novalidate>
    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
    <div class="mb-3"><label class="form-label" for="code">Code *</label><input type="text" class="form-control ${not empty errors.code ? 'is-invalid' : ''}" id="code" name="code" maxlength="20" pattern="[A-Za-z0-9][A-Za-z0-9-]{1,19}" style="text-transform:uppercase" required value="<c:out value='${form.code}'/>"><div class="invalid-feedback"><c:out value="${empty errors.code ? 'Use 2-20 letters, digits or hyphen.' : errors.code}"/></div></div>
    <div class="mb-3"><label class="form-label" for="name">Name *</label><input type="text" class="form-control ${not empty errors.name ? 'is-invalid' : ''}" id="name" name="name" maxlength="120" minlength="3" required value="<c:out value='${form.name}'/>"><div class="invalid-feedback"><c:out value="${empty errors.name ? 'Name is required (3-120 characters).' : errors.name}"/></div></div>
    <div class="mb-3"><label class="form-label" for="description">Description</label><textarea class="form-control ${not empty errors.description ? 'is-invalid' : ''}" id="description" name="description" rows="3" maxlength="500"><c:out value="${form.description}"/></textarea><div class="invalid-feedback"><c:out value="${errors.description}"/></div></div>
    <div class="d-flex gap-2"><button class="btn btn-primary" type="submit" data-loading-text="Saving...">Save</button><a class="btn btn-outline-secondary" href="${ctx}/admin/departments">Cancel</a></div>
</form></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
