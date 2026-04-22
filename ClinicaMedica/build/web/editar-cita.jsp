<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.CitaDAO" %>
<%@ page import="com.clinica.dao.UsuarioDAO" %>
<%@ page import="com.clinica.model.Cita" %>
<%@ page import="com.clinica.model.Usuario" %>
<%@ page import="java.util.ArrayList" %>

<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (idUsuario == null || !"Paciente".equals(rol)) {
        response.sendRedirect("index.html");
        return;
    }

    String nombre = (String) session.getAttribute("nombre");

    String idCitaParam = request.getParameter("id");
    if (idCitaParam == null) {
        response.sendRedirect("mis-citas.jsp?error=Cita+no+encontrada");
        return;
    }

    CitaDAO citaDAO = new CitaDAO();
    Cita cita = citaDAO.obtenerCitaPorId(Integer.parseInt(idCitaParam));

    // Validar que la cita pertenece al paciente y se puede editar
    if (cita == null || cita.getIdPaciente() != idUsuario) {
        response.sendRedirect("mis-citas.jsp?error=Cita+no+encontrada");
        return;
    }
    if ("Cancelada".equals(cita.getEstado()) || "Completada".equals(cita.getEstado())) {
        response.sendRedirect("mis-citas.jsp?error=No+se+puede+editar+una+cita+cancelada+o+completada");
        return;
    }

    UsuarioDAO usuarioDAO = new UsuarioDAO();
    ArrayList<Usuario> medicos = usuarioDAO.obtenerMedicosPorEspecialidad(cita.getEspecialidad());
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Editar Cita</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body>

    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container-fluid">
            <a class="navbar-brand" href="dashboard-paciente.jsp">
                <i class="bi bi-hospital"></i> Sistema Médico
            </a>
            <div class="collapse navbar-collapse">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item"><a class="nav-link" href="dashboard-paciente.jsp"><i class="bi bi-house"></i> Inicio</a></li>
                    <li class="nav-item"><a class="nav-link" href="agendar-cita.jsp"><i class="bi bi-calendar-plus"></i> Agendar Cita</a></li>
                    <li class="nav-item"><a class="nav-link active" href="mis-citas.jsp"><i class="bi bi-calendar-check"></i> Mis Citas</a></li>
                    <li class="nav-item"><a class="nav-link" href="notificaciones.jsp"><i class="bi bi-bell"></i> Notificaciones</a></li>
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
        <div class="row justify-content-center">
            <div class="col-md-7">

                <h2 class="mb-4"><i class="bi bi-pencil-square"></i> Editar Cita</h2>

                <%
                    String error = request.getParameter("error");
                    if (error != null && !error.isEmpty()) {
                %>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <%= error %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>

                <!-- Info de la cita actual -->
                <div class="alert alert-info mb-4">
                    <i class="bi bi-info-circle"></i>
                    <strong>Cita actual:</strong>
                    <%= cita.getEspecialidad() %> con <%= cita.getNombreMedico() %> —
                    <%= cita.getFecha() %> a las <%= cita.getHora() %>
                    <span class="badge bg-warning text-dark ms-2"><%= cita.getEstado() %></span>
                </div>

                <div class="card shadow">
                    <div class="card-header bg-primary text-white">
                        <h5 class="mb-0">Modificar Fecha / Hora / Médico</h5>
                    </div>
                    <div class="card-body">
                        <form action="CitaServlet" method="post" onsubmit="return validarFecha()">
                            <input type="hidden" name="accion"  value="editar">
                            <input type="hidden" name="idCita"  value="<%= cita.getIdCita() %>">
                            <input type="hidden" name="especialidad" value="<%= cita.getEspecialidad() %>">

                            <!-- Médico (solo los de la misma especialidad) -->
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-person-badge"></i> Médico *</label>
                                <select class="form-select" name="idMedico" required>
                                    <% for (Usuario med : medicos) { %>
                                        <option value="<%= med.getIdUsuario() %>"
                                            <%= (med.getIdUsuario() == cita.getIdMedico()) ? "selected" : "" %>>
                                            <%= med.getNombre() %> — <%= med.getEspecialidad() %>
                                        </option>
                                    <% } %>
                                </select>
                            </div>

                            <!-- Fecha -->
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-calendar"></i> Nueva Fecha *</label>
                                <input type="date" class="form-control" id="fecha" name="fecha"
                                       value="<%= cita.getFecha() %>" required>
                            </div>

                            <!-- Hora -->
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-clock"></i> Nueva Hora *</label>
                                <select class="form-select" name="hora" required>
                                    <%
                                        String[] horas = {"08:00","09:00","10:00","11:00","14:00","15:00","16:00","17:00"};
                                        String[] labels = {"08:00 AM","09:00 AM","10:00 AM","11:00 AM","02:00 PM","03:00 PM","04:00 PM","05:00 PM"};
                                        String horaActual = cita.getHora().toString().substring(0,5);
                                        for (int i = 0; i < horas.length; i++) {
                                    %>
                                        <option value="<%= horas[i] %>" <%= horas[i].equals(horaActual) ? "selected" : "" %>>
                                            <%= labels[i] %>
                                        </option>
                                    <% } %>
                                </select>
                            </div>

                            <div class="alert alert-warning">
                                <i class="bi bi-exclamation-triangle"></i>
                                Al editar, la cita volverá a estado <strong>Pendiente</strong> para que el médico la confirme de nuevo.
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary btn-lg">
                                    <i class="bi bi-check-circle"></i> Guardar Cambios
                                </button>
                                <a href="mis-citas.jsp" class="btn btn-outline-secondary">
                                    <i class="bi bi-arrow-left"></i> Cancelar
                                </a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        const fechaInput = document.getElementById('fecha');
        const hoy = new Date().toISOString().split('T')[0];
        fechaInput.min = hoy;

        function validarFecha() {
            const f = new Date(document.getElementById('fecha').value);
            const h = new Date(); h.setHours(0,0,0,0);
            if (f < h) { alert('No puede seleccionar una fecha pasada'); return false; }
            return true;
        }
    </script>
    </body>
</html>
