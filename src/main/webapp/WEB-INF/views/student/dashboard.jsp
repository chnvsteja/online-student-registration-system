<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Dashboard" scope="request"/>
<c:set var="section" value="student" scope="request"/>
<c:set var="active" value="dashboard" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="page-header">
    <div><h1 class="section-title">Welcome, <c:out value="${student.firstName}"/>!</h1>
    <p>Registration No. <strong><c:out value="${student.registrationNumber}"/></strong></p></div>
    <a href="${ctx}/student/courses" class="btn btn-primary"><i class="fa-solid fa-plus me-1"></i>Browse courses</a>
</div>

<div class="row g-3 mb-4">
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card"><div class="stat-icon"><i class="fa-solid fa-building-columns"></i></div>
        <div><div class="stat-value fs-6"><c:out value="${student.department.name}"/></div><div class="stat-label">Department</div></div></div></div>
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card accent"><div class="stat-icon"><i class="fa-solid fa-graduation-cap"></i></div>
        <div><div class="stat-value fs-6"><c:out value="${student.program}"/></div><div class="stat-label">Program &middot; Semester ${student.currentSemester}</div></div></div></div>
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card good"><div class="stat-icon"><i class="fa-solid fa-circle-check"></i></div>
        <div><div class="stat-value">${approved.size()}</div><div class="stat-label">Enrolled courses</div></div></div></div>
    <div class="col-sm-6 col-xl-3"><div class="card-portal stat-card warn"><div class="stat-icon"><i class="fa-solid fa-hourglass-half"></i></div>
        <div><div class="stat-value">${pendingCount}</div><div class="stat-label">Pending requests</div></div></div></div>
</div>

<div class="row g-4">
    <div class="col-xl-7">
        <div class="card-portal mb-4">
            <div class="card-header-portal"><span>Registration status</span>
                <span class="badge-status status-ACTIVE">Account active</span></div>
            <div class="card-body-portal">
                <dl class="detail-grid mb-0">
                    <div><dt>Name</dt><dd><c:out value="${student.fullName}"/></dd></div>
                    <div><dt>Email</dt><dd><c:out value="${student.email}"/></dd></div>
                    <div><dt>Academic year</dt><dd><c:out value="${student.academicYear}"/></dd></div>
                    <div><dt>Registered on</dt><dd><fmt:formatDate value="${student.createdAt}" pattern="dd MMM yyyy"/></dd></div>
                </dl>
            </div>
        </div>

        <div class="card-portal mb-4">
            <div class="card-header-portal"><span>Enrolled courses</span><a href="${ctx}/student/enrollments" class="small">View all</a></div>
            <c:choose>
            <c:when test="${empty approved}"><div class="empty-state"><i class="fa-regular fa-bookmark"></i><h5>No approved enrollments yet</h5><p class="mb-0">Approved courses will appear here.</p></div></c:when>
            <c:otherwise>
            <div class="table-responsive"><table class="table table-portal">
                <thead><tr><th>Code</th><th>Title</th><th>Credits</th><th>Approved on</th></tr></thead><tbody>
                <c:forEach items="${approved}" var="e"><tr>
                    <td><strong><c:out value="${e.course.code}"/></strong></td><td><c:out value="${e.course.title}"/></td>
                    <td>${e.course.credits}</td><td><fmt:formatDate value="${e.decidedAt}" pattern="dd MMM yyyy"/></td></tr></c:forEach>
                </tbody></table></div>
            </c:otherwise></c:choose>
        </div>

        <div class="card-portal">
            <div class="card-header-portal"><span>Courses you can enroll in</span><a href="${ctx}/student/courses" class="small">All courses</a></div>
            <c:choose>
            <c:when test="${empty eligibleCourses}"><div class="empty-state"><i class="fa-regular fa-folder-open"></i><h5>No open courses for your semester</h5><p class="mb-0">Check back later.</p></div></c:when>
            <c:otherwise>
            <div class="table-responsive"><table class="table table-portal">
                <thead><tr><th>Code</th><th>Title</th><th>Seats left</th><th>Deadline</th><th></th></tr></thead><tbody>
                <c:forEach items="${eligibleCourses}" var="v"><tr>
                    <td><strong><c:out value="${v.course.code}"/></strong></td><td><c:out value="${v.course.title}"/></td>
                    <td>${v.course.seatsAvailable}</td><td><fmt:formatDate value="${v.course.enrollmentDeadline}" pattern="dd MMM yyyy"/></td>
                    <td class="text-end">
                        <form method="post" action="${ctx}/student/enroll" class="d-inline" data-confirm="Request enrollment in ${v.course.code}?" data-confirm-label="Enroll">
                            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                            <input type="hidden" name="courseId" value="${v.course.id}">
                            <button class="btn btn-sm btn-primary" type="submit">Enroll</button>
                        </form></td></tr></c:forEach>
                </tbody></table></div>
            </c:otherwise></c:choose>
        </div>
    </div>

    <div class="col-xl-5">
        <div class="card-portal mb-4">
            <div class="card-header-portal"><span><i class="fa-solid fa-bell me-2 text-muted"></i>Registration notifications</span></div>
            <div class="card-body-portal">
                <c:choose>
                <c:when test="${empty notifications and pendingCount == 0}"><p class="text-muted mb-0">No new notifications.</p></c:when>
                <c:otherwise>
                    <c:if test="${pendingCount > 0}"><div class="notice-item"><i class="fa-solid fa-hourglass-half text-warning"></i><div>You have <strong>${pendingCount}</strong> enrollment request(s) awaiting approval.</div></div></c:if>
                    <c:forEach items="${notifications}" var="n">
                        <div class="notice-item">
                            <c:choose><c:when test="${n.status == 'APPROVED'}"><i class="fa-solid fa-circle-check text-success"></i></c:when><c:otherwise><i class="fa-solid fa-circle-xmark text-danger"></i></c:otherwise></c:choose>
                            <div><strong><c:out value="${n.course.code}"/></strong> was <span class="badge-status status-${n.status}">${n.status.label}</span>
                                <div class="small text-muted"><fmt:formatDate value="${n.decidedAt}" pattern="dd MMM yyyy, hh:mm a"/></div>
                                <c:if test="${not empty n.remarks}"><div class="small">Remarks: <c:out value="${n.remarks}"/></div></c:if></div>
                        </div>
                    </c:forEach>
                </c:otherwise></c:choose>
            </div>
        </div>

        <div class="card-portal">
            <div class="card-header-portal"><span><i class="fa-solid fa-bullhorn me-2 text-muted"></i>Announcements</span><a href="${ctx}/student/announcements" class="small">View all</a></div>
            <div class="card-body-portal">
                <c:choose>
                <c:when test="${empty announcements}"><p class="text-muted mb-0">There are no announcements.</p></c:when>
                <c:otherwise><c:forEach items="${announcements}" var="a" end="2">
                    <div class="announcement"><h6><c:out value="${a.title}"/></h6>
                        <div class="meta"><fmt:formatDate value="${a.publishDate}" pattern="dd MMM yyyy"/></div>
                        <p><c:out value="${a.message}"/></p></div>
                </c:forEach></c:otherwise></c:choose>
            </div>
        </div>
    </div>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
