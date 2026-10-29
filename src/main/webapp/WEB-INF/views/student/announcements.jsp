<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Announcements" scope="request"/>
<c:set var="section" value="student" scope="request"/>
<c:set var="active" value="announcements" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="page-header"><div><h1 class="section-title">Announcements</h1><p>Notices published by the college.</p></div></div>
<div class="card-portal"><div class="card-body-portal">
<c:choose>
<c:when test="${empty announcements}"><div class="empty-state"><i class="fa-solid fa-bullhorn"></i><h5>No active announcements</h5></div></c:when>
<c:otherwise><c:forEach items="${announcements}" var="a">
    <div class="announcement"><h6><c:out value="${a.title}"/></h6>
        <div class="meta">Published <fmt:formatDate value="${a.publishDate}" pattern="dd MMM yyyy"/>
            <c:if test="${not empty a.expiryDate}"> &middot; Valid until <fmt:formatDate value="${a.expiryDate}" pattern="dd MMM yyyy"/></c:if></div>
        <p><c:out value="${a.message}"/></p></div>
</c:forEach></c:otherwise></c:choose>
</div></div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
