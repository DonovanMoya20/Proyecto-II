<%-- 
    Document   : mis-citas
    Created on : 14 abr 2026, 5:54:24 p. m.
    Author     : moyac
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.CitaDAO" %>
<%@ page import="com.clinica.model.Cita" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");
    
    if (idUsuario == null || !"Paciente".equals(rol)) {
        response.sendRedirect("index.html");
        return;
    }
    
    String nombre = (String) session.getAttribute("nombre");
    
    CitaDAO citaDAO = new CitaDAO();
    ArrayList<Cita> citas = citaDAO.obtenerCitasPorPaciente(idUsuario);
    
    SimpleDateFormat sdfFecha = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat sdfHora = new SimpleDateFormat("hh:mm a");
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Mis Citas</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
        <meta charset="UTF-8">
    </head>
    <body>
            
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container-fluid">
            <a class="navbar-brand" href="dashboard-paciente.jsp">
                <i class="bi bi-hospital"></i> Sistema Médico
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="dashboard-paciente.jsp">
                            <i class="bi bi-house"></i> Inicio
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="agendar-cita.jsp">
                            <i class="bi bi-calendar-plus"></i> Agendar Cita
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="mis-citas.jsp">
                            <i class="bi bi-calendar-check"></i> Mis Citas
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="notificaciones.jsp">
                            <i class="bi bi-bell"></i> Notificaciones
                        </a>
                    </li>
                </ul>
                <div class="d-flex align-items-center text-white">
                    <span class="me-3"><%= nombre %></span>
                    <a href="LogoutServlet" class="btn btn-outline-light btn-sm">Cerrar Sesión</a>
                </div>
            </div>
        </div>
    </nav>
    
    <div class="container mt-4">
        
        <h2 class="mb-4">
            <i class="bi bi-calendar-check"></i> Mis Citas Médicas
        </h2>
        
        <%
            String mensaje = request.getParameter("mensaje");
            String error   = request.getParameter("error");
        %>
        <% if (mensaje != null && !mensaje.isEmpty()) { %>
            <div class="alert alert-success alert-dismissible fade show">
                <%= mensaje %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>
        <% if (error != null && !error.isEmpty()) { %>
            <div class="alert alert-danger alert-dismissible fade show">
                <%= error %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>
        
        <% if (citas.isEmpty()) { %>
            <div class="alert alert-info text-center">
                <i class="bi bi-calendar-x" style="font-size: 3rem;"></i>
                <h4 class="mt-3">No tienes citas programadas</h4>
                <p>¿Deseas agendar una cita?</p>
                <a href="agendar-cita.jsp" class="btn btn-primary">
                    <i class="bi bi-plus-circle"></i> Agendar Cita
                </a>
            </div>
        <% } else { %>
            
            <div class="row g-4">
                <% for (Cita cita : citas) { 
                    String badgeClass = "";
                    String iconEstado = "";
                    
                    switch (cita.getEstado()) {
                        case "Pendiente":
                            badgeClass = "bg-warning text-dark";
                            iconEstado = "clock-history";
                            break;
                        case "Confirmada":
                            badgeClass = "bg-success";
                            iconEstado = "check-circle";
                            break;
                        case "Cancelada":
                            badgeClass = "bg-danger";
                            iconEstado = "x-circle";
                            break;
                        case "Completada":
                            badgeClass = "bg-secondary";
                            iconEstado = "check2-circle";
                            break;
                    }
                %>
                
                <div class="col-md-6">
                    <div class="card shadow h-100">
                        <div class="card-header d-flex justify-content-between align-items-center">
                            <h6 class="mb-0">
                                <i class="bi bi-bandaid"></i> <%= cita.getEspecialidad() %>
                            </h6>
                            <span class="badge <%= badgeClass %>">
                                <i class="bi bi-<%= iconEstado %>"></i> <%= cita.getEstado() %>
                            </span>
                        </div>
                        <div class="card-body">
                            <p class="mb-2">
                                <i class="bi bi-person-badge text-primary"></i>
                                <strong>Médico:</strong> <%= cita.getNombreMedico() %>
                            </p>
                            <p class="mb-2">
                                <i class="bi bi-calendar3 text-info"></i>
                                <strong>Fecha:</strong> <%= sdfFecha.format(cita.getFecha()) %>
                            </p>
                            <p class="mb-2">
                                <i class="bi bi-clock text-success"></i>
                                <strong>Hora:</strong> <%= sdfHora.format(cita.getHora()) %>
                            </p>
                            
                            <% if ("Pendiente".equals(cita.getEstado()) || "Confirmada".equals(cita.getEstado())) { %>
                                <hr>
                                <div class="d-grid gap-2">
                                    <a href="editar-cita.jsp?id=<%= cita.getIdCita() %>"
                                       class="btn btn-warning btn-sm">
                                        <i class="bi bi-pencil-square"></i> Editar Cita
                                    </a>
                                    <a href="CitaServlet?accion=cancelar&id=<%= cita.getIdCita() %>"
                                       class="btn btn-danger btn-sm"
                                       onclick="return confirm('¿Está seguro de cancelar esta cita?')">
                                        <i class="bi bi-x-circle"></i> Cancelar Cita
                                    </a>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>
                
                <% } %>
            </div>
            
        <% } %>
        
    </div>
    </body>
</html>
