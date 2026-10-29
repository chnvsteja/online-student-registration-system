<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Common header. Pages set (request scope): pageTitle, section ("student" | "admin" | none), active (menu key). --%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="robots" content="noindex, nofollow">
    <title><c:out value="${empty pageTitle ? 'Welcome' : pageTitle}"/> | <c:out value="${collegeName}"/> <c:out value="${portalName}"/></title>
    <link rel="icon" type="image/png" href="${ctx}/resources/images/logo.png">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Open+Sans:wght@400;600;700&amp;family=Playfair+Display:wght@500;600&amp;display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/resources/css/portal.css">
</head>
<body>
<a class="skip-link" href="#content">Skip to main content</a>
<c:set var="u" value="${sessionScope.sessionUser}"/>

<header class="portal-navbar d-flex align-items-center justify-content-between">
    <a href="${ctx}/" class="d-flex align-items-center text-decoration-none" aria-label="<c:out value='${collegeName}'/> - home">
        <img src="${ctx}/resources/images/logo.png" class="portal-logo" alt="<c:out value='${collegeName}'/> <c:out value='${portalName}'/>">
    </a>
    <div class="d-flex align-items-center gap-3">
        <c:if test="${not empty u}">
            <span class="d-none d-md-inline small text-muted">
                <i class="fa-solid fa-circle-user me-1"></i>
                <strong><c:out value="${u.displayName}"/></strong>
                <c:if test="${u.role == 'STUDENT'}">&middot; Reg. No. <strong><c:out value="${u.identifier}"/></strong></c:if>
                <c:if test="${u.role == 'ADMIN'}">&middot; Administrator</c:if>
            </span>
        </c:if>
        <button class="menu-toggle" type="button" data-bs-toggle="offcanvas" data-bs-target="#mainMenu"
                aria-controls="mainMenu" aria-label="Open navigation menu">
            <i class="fa-solid fa-bars" aria-hidden="true"></i>
        </button>
    </div>
</header>

<div class="offcanvas offcanvas-end" tabindex="-1" id="mainMenu" aria-labelledby="mainMenuLabel">
    <div class="offcanvas-header">
        <h5 class="offcanvas-title" id="mainMenuLabel"><c:out value="${collegeName}"/> Portal</h5>
        <button type="button" class="btn-close" data-bs-dismiss="offcanvas" aria-label="Close menu"></button>
    </div>
    <div class="offcanvas-body p-0">
        <jsp:include page="/WEB-INF/views/common/nav-links.jsp"/>
    </div>
</div>

<c:choose>
    <c:when test="${section == 'admin' || section == 'student'}">
        <div class="portal-shell">
            <aside class="portal-sidebar d-none d-lg-block" aria-label="Section navigation">
                <jsp:include page="/WEB-INF/views/common/nav-links.jsp"/>
            </aside>
            <main id="content" class="portal-main">
    </c:when>
    <c:otherwise>
        <main id="content" class="container public-main">
    </c:otherwise>
</c:choose>

<%-- Flash and inline messages --%>
<c:if test="${not empty success}">
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        <i class="fa-solid fa-circle-check me-2" aria-hidden="true"></i><c:out value="${success}"/>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
</c:if>
<c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        <i class="fa-solid fa-triangle-exclamation me-2" aria-hidden="true"></i><c:out value="${error}"/>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
</c:if>
<c:if test="${not empty errors.global}">
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        <i class="fa-solid fa-triangle-exclamation me-2" aria-hidden="true"></i><c:out value="${errors.global}"/>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
</c:if>
