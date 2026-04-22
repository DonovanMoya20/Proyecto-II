<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.NotificacionDAO" %>
<%@ page import="com.clinica.model.Notificacion" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (idUsuario == null) {
        response.sendRedirect("index.html");
        return;
    }

    String nombre = (String) session.getAttribute("nombre");

    NotificacionDAO notifDAO = new NotificacionDAO();
    ArrayList<Notificacion> notificaciones = notifDAO.obtenerNotificacionesPorUsuario(idUsuario);
    notifDAO.marcarTodasComoLeidas(idUsuario);

    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy hh:mm a");

    String navbarColor = "Paciente".equals(rol) ? "bg-primary" : "bg-success";
    String dashboardUrl = "Paciente".equals(rol) ? "dashboard-paciente.jsp" : "dashboard-medico.jsp";
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Notificaciones</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body>

    <nav class="navbar navbar-expand-lg navbar-dark <%= navbarColor %>">
        <div class="container-fluid">
            <a class="navbar-brand" href="<%= dashboardUrl %>">
                <i class="bi bi-hospital"></i> Sistema Médico
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="<%= dashboardUrl %>"><i class="bi bi-house"></i> Inicio</a>
                    </li>
                    <% if ("Paciente".equals(rol)) { %>
                        <li class="nav-item">
                            <a class="nav-link" href="agendar-cita.jsp"><i class="bi bi-calendar-plus"></i> Agendar Cita</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="mis-citas.jsp"><i class="bi bi-calendar-check"></i> Mis Citas</a>
                        </li>
                    <% } else { %>
                        <li class="nav-item">
                            <a class="nav-link" href="gestionar-citas.jsp"><i class="bi bi-calendar3"></i> Gestionar Citas</a>
                        </li>
                    <% } %>
                    <li class="nav-item">
                        <a class="nav-link active" href="notificaciones.jsp">
                            <i class="bi bi-bell"></i> Notificaciones
                        </a>
                    </li>
                </ul>
                <div class="d-flex align-items-center text-white">
                    <i class="bi bi-person-circle me-2"></i>
                    <span class="me-3"><%= nombre %></span>
                    <a href="LogoutServlet" class="btn btn-outline-light btn-sm">
                        <i class="bi bi-box-arrow-right"></i> Cerrar Sesión
                    </a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <h2 class="mb-4"><i class="bi bi-bell"></i> Notificaciones</h2>

        <% if (notificaciones.isEmpty()) { %>
            <div class="alert alert-info text-center">
                <i class="bi bi-bell-slash" style="font-size: 3rem;"></i>
                <h4 class="mt-3">No tienes notificaciones aún</h4>
                <p>Aparecerán aquí cuando agendes, confirmes o canceles citas.</p>
            </div>
        <% } else { %>
            <p class="text-muted mb-3">Total: <%= notificaciones.size() %> notificaciones</p>
            <% for (Notificacion notif : notificaciones) {
                String iconoAccion = "bell";
                String colorBorde  = "border-secondary";
                switch (notif.getAccion()) {
                    case "Alta":         iconoAccion = "plus-circle";   colorBorde = "border-primary"; break;
                    case "Confirmacion": iconoAccion = "check-circle";  colorBorde = "border-success"; break;
                    case "Modificacion": iconoAccion = "pencil-square"; colorBorde = "border-warning"; break;
                    case "Cancelacion":  iconoAccion = "x-circle";      colorBorde = "border-danger";  break;
                }
                String fondoNotif = notif.isLeida() ? "bg-light" : "bg-white";
            %>
            <div class="card mb-3 <%= fondoNotif %> <%= colorBorde %> border-start border-4 shadow-sm">
                <div class="card-body">
                    <h6 class="mb-1">
                        <i class="bi bi-<%= iconoAccion %>"></i>
                        <%= notif.getAccion() %>
                        <% if (!notif.isLeida()) { %>
                            <span class="badge bg-primary ms-2">Nueva</span>
                        <% } %>
                    </h6>
                    <p class="mb-1"><%= notif.getMensaje() %></p>
                    <small class="text-muted">
                        <i class="bi bi-clock"></i> <%= sdf.format(notif.getFechaHora()) %>
                    </small>
                </div>
            </div>
            <% } %>
        <% } %>
    </div>
    </body>
</html>
