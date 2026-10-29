<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Announcement" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="announcements" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<c:choose><c:when test="${empty announcement}"><c:set var="formAction" value="${ctx}/admin/announcements/new"/></c:when><c:otherwise><c:set var="formAction" value="${ctx}/admin/announcements/${announcement.id}/edit"/></c:otherwise></c:choose>
<div class="page-header"><div><h1 class="section-title">${empty announcement ? 'New Announcement' : 'Edit Announcement'}</h1></div></div>
<div class="card-portal form-card wide" style="margin:0">
<form method="post" action="${formAction}" class="needs-validation" novalidate>
    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
    <div class="mb-3"><label class="form-label" for="title">Title *</label><input type="text" class="form-control ${not empty errors.title ? 'is-invalid' : ''}" id="title" name="title" minlength="3" maxlength="200" required value="<c:out value='${form.title}'/>"><div class="invalid-feedback"><c:out value="${empty errors.title ? 'Title is required.' : errors.title}"/></div></div>
    <div class="mb-3"><label class="form-label" for="message">Message *</label><textarea class="form-control ${not empty errors.message ? 'is-invalid' : ''}" id="message" name="message" rows="5" maxlength="5000" required><c:out value="${form.message}"/></textarea><div class="invalid-feedback"><c:out value="${empty errors.message ? 'Message is required.' : errors.message}"/></div></div>
    <div class="row g-3 mb-3">
        <div class="col-md-6"><label class="form-label" for="publishDate">Publication date *</label><input type="date" class="form-control ${not empty errors.publishDate ? 'is-invalid' : ''}" id="publishDate" name="publishDate" required value="<c:out value='${form.publishDate}'/>"><div class="invalid-feedback"><c:out value="${empty errors.publishDate ? 'Required.' : errors.publishDate}"/></div></div>
        <div class="col-md-6"><label class="form-label" for="expiryDate">Expiry date (optional)</label><input type="date" class="form-control ${not empty errors.expiryDate ? 'is-invalid' : ''}" id="expiryDate" name="expiryDate" value="<c:out value='${form.expiryDate}'/>"><div class="invalid-feedback"><c:out value="${errors.expiryDate}"/></div></div>
    </div>
    <div class="form-check mb-4"><input class="form-check-input" type="checkbox" id="published" name="published" ${form.published == 'on' ? 'checked' : ''}><label class="form-check-label" for="published">Published (visible to students within the date range)</label></div>
    <div class="d-flex gap-2"><button class="btn btn-primary" type="submit" data-loading-text="Saving...">Save</button><a class="btn btn-outline-secondary" href="${ctx}/admin/announcements">Cancel</a></div>
</form></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
