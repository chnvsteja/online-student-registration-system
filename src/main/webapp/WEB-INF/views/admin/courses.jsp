<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Courses" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="courses" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Courses</h1><p>Manage courses, capacity and enrollment deadlines.</p></div>
    <a class="btn btn-primary" href="${ctx}/admin/courses/new"><i class="fa-solid fa-plus me-1"></i>Add course</a></div>
<div class="card-portal">
<c:choose><c:when test="${empty courses}"><div class="empty-state"><i class="fa-solid fa-book-open"></i><h5>No courses yet</h5><p class="mb-0">Add a department first, then add courses.</p></div></c:when>
<c:otherwise><div class="table-responsive"><table class="table table-portal js-table" data-page-size="10">
<thead><tr><th>Code</th><th>Title</th><th>Department</th><th>Cr.</th><th>Sem</th><th>Year</th><th>Seats</th><th>Deadline</th><th>Status</th><th class="text-end">Actions</th></tr></thead><tbody>
<c:forEach items="${courses}" var="c"><tr>
    <td><strong><c:out value="${c.code}"/></strong></td><td><c:out value="${c.title}"/></td><td><c:out value="${c.department.code}"/></td>
    <td>${c.credits}</td><td>${c.semester}</td><td><c:out value="${c.academicYear}"/></td><td>${c.seatsTaken} / ${c.capacity}</td>
    <td><fmt:formatDate value="${c.enrollmentDeadline}" pattern="dd MMM yyyy"/></td>
    <td><span class="badge-status status-${c.active ? 'ACTIVE' : 'INACTIVE'}">${c.active ? 'Active' : 'Inactive'}</span></td>
    <td class="text-end text-nowrap">
        <a class="btn btn-sm btn-outline-brand" href="${ctx}/admin/courses/${c.id}" title="View enrolled students"><i class="fa-solid fa-eye"></i></a>
        <a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/courses/${c.id}/edit" title="Edit"><i class="fa-solid fa-pen"></i></a>
        <form method="post" action="${ctx}/admin/courses/${c.id}/status" class="d-inline" data-confirm="${c.active ? 'Deactivate' : 'Activate'} course ${c.code}?" data-confirm-label="${c.active ? 'Deactivate' : 'Activate'}" data-confirm-class="${c.active ? 'btn-danger' : 'btn-success'}">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="active" value="${!c.active}">
            <button class="btn btn-sm ${c.active ? 'btn-outline-danger' : 'btn-outline-success'}" type="submit" title="${c.active ? 'Deactivate' : 'Activate'}"><i class="fa-solid fa-power-off"></i></button></form>
    </td></tr></c:forEach>
</tbody></table></div></c:otherwise></c:choose>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
