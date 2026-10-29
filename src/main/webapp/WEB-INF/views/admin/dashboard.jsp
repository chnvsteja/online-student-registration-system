<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Admin Dashboard" scope="request"/>
<c:set var="section" value="admin" scope="request"/>
<c:set var="active" value="dashboard" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="page-header"><div><h1 class="section-title">Administrator Dashboard</h1><p>Live figures from the database.</p></div></div>
<div class="row g-3 mb-4">
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card"><div class="stat-icon"><i class="fa-solid fa-user-graduate"></i></div><div><div class="stat-value">${stats.totalStudents}</div><div class="stat-label">Registered students</div></div></div></div>
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card good"><div class="stat-icon"><i class="fa-solid fa-user-check"></i></div><div><div class="stat-value">${stats.activeStudents}</div><div class="stat-label">Active students</div></div></div></div>
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card accent"><div class="stat-icon"><i class="fa-solid fa-building-columns"></i></div><div><div class="stat-value">${stats.totalDepartments}</div><div class="stat-label">Departments</div></div></div></div>
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card"><div class="stat-icon"><i class="fa-solid fa-book-open"></i></div><div><div class="stat-value">${stats.totalCourses}</div><div class="stat-label">Courses</div></div></div></div>
    <div class="col-sm-6 col-xl-4"><a href="${ctx}/admin/enrollments?status=PENDING" class="text-decoration-none text-reset"><div class="card-portal stat-card warn"><div class="stat-icon"><i class="fa-solid fa-hourglass-half"></i></div><div><div class="stat-value">${stats.pendingEnrollments}</div><div class="stat-label">Pending requests</div></div></div></a></div>
    <div class="col-sm-6 col-xl-4"><a href="${ctx}/admin/enrollments?status=APPROVED" class="text-decoration-none text-reset"><div class="card-portal stat-card good"><div class="stat-icon"><i class="fa-solid fa-circle-check"></i></div><div><div class="stat-value">${stats.approvedEnrollments}</div><div class="stat-label">Approved enrollments</div></div></div></a></div>
    <div class="col-sm-6 col-xl-4"><a href="${ctx}/admin/enrollments?status=REJECTED" class="text-decoration-none text-reset"><div class="card-portal stat-card bad"><div class="stat-icon"><i class="fa-solid fa-circle-xmark"></i></div><div><div class="stat-value">${stats.rejectedEnrollments}</div><div class="stat-label">Rejected enrollments</div></div></div></a></div>
</div>
<div class="row g-4">
    <div class="col-xl-6"><div class="card-portal">
        <div class="card-header-portal"><span>Recent student registrations</span><a href="${ctx}/admin/students" class="small">View all</a></div>
        <c:choose><c:when test="${empty stats.recentStudents}"><div class="empty-state"><i class="fa-solid fa-user-graduate"></i><h5>No students yet</h5></div></c:when>
        <c:otherwise><div class="table-responsive"><table class="table table-portal"><thead><tr><th>Reg. No.</th><th>Name</th><th>Department</th><th>Date</th></tr></thead><tbody>
        <c:forEach items="${stats.recentStudents}" var="s"><tr>
            <td><a href="${ctx}/admin/students/${s.id}"><c:out value="${s.registrationNumber}"/></a></td><td><c:out value="${s.fullName}"/></td>
            <td><c:out value="${s.department.code}"/></td><td><fmt:formatDate value="${s.createdAt}" pattern="dd MMM yyyy"/></td></tr></c:forEach>
        </tbody></table></div></c:otherwise></c:choose>
    </div></div>
    <div class="col-xl-6"><div class="card-portal">
        <div class="card-header-portal"><span>Recent enrollment requests</span><a href="${ctx}/admin/enrollments" class="small">View all</a></div>
        <c:choose><c:when test="${empty stats.recentEnrollments}"><div class="empty-state"><i class="fa-solid fa-clipboard-check"></i><h5>No requests yet</h5></div></c:when>
        <c:otherwise><div class="table-responsive"><table class="table table-portal"><thead><tr><th>Student</th><th>Course</th><th>Status</th><th>Requested</th></tr></thead><tbody>
        <c:forEach items="${stats.recentEnrollments}" var="e"><tr>
            <td><a href="${ctx}/admin/enrollments/${e.id}"><c:out value="${e.student.fullName}"/></a></td><td><c:out value="${e.course.code}"/></td>
            <td><span class="badge-status status-${e.status}">${e.status.label}</span></td><td><fmt:formatDate value="${e.requestedAt}" pattern="dd MMM yyyy"/></td></tr></c:forEach>
        </tbody></table></div></c:otherwise></c:choose>
    </div></div>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
