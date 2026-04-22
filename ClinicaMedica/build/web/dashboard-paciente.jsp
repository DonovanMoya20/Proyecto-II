<%-- 
    Document   : dashboard-paciente
    Created on : 14 abr 2026, 5:53:40 p. m.
    Author     : moyac
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.CitaDAO" %>
<%@ page import="com.clinica.dao.NotificacionDAO" %>
<%@ page import="com.clinica.model.Cita" %>
<%@ page import="java.util.ArrayList" %>

<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");
    
    if (idUsuario == null || !"Paciente".equals(rol)) {
        response.sendRedirect("index.html");
        return;
    }
    
    String nombre = (String) session.getAttribute("nombre");
    
    CitaDAO citaDAO = new CitaDAO();
    NotificacionDAO notifDAO = new NotificacionDAO();
    
    ArrayList<Cita> citas = citaDAO.obtenerCitasPorPaciente(idUsuario);
    int notificacionesNoLeidas = notifDAO.contarNotificacionesNoLeidas(idUsuario);
    
    int citasPendientes  = 0;
    int citasConfirmadas = 0;
    int citasActivas     = 0;
    for (Cita c : citas) {
        if ("Pendiente".equals(c.getEstado()))  { citasPendientes++;  citasActivas++; }
        if ("Confirmada".equals(c.getEstado())) { citasConfirmadas++; citasActivas++; }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Panel de paciente</title>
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
                        <a class="nav-link active" href="dashboard-paciente.jsp">
                            <i class="bi bi-house"></i> Inicio
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="agendar-cita.jsp">
                            <i class="bi bi-calendar-plus"></i> Agendar Cita
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="mis-citas.jsp">
                            <i class="bi bi-calendar-check"></i> Mis Citas
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="historial.jsp">
                            <i class="bi bi-clock-history"></i> Historial
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="notificaciones.jsp">
                            <i class="bi bi-bell"></i> Notificaciones
                            <% if (notificacionesNoLeidas > 0) { %>
                                <span class="badge bg-danger"><%= notificacionesNoLeidas %></span>
                            <% } %>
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
        
        <h2 class="mb-4">
            <i class="bi bi-house-heart"></i> Bienvenido, <%= nombre %>
        </h2>
        <div class="row g-4 mb-4">
            
            <div class="col-md-3">
                <div class="card text-white bg-info shadow">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="card-title">Total Citas</h6>
                                <h2 class="mb-0"><%= citasActivas %></h2>
                            </div>
                            <i class="bi bi-calendar3" style="font-size: 3rem; opacity: 0.3;"></i>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-md-3">
                <div class="card text-white bg-warning shadow">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="card-title">Pendientes</h6>
                                <h2 class="mb-0"><%= citasPendientes %></h2>
                            </div>
                            <i class="bi bi-clock-history" style="font-size: 3rem; opacity: 0.3;"></i>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-md-3">
                <div class="card text-white bg-success shadow">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="card-title">Confirmadas</h6>
                                <h2 class="mb-0"><%= citasConfirmadas %></h2>
                            </div>
                            <i class="bi bi-check-circle" style="font-size: 3rem; opacity: 0.3;"></i>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-md-3">
                <div class="card text-white bg-danger shadow">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="card-title">Notificaciones</h6>
                                <h2 class="mb-0"><%= notificacionesNoLeidas %></h2>
                            </div>
                            <i class="bi bi-bell" style="font-size: 3rem; opacity: 0.3;"></i>
                        </div>
                    </div>
                </div>
            </div>
            
        </div>
        <div class="row g-4">
            
            <div class="col-md-6">
                <div class="card shadow h-100">
                    <div class="card-body text-center">
                        <i class="bi bi-calendar-plus text-primary" style="font-size: 4rem;"></i>
                        <h5 class="card-title mt-3">Agendar Nueva Cita</h5>
                        <p class="card-text">Programa una cita médica con nuestros especialistas</p>
                        <a href="agendar-cita.jsp" class="btn btn-primary">
                            <i class="bi bi-plus-circle"></i> Agendar Ahora
                        </a>
                    </div>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="card shadow h-100">
                    <div class="card-body text-center">
                        <i class="bi bi-calendar-check text-success" style="font-size: 4rem;"></i>
                        <h5 class="card-title mt-3">Mis Citas</h5>
                        <p class="card-text">Consulta y gestiona tus citas médicas programadas</p>
                        <a href="mis-citas.jsp" class="btn btn-success">
                            <i class="bi bi-eye"></i> Ver Mis Citas
                        </a>
                    </div>
                </div>
            </div>
            
        </div>
        
    </div>
    </body>
</html>
