<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Access denied" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="error-page">
    <div class="code">403</div>
    <h2 class="section-title my-3">Access denied</h2>
    <p class="text-muted">You do not have permission to open this page.</p>
    <a href="${ctx}/" class="btn btn-primary">Back to home</a>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
