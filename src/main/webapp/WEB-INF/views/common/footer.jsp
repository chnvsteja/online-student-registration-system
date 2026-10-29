<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:useBean id="now" class="java.util.Date"/>
</main>
<c:if test="${section == 'admin' || section == 'student'}">
</div>
</c:if>

<footer class="portal-footer">
    <div class="container d-flex flex-wrap justify-content-between gap-2">
        <span>&copy; <fmt:formatDate value="${now}" pattern="yyyy"/> <c:out value="${collegeFullName}"/>. All rights reserved.</span>
        <span>
            <a href="${ctx}/help" class="text-decoration-none">Help &amp; Contact</a>
            <c:if test="${not empty contactEmail}"> &middot; <c:out value="${contactEmail}"/></c:if>
        </span>
    </div>
</footer>

<%-- Shared confirmation dialog (used by forms with data-confirm) --%>
<div class="modal fade" id="confirmModal" tabindex="-1" aria-labelledby="confirmModalTitle" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="confirmModalTitle">Please confirm</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body" id="confirmModalBody"></div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                <button type="button" class="btn btn-primary" id="confirmModalOk">Confirm</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/resources/js/portal.js"></script>
</body>
</html>
