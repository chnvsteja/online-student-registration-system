<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Departments" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="departments" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Departments</h1><p>Academic departments offering courses.</p></div>
    <a class="btn btn-primary" href="${ctx}/admin/departments/new"><i class="fa-solid fa-plus me-1"></i>Add department</a></div>
<div class="card-portal">
<c:choose><c:when test="${empty departments}"><div class="empty-state"><i class="fa-solid fa-building-columns"></i><h5>No departments yet</h5><p class="mb-0">Add the first department to get started.</p></div></c:when>
<c:otherwise><div class="table-responsive"><table class="table table-portal js-table" data-page-size="10">
<thead><tr><th>Code</th><th>Name</th><th>Description</th><th>Status</th><th class="text-end">Actions</th></tr></thead><tbody>
<c:forEach items="${departments}" var="d"><tr>
    <td><strong><c:out value="${d.code}"/></strong></td><td><c:out value="${d.name}"/></td><td><c:out value="${d.description}"/></td>
    <td><span class="badge-status status-${d.active ? 'ACTIVE' : 'INACTIVE'}">${d.active ? 'Active' : 'Inactive'}</span></td>
    <td class="text-end text-nowrap">
        <a class="btn btn-sm btn-outline-brand" href="${ctx}/admin/departments/${d.id}" title="View courses and students"><i class="fa-solid fa-eye"></i></a>
        <a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/departments/${d.id}/edit" title="Edit"><i class="fa-solid fa-pen"></i></a>
        <form method="post" action="${ctx}/admin/departments/${d.id}/status" class="d-inline" data-confirm="${d.active ? 'Deactivate' : 'Activate'} department ${d.code}?" data-confirm-label="${d.active ? 'Deactivate' : 'Activate'}" data-confirm-class="${d.active ? 'btn-danger' : 'btn-success'}">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="active" value="${!d.active}">
            <button class="btn btn-sm ${d.active ? 'btn-outline-danger' : 'btn-outline-success'}" type="submit" title="${d.active ? 'Deactivate' : 'Activate'}"><i class="fa-solid fa-power-off"></i></button></form>
    </td></tr></c:forEach>
</tbody></table></div></c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
