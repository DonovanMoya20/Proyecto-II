<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.CitaDAO, com.clinica.dao.HorarioDAO" %>
<%@ page import="com.clinica.model.Cita" %>
<%@ page import="java.util.ArrayList, java.text.SimpleDateFormat" %>
<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");
    if (idUsuario == null || !"Medico".equals(rol)) {
        response.sendRedirect("index.html"); return;
    }
    String nombre = (String) session.getAttribute("nombre");
    CitaDAO citaDAO = new CitaDAO();
    ArrayList<Cita> citas = citaDAO.obtenerCitasPorMedico(idUsuario);
    SimpleDateFormat sdfFecha = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat sdfHora  = new SimpleDateFormat("hh:mm a");
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Gestionar Citas</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-success">
        <div class="container-fluid">
            <a class="navbar-brand" href="dashboard-medico.jsp"><i class="bi bi-hospital"></i> Sistema Médico</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item"><a class="nav-link" href="dashboard-medico.jsp"><i class="bi bi-house"></i> Inicio</a></li>
                    <li class="nav-item"><a class="nav-link active" href="gestionar-citas.jsp"><i class="bi bi-calendar3"></i> Gestionar Citas</a></li>
                    <li class="nav-item"><a class="nav-link" href="horarios.jsp"><i class="bi bi-clock"></i> Mis Horarios</a></li>
                    <li class="nav-item"><a class="nav-link" href="historial.jsp"><i class="bi bi-clock-history"></i> Historial</a></li>
                    <li class="nav-item"><a class="nav-link" href="notificaciones.jsp"><i class="bi bi-bell"></i> Notificaciones</a></li>
                </ul>
                <div class="d-flex align-items-center text-white">
                    <span class="me-3">Dr(a). <%= nombre %></span>
                    <a href="LogoutServlet" class="btn btn-outline-light btn-sm"><i class="bi bi-box-arrow-right"></i> Cerrar Sesión</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <h2 class="mb-4"><i class="bi bi-calendar3"></i> Gestionar Citas</h2>

        <%
            String mensaje = request.getParameter("mensaje");
            String error   = request.getParameter("error");
        %>
        <% if (mensaje != null && !mensaje.isEmpty()) { %>
            <div class="alert alert-success alert-dismissible fade show"><%= mensaje %><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        <% } %>
        <% if (error != null && !error.isEmpty()) { %>
            <div class="alert alert-danger alert-dismissible fade show"><%= error %><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        <% } %>

        <% if (citas.isEmpty()) { %>
            <div class="alert alert-info text-center">
                <i class="bi bi-calendar-x" style="font-size:3rem;"></i>
                <h4 class="mt-3">No tienes citas programadas</h4>
            </div>
        <% } else { %>
            <div class="row g-4">
                <% for (Cita cita : citas) {
                    String badgeClass = "";
                    String iconEstado = "";
                    switch (cita.getEstado()) {
                        case "Pendiente":  badgeClass = "bg-warning text-dark"; iconEstado = "clock-history"; break;
                        case "Confirmada": badgeClass = "bg-success";           iconEstado = "check-circle";  break;
                        case "Cancelada":  badgeClass = "bg-danger";            iconEstado = "x-circle";      break;
                        case "Completada": badgeClass = "bg-secondary";         iconEstado = "check2-circle"; break;
                    }
                %>
                <div class="col-md-6">
                    <div class="card shadow h-100">
                        <div class="card-header d-flex justify-content-between align-items-center">
                            <h6 class="mb-0"><i class="bi bi-bandaid"></i> <%= cita.getEspecialidad() %></h6>
                            <span class="badge <%= badgeClass %>">
                                <i class="bi bi-<%= iconEstado %>"></i> <%= cita.getEstado() %>
                            </span>
                        </div>
                        <div class="card-body">
                            <p class="mb-2"><i class="bi bi-person text-primary"></i> <strong>Paciente:</strong> <%= cita.getNombrePaciente() %></p>
                            <p class="mb-2"><i class="bi bi-calendar3 text-info"></i> <strong>Fecha:</strong> <%= sdfFecha.format(cita.getFecha()) %></p>
                            <p class="mb-2"><i class="bi bi-clock text-success"></i> <strong>Hora:</strong> <%= sdfHora.format(cita.getHora()) %></p>

                            <% if ("Pendiente".equals(cita.getEstado())) { %>
                                <hr>
                                <div class="row g-2">
                                    <div class="col-4">
                                        <a href="CitaServlet?accion=confirmar&id=<%= cita.getIdCita() %>"
                                           class="btn btn-success btn-sm w-100">
                                            <i class="bi bi-check-circle"></i> Confirmar
                                        </a>
                                    </div>
                                    <div class="col-4">
                                        <button class="btn btn-warning btn-sm w-100" type="button"
                                                data-bs-toggle="collapse"
                                                data-bs-target="#reprogram<%= cita.getIdCita() %>">
                                            <i class="bi bi-calendar-event"></i> Reprogram.
                                        </button>
                                    </div>
                                    <div class="col-4">
                                        <a href="CitaServlet?accion=cancelar&id=<%= cita.getIdCita() %>"
                                           class="btn btn-danger btn-sm w-100"
                                           onclick="return confirm('¿Rechazar esta cita?')">
                                            <i class="bi bi-x-circle"></i> Rechazar
                                        </a>
                                    </div>
                                </div>
                            <% } else if ("Confirmada".equals(cita.getEstado())) { %>
                                <hr>
                                <div class="row g-2">
                                    <div class="col-6">
                                        <button class="btn btn-warning btn-sm w-100" type="button"
                                                data-bs-toggle="collapse"
                                                data-bs-target="#reprogram<%= cita.getIdCita() %>">
                                            <i class="bi bi-calendar-event"></i> Reprogramar
                                        </button>
                                    </div>
                                    <div class="col-6">
                                        <a href="CitaServlet?accion=cancelar&id=<%= cita.getIdCita() %>"
                                           class="btn btn-outline-danger btn-sm w-100"
                                           onclick="return confirm('¿Cancelar esta cita?')">
                                            <i class="bi bi-x-circle"></i> Cancelar
                                        </a>
                                    </div>
                                </div>
                            <% } %>

 
                            <% if ("Pendiente".equals(cita.getEstado()) || "Confirmada".equals(cita.getEstado())) { %>
                            <div class="collapse mt-3" id="reprogram<%= cita.getIdCita() %>">
                                <div class="card card-body border-warning bg-light">
                                    <h6 class="text-warning"><i class="bi bi-calendar-event"></i> Reprogramar Cita</h6>
                                    <form action="CitaServlet" method="post">
                                        <input type="hidden" name="accion"  value="reprogramar">
                                        <input type="hidden" name="idCita"  value="<%= cita.getIdCita() %>">
                                        <input type="hidden" name="idPaciente" value="<%= cita.getIdPaciente() %>">
                                        <div class="mb-2">
                                            <label class="form-label small fw-bold">Nueva Fecha</label>
                                            <input type="date" class="form-control form-control-sm"
                                                   name="fecha" id="fechaRep<%= cita.getIdCita() %>"
                                                   min="<%= new java.util.Date().toInstant().toString().substring(0,10) %>"
                                                   onchange="cargarHorasReprogram(<%= cita.getIdMedico() %>, this.value, <%= cita.getIdCita() %>)"
                                                   required>
                                        </div>
                                        <div class="mb-2">
                                            <label class="form-label small fw-bold">Nueva Hora</label>
                                            <select class="form-select form-select-sm" name="hora" id="horaRep<%= cita.getIdCita() %>" required>
                                                <option value="">Seleccione fecha primero</option>
                                            </select>
                                        </div>
                                        <button type="submit" class="btn btn-warning btn-sm w-100">
                                            <i class="bi bi-save"></i> Guardar Reprogramación
                                        </button>
                                    </form>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        <% } %>
    </div>

    <script>
        function cargarHorasReprogram(idMedico, fecha, idCita) {
            const sel = document.getElementById('horaRep' + idCita);
            if (!fecha) return;
            sel.innerHTML = '<option value="">Cargando...</option>';
            fetch('HorarioServlet?accion=disponibles&idMedico=' + idMedico + '&fecha=' + fecha)
                .then(r => r.json())
                .then(horas => {
                    const labels = {
                        '08:00':'8:00 AM','09:00':'9:00 AM','10:00':'10:00 AM','11:00':'11:00 AM',
                        '12:00':'12:00 PM','13:00':'1:00 PM','14:00':'2:00 PM','15:00':'3:00 PM',
                        '16:00':'4:00 PM','17:00':'5:00 PM'
                    };
                    sel.innerHTML = horas.length === 0
                        ? '<option value="">Sin horas disponibles</option>'
                        : '<option value="">Seleccione</option>' +
                          horas.map(h => `<option value="${h}">${labels[h]||h}</option>`).join('');
                });
        }
    </script>
    </body>
</html>
