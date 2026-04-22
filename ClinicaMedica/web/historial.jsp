<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.HistorialDAO" %>
<%@ page import="com.clinica.dao.NotaMedicaDAO" %>
<%@ page import="com.clinica.model.Historial" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");
    if (idUsuario == null) { response.sendRedirect("index.html"); return; }
    String nombre = (String) session.getAttribute("nombre");
    HistorialDAO historialDAO = new HistorialDAO();
    ArrayList<Historial> historial;

    if ("Paciente".equals(rol)) {
        historial = historialDAO.obtenerHistorialPaciente(idUsuario);
    } else {
        historial = historialDAO.obtenerHistorialMedico(idUsuario);
    }

    SimpleDateFormat sdfFecha = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat sdfHora  = new SimpleDateFormat("hh:mm a");
    SimpleDateFormat sdfNota  = new SimpleDateFormat("dd/MM/yyyy HH:mm");

    String navbarColor  = "Paciente".equals(rol) ? "bg-primary" : "bg-success";
    String dashboardUrl = "Paciente".equals(rol) ? "dashboard-paciente.jsp" : "dashboard-medico.jsp";
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Historial de Citas</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body>

    <nav class="navbar navbar-expand-lg navbar-dark <%= navbarColor %>">
        <div class="container-fluid">
            <a class="navbar-brand" href="<%= dashboardUrl %>"><i class="bi bi-hospital"></i> Sistema Médico</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item"><a class="nav-link" href="<%= dashboardUrl %>"><i class="bi bi-house"></i> Inicio</a></li>
                    <% if ("Paciente".equals(rol)) { %>
                        <li class="nav-item"><a class="nav-link" href="agendar-cita.jsp"><i class="bi bi-calendar-plus"></i> Agendar Cita</a></li>
                        <li class="nav-item"><a class="nav-link" href="mis-citas.jsp"><i class="bi bi-calendar-check"></i> Mis Citas</a></li>
                    <% } else { %>
                        <li class="nav-item"><a class="nav-link" href="gestionar-citas.jsp"><i class="bi bi-calendar3"></i> Gestionar Citas</a></li>
                        <li class="nav-item"><a class="nav-link" href="horarios.jsp"><i class="bi bi-clock"></i> Mis Horarios</a></li>
                    <% } %>
                    <li class="nav-item"><a class="nav-link active" href="historial.jsp"><i class="bi bi-clock-history"></i> Historial</a></li>
                    <li class="nav-item"><a class="nav-link" href="notificaciones.jsp"><i class="bi bi-bell"></i> Notificaciones</a></li>
                </ul>
                <div class="d-flex align-items-center text-white">
                    <span class="me-3"><% if("Medico".equals(rol)){%>Dr(a). <%}%><%= nombre %></span>
                    <a href="LogoutServlet" class="btn btn-outline-light btn-sm"><i class="bi bi-box-arrow-right"></i> Cerrar Sesión</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">

        <div class="d-flex justify-content-between align-items-center mb-1">
            <h2><i class="bi bi-clock-history"></i> Historial de Citas</h2>
            <span class="badge bg-secondary fs-6"><%= historial.size() %> registros</span>
        </div>
        <p class="text-muted mb-4">
            <% if ("Paciente".equals(rol)) { %>
                Todas tus citas: pasadas, futuras y canceladas.
            <% } else { %>
                Citas de todos tus pacientes. Puedes agregar o editar notas médicas.
            <% } %>
        </p>

        <%
            String msg = request.getParameter("mensaje");
            String err = request.getParameter("error");
            if (msg != null && !msg.isEmpty()) {
        %><div class="alert alert-success alert-dismissible fade show"><%= msg %><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div><% } %>
        <% if (err != null && !err.isEmpty()) {
        %><div class="alert alert-danger alert-dismissible fade show"><%= err %><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div><% } %>

        <% if (historial.isEmpty()) { %>
            <div class="alert alert-info text-center">
                <i class="bi bi-calendar-x" style="font-size:3rem;"></i>
                <h4 class="mt-3">No hay registros en el historial</h4>
            </div>
        <% } else { %>

        <!-- Filtros por estado -->
        <div class="mb-3 d-flex flex-wrap gap-2">
            <button class="btn btn-sm btn-secondary"      onclick="filtrar('todos')">
                <i class="bi bi-list"></i> Todos (<%= historial.size() %>)
            </button>
            <button class="btn btn-sm btn-warning text-dark" onclick="filtrar('Pendiente')">
                <i class="bi bi-clock-history"></i> Pendientes
            </button>
            <button class="btn btn-sm btn-success"        onclick="filtrar('Confirmada')">
                <i class="bi bi-check-circle"></i> Confirmadas
            </button>
            <button class="btn btn-sm btn-danger"         onclick="filtrar('Cancelada')">
                <i class="bi bi-x-circle"></i> Canceladas
            </button>
            <button class="btn btn-sm btn-secondary"      onclick="filtrar('Completada')">
                <i class="bi bi-check2-circle"></i> Completadas
            </button>
        </div>

        <div class="table-responsive">
            <table class="table table-hover table-striped align-middle">
                <thead class="table-dark">
                    <tr>
                        <th>#</th>
                        <th><% if ("Paciente".equals(rol)) { %>Médico<% } else { %>Paciente<% } %></th>
                        <th>Especialidad</th>
                        <th>Fecha</th>
                        <th>Hora</th>
                        <th>Estado</th>
                        <th>Nota Médica</th>
                        <% if ("Medico".equals(rol)) { %><th>Acciones</th><% } %>
                    </tr>
                </thead>
                <tbody>
                <%
                    for (Historial h : historial) {
                        String badgeClass;
                        switch (h.getEstado()) {
                            case "Pendiente":  badgeClass = "bg-warning text-dark"; break;
                            case "Confirmada": badgeClass = "bg-success"; break;
                            case "Cancelada":  badgeClass = "bg-danger";  break;
                            default:           badgeClass = "bg-secondary";
                        }
                %>
                    <tr class="fila-historial" data-estado="<%= h.getEstado() %>">
                        <td><small class="text-muted">#<%= h.getIdCita() %></small></td>
                        <td>
                            <% if ("Paciente".equals(rol)) { %>
                                <i class="bi bi-person-badge text-primary"></i> <%= h.getNombreMedico() %>
                            <% } else { %>
                                <i class="bi bi-person text-success"></i> <%= h.getNombrePaciente() %>
                            <% } %>
                        </td>
                        <td><span class="badge bg-info text-dark"><%= h.getEspecialidad() %></span></td>
                        <td><%= sdfFecha.format(h.getFecha()) %></td>
                        <td><%= sdfHora.format(h.getHora()) %></td>
                        <td><span class="badge <%= badgeClass %>"><%= h.getEstado() %></span></td>
                        <td>
                            <% if (h.tieneNota()) { %>
                                <button class="btn btn-sm btn-outline-info" type="button"
                                        data-bs-toggle="collapse"
                                        data-bs-target="#nota<%= h.getIdCita() %>">
                                    <i class="bi bi-file-medical"></i> Ver nota
                                </button>
                            <% } else { %>
                                <span class="text-muted small"><i class="bi bi-dash"></i> Sin nota</span>
                            <% } %>
                        </td>
                        <% if ("Medico".equals(rol)) { %>
                        <td>
                            <% if ("Confirmada".equals(h.getEstado()) || "Completada".equals(h.getEstado())) { %>
                                <a href="nota-medica.jsp?idCita=<%= h.getIdCita() %>&idPaciente=<%= h.getIdPaciente() %>"
                                   class="btn btn-sm <%= h.tieneNota() ? "btn-outline-warning" : "btn-primary" %>">
                                    <i class="bi bi-pencil"></i>
                                    <%= h.tieneNota() ? "Editar nota" : "Agregar nota" %>
                                </a>
                            <% } else { %>
                                <span class="text-muted small">—</span>
                            <% } %>
                        </td>
                        <% } %>
                    </tr>
                    <% if (h.tieneNota()) { %>
                    <tr class="fila-historial" data-estado="<%= h.getEstado() %>">
                        <td colspan="<%= "Medico".equals(rol) ? 8 : 7 %>" class="p-0 border-0">
                            <div class="collapse" id="nota<%= h.getIdCita() %>">
                                <div class="card card-body mx-3 mb-2 border-info bg-light">
                                    <div class="row">
                                        <div class="col-md-6">
                                            <p class="mb-1">
                                                <strong><i class="bi bi-clipboard2-pulse text-primary"></i> Diagnóstico:</strong>
                                            </p>
                                            <p class="text-dark"><%= h.getDiagnostico() != null ? h.getDiagnostico() : "<em>No registrado</em>" %></p>
                                        </div>
                                        <div class="col-md-6">
                                            <p class="mb-1">
                                                <strong><i class="bi bi-heart-pulse text-success"></i> Recomendaciones:</strong>
                                            </p>
                                            <p class="text-dark"><%= h.getRecomendacion() != null ? h.getRecomendacion() : "<em>No registrado</em>" %></p>
                                        </div>
                                    </div>
                                    <small class="text-muted">
                                        <i class="bi bi-clock"></i> Registrada el <%= sdfNota.format(h.getFechaNota()) %>
                                    </small>
                                </div>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                <% } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>

    <script>
        function filtrar(estado) {
            document.querySelectorAll('.fila-historial').forEach(fila => {
                fila.style.display = (estado === 'todos' || fila.dataset.estado === estado) ? '' : 'none';
            });
        }
    </script>
    </body>
</html>
