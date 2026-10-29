<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Error" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<div class="error-page">
    <div class="code"><c:out value="${empty errorCode ? 500 : errorCode}"/></div>
    <h2 class="section-title my-3"><c:out value="${empty errorTitle ? 'Something went wrong' : errorTitle}"/></h2>
    <p class="text-muted"><c:out value="${empty errorMessage ? 'An unexpected error occurred. Please try again later.' : errorMessage}"/></p>
    <a href="${ctx}/" class="btn btn-primary">Back to home</a>
</div>
<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
