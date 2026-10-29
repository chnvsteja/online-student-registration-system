<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Department Details" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="departments" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title"><c:out value="${department.name}"/></h1><p><c:out value="${department.code}"/> &middot; <span class="badge-status status-${department.active ? 'ACTIVE' : 'INACTIVE'}">${department.active ? 'Active' : 'Inactive'}</span></p></div>
    <a class="btn btn-outline-secondary" href="${ctx}/admin/departments"><i class="fa-solid fa-arrow-left me-1"></i>Back</a></div>
<c:if test="${not empty department.description}"><p class="text-muted"><c:out value="${department.description}"/></p></c:if>
<div class="row g-4">
<div class="col-xl-6"><div class="card-portal"><div class="card-header-portal"><span>Courses (${courses.size()})</span></div>
    <c:choose><c:when test="${empty courses}"><div class="empty-state"><i class="fa-solid fa-book-open"></i><h5>No courses</h5></div></c:when>
    <c:otherwise><div class="table-responsive"><table class="table table-portal"><thead><tr><th>Code</th><th>Title</th><th>Sem</th><th>Seats</th><th>Status</th></tr></thead><tbody>
    <c:forEach items="${courses}" var="c"><tr><td><a href="${ctx}/admin/courses/${c.id}"><c:out value="${c.code}"/></a></td><td><c:out value="${c.title}"/></td><td>${c.semester}</td><td>${c.seatsTaken}/${c.capacity}</td>
        <td><span class="badge-status status-${c.active ? 'ACTIVE' : 'INACTIVE'}">${c.active ? 'Active' : 'Inactive'}</span></td></tr></c:forEach></tbody></table></div></c:otherwise></c:choose></div></div>
<div class="col-xl-6"><div class="card-portal"><div class="card-header-portal"><span>Students (${students.size()})</span></div>
    <c:choose><c:when test="${empty students}"><div class="empty-state"><i class="fa-solid fa-user-graduate"></i><h5>No students</h5></div></c:when>
    <c:otherwise><div class="table-responsive"><table class="table table-portal"><thead><tr><th>Reg. No.</th><th>Name</th><th>Sem</th><th>Status</th></tr></thead><tbody>
    <c:forEach items="${students}" var="s"><tr><td><a href="${ctx}/admin/students/${s.id}"><c:out value="${s.registrationNumber}"/></a></td><td><c:out value="${s.fullName}"/></td><td>${s.currentSemester}</td>
        <td><span class="badge-status status-${s.active ? 'ACTIVE' : 'INACTIVE'}">${s.active ? 'Active' : 'Inactive'}</span></td></tr></c:forEach></tbody></table></div></c:otherwise></c:choose></div></div>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
