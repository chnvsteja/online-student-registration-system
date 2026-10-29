<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Home" scope="request"/>
<c:set var="active" value="home" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<section class="hero mb-4">
    <h1>Welcome to <c:out value="${collegeFullName}"/></h1>
    <p class="lead mt-3">Register online, choose your courses for the semester and track the approval of every request from one place.</p>
    <div class="d-flex flex-wrap gap-2 mt-4">
        <a class="btn btn-light btn-lg" href="${ctx}/register"><i class="fa-solid fa-user-plus me-2"></i>Student Registration</a>
        <a class="btn btn-outline-light btn-lg" href="${ctx}/login"><i class="fa-solid fa-right-to-bracket me-2"></i>Student Login</a>
        <a class="btn btn-outline-light btn-lg" href="${ctx}/courses"><i class="fa-solid fa-book-open me-2"></i>Available Courses</a>
        <a class="btn btn-outline-light btn-lg" href="${ctx}/admin/login"><i class="fa-solid fa-user-shield me-2"></i>Administrator Login</a>
    </div>
</section>

<div class="row g-3 mb-4">
    <div class="col-sm-6 col-lg-3"><div class="card-portal stat-card"><div class="stat-icon"><i class="fa-solid fa-book-open"></i></div>
        <div><div class="stat-value">${openCourseCount}</div><div class="stat-label">Courses open</div></div></div></div>
    <div class="col-sm-6 col-lg-3"><div class="card-portal stat-card accent"><div class="stat-icon"><i class="fa-solid fa-building-columns"></i></div>
        <div><div class="stat-value">${departmentCount}</div><div class="stat-label">Departments</div></div></div></div>
</div>

<h2 class="section-title mb-3">How it works</h2>
<div class="row g-3 mb-4">
    <div class="col-md-4"><div class="card-portal feature-card"><span class="step-number">1</span><h5>Register</h5><p class="mb-0 text-muted">Create your student account. A registration number is generated for you instantly.</p></div></div>
    <div class="col-md-4"><div class="card-portal feature-card"><span class="step-number">2</span><h5>Choose courses</h5><p class="mb-0 text-muted">Browse open courses for your semester and request enrollment before the deadline.</p></div></div>
    <div class="col-md-4"><div class="card-portal feature-card"><span class="step-number">3</span><h5>Get approved</h5><p class="mb-0 text-muted">Administrators approve or reject each request. You see the status and remarks online.</p></div></div>
</div>

<c:if test="${not empty announcements}">
<h2 class="section-title mb-3">Latest announcements</h2>
<c:forEach items="${announcements}" var="a">
    <div class="announcement">
        <h6><c:out value="${a.title}"/></h6>
        <div class="meta">Published <fmt:formatDate value="${a.publishDate}" pattern="dd MMM yyyy"/></div>
        <p><c:out value="${a.message}"/></p>
    </div>
</c:forEach>
</c:if>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
