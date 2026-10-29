<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Help and Contact" scope="request"/>
<c:set var="active" value="help" scope="request"/>
<c:if test="${not empty sessionScope.sessionUser}"><c:set var="section" value="${sessionScope.sessionUser.role == 'ADMIN' ? 'admin' : 'student'}" scope="request"/></c:if>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<h1 class="page-title">Help &amp; Contact</h1>
<div class="row g-4">
    <div class="col-lg-7">
        <div class="card-portal"><div class="card-body-portal">
            <h5 class="mb-3">Frequently asked questions</h5>
            <div class="accordion" id="faq">
                <div class="accordion-item"><h2 class="accordion-header"><button class="accordion-button" type="button" data-bs-toggle="collapse" data-bs-target="#f1">How do I register?</button></h2>
                    <div id="f1" class="accordion-collapse collapse show" data-bs-parent="#faq"><div class="accordion-body">Open <a href="${ctx}/register">Student Registration</a>, fill in all fields and submit. Your registration number is shown after success.</div></div></div>
                <div class="accordion-item"><h2 class="accordion-header"><button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#f2">How do I enroll in a course?</button></h2>
                    <div id="f2" class="accordion-collapse collapse" data-bs-parent="#faq"><div class="accordion-body">Log in, open <em>Browse Courses</em> and press Enroll on a course for your semester. The request stays Pending until an administrator approves it.</div></div></div>
                <div class="accordion-item"><h2 class="accordion-header"><button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#f3">Can I cancel an enrollment?</button></h2>
                    <div id="f3" class="accordion-collapse collapse" data-bs-parent="#faq"><div class="accordion-body">Yes, pending requests and approved enrollments can be cancelled from <em>My Enrollments</em> until the course's enrollment deadline.</div></div></div>
                <div class="accordion-item"><h2 class="accordion-header"><button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#f4">I forgot my password.</button></h2>
                    <div id="f4" class="accordion-collapse collapse" data-bs-parent="#faq"><div class="accordion-body">Contact the administration office below; an administrator can set a new password for you.</div></div></div>
            </div>
        </div></div>
    </div>
    <div class="col-lg-5">
        <div class="card-portal"><div class="card-body-portal">
            <h5 class="mb-3">Contact the administration</h5>
            <p><i class="fa-solid fa-building-columns me-2 text-muted"></i><c:out value="${collegeFullName}"/></p>
            <p><i class="fa-solid fa-location-dot me-2 text-muted"></i><c:out value="${contactAddress}"/></p>
            <p><i class="fa-solid fa-phone me-2 text-muted"></i><c:out value="${contactPhone}"/></p>
            <p class="mb-0"><i class="fa-solid fa-envelope me-2 text-muted"></i><a href="mailto:<c:out value='${contactEmail}'/>"><c:out value="${contactEmail}"/></a></p>
        </div></div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
