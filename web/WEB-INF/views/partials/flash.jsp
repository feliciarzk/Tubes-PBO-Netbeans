<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError = (String) session.getAttribute("flashError");
    if (flashSuccess != null) {
        session.removeAttribute("flashSuccess");
%>
<div class="alert alert-success alert-dismissible fade show" role="alert">
    <%= flashSuccess %>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<%
    }
    if (flashError != null) {
        session.removeAttribute("flashError");
%>
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <%= flashError %>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<%
    }
%>
