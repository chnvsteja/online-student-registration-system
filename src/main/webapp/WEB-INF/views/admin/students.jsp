<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Students" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="students" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Students</h1><p>Search, filter and manage student accounts.</p></div>
    <a class="btn btn-outline-brand" href="${ctx}/admin/students/export?${qs}"><i class="fa-solid fa-file-csv me-1"></i>Export CSV</a></div>
<div class="card-portal mb-3"><div class="card-body-portal">
<form method="get" action="${ctx}/admin/students" class="row g-2 align-items-end">
    <div class="col-lg-3"><label class="form-label" for="q">Search</label><input type="search" class="form-control" id="q" name="q" placeholder="Name, reg. no. or email" value="<c:out value='${q}'/>"></div>
    <div class="col-lg-3"><label class="form-label" for="departmentId">Department</label>
        <select class="form-select" id="departmentId" name="departmentId"><option value="">All departments</option>
        <c:forEach items="${departments}" var="d"><option value="${d.id}" ${departmentId == d.id ? 'selected' : ''}><c:out value="${d.name}"/></option></c:forEach></select></div>
    <div class="col-lg-2"><label class="form-label" for="program">Program</label><input type="text" class="form-control" id="program" name="program" placeholder="e.g. B.Tech" value="<c:out value='${program}'/>"></div>
    <div class="col-lg-2"><label class="form-label" for="status">Status</label>
        <select class="form-select" id="status" name="status"><option value="">Any</option>
        <option value="ACTIVE" ${status == 'ACTIVE' ? 'selected' : ''}>Active</option><option value="INACTIVE" ${status == 'INACTIVE' ? 'selected' : ''}>Inactive</option></select></div>
    <div class="col-lg-2 d-flex gap-2"><button class="btn btn-primary" type="submit">Filter</button><a class="btn btn-outline-secondary" href="${ctx}/admin/students">Reset</a></div>
</form></div></div>
<div class="card-portal">
<c:choose><c:when test="${result.total == 0}"><div class="empty-state"><i class="fa-solid fa-user-graduate"></i><h5>No students found</h5><p class="mb-0">Try changing your search or filters.</p></div></c:when>
<c:otherwise>
<div class="table-responsive"><table class="table table-portal">
<thead><tr><th>Reg. No.</th><th>Name</th><th>Email</th><th>Department</th><th>Program</th><th>Sem</th><th>Status</th><th class="text-end">Actions</th></tr></thead><tbody>
<c:forEach items="${result.items}" var="s"><tr>
    <td><strong><c:out value="${s.registrationNumber}"/></strong></td><td><c:out value="${s.fullName}"/></td><td><c:out value="${s.email}"/></td>
    <td><c:out value="${s.department.code}"/></td><td><c:out value="${s.program}"/></td><td>${s.currentSemester}</td>
    <td><span class="badge-status status-${s.active ? 'ACTIVE' : 'INACTIVE'}">${s.active ? 'Active' : 'Inactive'}</span></td>
    <td class="text-end text-nowrap">
        <a class="btn btn-sm btn-outline-brand" href="${ctx}/admin/students/${s.id}" title="View"><i class="fa-solid fa-eye"></i></a>
        <a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/students/${s.id}/edit" title="Edit"><i class="fa-solid fa-pen"></i></a>
        <form method="post" action="${ctx}/admin/students/${s.id}/status" class="d-inline" data-confirm="${s.active ? 'Deactivate' : 'Activate'} the account of ${s.registrationNumber}?" data-confirm-label="${s.active ? 'Deactivate' : 'Activate'}" data-confirm-class="${s.active ? 'btn-danger' : 'btn-success'}">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="active" value="${!s.active}"><input type="hidden" name="back" value="list">
            <button class="btn btn-sm ${s.active ? 'btn-outline-danger' : 'btn-outline-success'}" type="submit" title="${s.active ? 'Deactivate' : 'Activate'}"><i class="fa-solid ${s.active ? 'fa-user-slash' : 'fa-user-check'}"></i></button></form>
    </td></tr></c:forEach>
</tbody></table></div>
<c:set var="pageUrl" value="${ctx}/admin/students" scope="request"/>
<jsp:include page="/WEB-INF/views/common/pagination.jsp"/>
</c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
