<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Server-side pagination. Needs request attributes: result (PageResult), pageUrl, qs (encoded filters). --%>
<c:set var="start" value="${result.page - 2 < 1 ? 1 : result.page - 2}"/>
<c:set var="end" value="${start + 4 > result.totalPages ? result.totalPages : start + 4}"/>
<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 px-3 py-3">
    <span class="small text-muted">
        <c:choose>
            <c:when test="${result.total == 0}">No records</c:when>
            <c:otherwise>Showing ${result.from}&ndash;${result.to} of ${result.total}</c:otherwise>
        </c:choose>
    </span>
    <c:if test="${result.totalPages > 1}">
        <nav aria-label="Pagination">
            <ul class="pagination pagination-sm mb-0">
                <li class="page-item ${result.hasPrevious ? '' : 'disabled'}">
                    <a class="page-link" href="${pageUrl}?<c:out value='${qs}'/><c:if test='${not empty qs}'>&amp;</c:if>page=${result.page - 1}">Previous</a>
                </li>
                <c:forEach begin="${start}" end="${end}" var="p">
                    <li class="page-item ${p == result.page ? 'active' : ''}">
                        <a class="page-link" href="${pageUrl}?<c:out value='${qs}'/><c:if test='${not empty qs}'>&amp;</c:if>page=${p}">${p}</a>
                    </li>
                </c:forEach>
                <li class="page-item ${result.hasNext ? '' : 'disabled'}">
                    <a class="page-link" href="${pageUrl}?<c:out value='${qs}'/><c:if test='${not empty qs}'>&amp;</c:if>page=${result.page + 1}">Next</a>
                </li>
            </ul>
        </nav>
    </c:if>
</div>
