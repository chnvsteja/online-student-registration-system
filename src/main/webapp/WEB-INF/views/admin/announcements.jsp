<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Announcements" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="announcements" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Announcements</h1><p>Notices shown to students on their dashboard.</p></div>
    <a class="btn btn-primary" href="${ctx}/admin/announcements/new"><i class="fa-solid fa-plus me-1"></i>New announcement</a></div>
<div class="card-portal">
<c:choose><c:when test="${empty announcements}"><div class="empty-state"><i class="fa-solid fa-bullhorn"></i><h5>No announcements yet</h5></div></c:when>
<c:otherwise><div class="table-responsive"><table class="table table-portal js-table" data-page-size="10">
<thead><tr><th>Title</th><th>Publish</th><th>Expiry</th><th>State</th><th class="text-end">Actions</th></tr></thead><tbody>
<c:forEach items="${announcements}" var="a"><tr>
    <td><strong><c:out value="${a.title}"/></strong></td>
    <td><fmt:formatDate value="${a.publishDate}" pattern="dd MMM yyyy"/></td>
    <td><c:choose><c:when test="${empty a.expiryDate}">&mdash;</c:when><c:otherwise><fmt:formatDate value="${a.expiryDate}" pattern="dd MMM yyyy"/></c:otherwise></c:choose></td>
    <td><c:choose>
        <c:when test="${!a.published}"><span class="badge-status status-CANCELLED">Unpublished</span></c:when>
        <c:when test="${not empty a.expiryDate and a.expiryDate.before(today)}"><span class="badge-status status-REJECTED">Expired</span></c:when>
        <c:when test="${a.publishDate.after(today)}"><span class="badge-status status-OPEN">Scheduled</span></c:when>
        <c:otherwise><span class="badge-status status-ACTIVE">Live</span></c:otherwise></c:choose></td>
    <td class="text-end text-nowrap">
        <a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/announcements/${a.id}/edit" title="Edit"><i class="fa-solid fa-pen"></i></a>
        <form method="post" action="${ctx}/admin/announcements/${a.id}/publish" class="d-inline" data-confirm="${a.published ? 'Unpublish' : 'Publish'} this announcement?" data-confirm-label="${a.published ? 'Unpublish' : 'Publish'}">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="published" value="${!a.published}">
            <button class="btn btn-sm btn-outline-brand" type="submit">${a.published ? 'Unpublish' : 'Publish'}</button></form></td></tr></c:forEach>
</tbody></table></div></c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
