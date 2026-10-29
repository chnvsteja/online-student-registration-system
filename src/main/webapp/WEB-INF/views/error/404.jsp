<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Page not found" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="error-page">
    <div class="code">404</div>
    <h2 class="section-title my-3">Page not found</h2>
    <p class="text-muted">The page you are looking for does not exist or has been moved.</p>
    <a href="${ctx}/" class="btn btn-primary">Back to home</a>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
