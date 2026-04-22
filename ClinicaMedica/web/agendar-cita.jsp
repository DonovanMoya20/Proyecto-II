<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.UsuarioDAO, com.clinica.dao.HorarioDAO" %>
<%@ page import="com.clinica.model.Usuario" %>
<%@ page import="java.util.ArrayList" %>
<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");
    if (idUsuario == null || !"Paciente".equals(rol)) {
        response.sendRedirect("index.html"); return;
    }
    String nombre = (String) session.getAttribute("nombre");
    UsuarioDAO usuarioDAO = new UsuarioDAO();
    ArrayList<Usuario> medicos = usuarioDAO.obtenerMedicos();
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Agendar Cita</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container-fluid">
            <a class="navbar-brand" href="dashboard-paciente.jsp"><i class="bi bi-hospital"></i> Sistema Médico</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item"><a class="nav-link" href="dashboard-paciente.jsp"><i class="bi bi-house"></i> Inicio</a></li>
                    <li class="nav-item"><a class="nav-link active" href="agendar-cita.jsp"><i class="bi bi-calendar-plus"></i> Agendar Cita</a></li>
                    <li class="nav-item"><a class="nav-link" href="mis-citas.jsp"><i class="bi bi-calendar-check"></i> Mis Citas</a></li>
                    <li class="nav-item"><a class="nav-link" href="historial.jsp"><i class="bi bi-clock-history"></i> Historial</a></li>
                    <li class="nav-item"><a class="nav-link" href="notificaciones.jsp"><i class="bi bi-bell"></i> Notificaciones</a></li>
                </ul>
                <div class="d-flex align-items-center text-white">
                    <span class="me-3"><%= nombre %></span>
                    <a href="LogoutServlet" class="btn btn-outline-light btn-sm"><i class="bi bi-box-arrow-right"></i> Cerrar Sesión</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <h2 class="mb-4"><i class="bi bi-calendar-plus"></i> Agendar Nueva Cita</h2>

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

        <div class="row">
            <div class="col-md-8">
                <div class="card shadow">
                    <div class="card-header bg-primary text-white"><h5 class="mb-0">Datos de la Cita</h5></div>
                    <div class="card-body">
                        <form action="CitaServlet" method="post" onsubmit="return validarFecha()">
                            <input type="hidden" name="accion" value="crear">

                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-bandaid"></i> Especialidad *</label>
                                <select class="form-select" id="especialidad" name="especialidad" onchange="filtrarMedicos()" required>
                                    <option value="">Seleccione especialidad</option>
                                    <option value="Medicina General">Medicina General</option>
                                    <option value="Odontología">Odontología</option>
                                    <option value="Dermatología">Dermatología</option>
                                    <option value="Pediatría">Pediatría</option>
                                    <option value="Cardiología">Cardiología</option>
                                    <option value="Ginecología">Ginecología</option>
                                    <option value="Neurología">Neurología</option>
                                    <option value="Oftalmología">Oftalmología</option>
                                </select>
                            </div>

                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-person-badge"></i> Médico *</label>
                                <select class="form-select" id="idMedico" name="idMedico" onchange="cargarHoras()" required>
                                    <option value="">Primero seleccione especialidad</option>
                                    <% for (Usuario med : medicos) { %>
                                        <option value="<%= med.getIdUsuario() %>"
                                                data-especialidad="<%= med.getEspecialidad() %>">
                                            <%= med.getNombre() %> — <%= med.getEspecialidad() %>
                                        </option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-calendar"></i> Fecha *</label>
                                <input type="date" class="form-control" id="fecha" name="fecha"
                                       onchange="cargarHoras()" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-clock"></i> Hora disponible *</label>
                                <select class="form-select" id="hora" name="hora" required>
                                    <option value="">Seleccione médico y fecha primero</option>
                                </select>
                                <div id="msgHoras" class="form-text text-muted"></div>
                            </div>

                            <div class="alert alert-info">
                                <i class="bi bi-info-circle"></i>
                                La cita quedará <strong>Pendiente</strong> hasta que el médico la confirme.
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary btn-lg">
                                    <i class="bi bi-check-circle"></i> Agendar Cita
                                </button>
                                <a href="dashboard-paciente.jsp" class="btn btn-outline-secondary">Cancelar</a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card shadow">
                    <div class="card-header bg-info text-white"><h6 class="mb-0">Información</h6></div>
                    <div class="card-body">
                        <h6><i class="bi bi-info-circle"></i> ¿Cómo agendar?</h6>
                        <ol class="small">
                            <li>Selecciona la especialidad</li>
                            <li>Elige el médico</li>
                            <li>Selecciona la fecha</li>
                            <li>Las horas disponibles aparecerán automáticamente</li>
                        </ol>
                        <hr>
                        <h6><i class="bi bi-telephone"></i> Contacto</h6>
                        <p class="mb-0 small">Para emergencias: 911</p>
                        <p class="small">Información: 555-0000</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        const fechaInput = document.getElementById('fecha');
        fechaInput.min = new Date().toISOString().split('T')[0];

        function filtrarMedicos() {
            const esp = document.getElementById('especialidad').value;
            const sel = document.getElementById('idMedico');
            Array.from(sel.options).forEach((opt, i) => {
                if (i === 0) return;
                opt.style.display = (!esp || opt.dataset.especialidad === esp) ? '' : 'none';
            });
            sel.selectedIndex = 0;
            limpiarHoras();
        }

        function limpiarHoras() {
            const selHora = document.getElementById('hora');
            selHora.innerHTML = '<option value="">Seleccione médico y fecha primero</option>';
            document.getElementById('msgHoras').textContent = '';
        }

        function cargarHoras() {
            const idMedico = document.getElementById('idMedico').value;
            const fecha    = document.getElementById('fecha').value;
            const selHora  = document.getElementById('hora');
            const msg      = document.getElementById('msgHoras');

            if (!idMedico || !fecha) { limpiarHoras(); return; }

            msg.textContent = 'Cargando horarios disponibles...';
            selHora.innerHTML = '<option value="">Cargando...</option>';

            fetch('HorarioServlet?accion=disponibles&idMedico=' + idMedico + '&fecha=' + fecha)
                .then(r => r.json())
                .then(horas => {
                    selHora.innerHTML = '';
                    if (horas.length === 0) {
                        selHora.innerHTML = '<option value="">No hay horas disponibles</option>';
                        msg.textContent = 'Este médico no tiene horarios disponibles para esa fecha.';
                    } else {
                        selHora.innerHTML = '<option value="">Seleccione una hora</option>';
                        const labels = {
                            '08:00':'8:00 AM','09:00':'9:00 AM','10:00':'10:00 AM','11:00':'11:00 AM',
                            '12:00':'12:00 PM','13:00':'1:00 PM','14:00':'2:00 PM','15:00':'3:00 PM',
                            '16:00':'4:00 PM','17:00':'5:00 PM'
                        };
                        horas.forEach(h => {
                            const opt = document.createElement('option');
                            opt.value = h;
                            opt.textContent = labels[h] || h;
                            selHora.appendChild(opt);
                        });
                        msg.textContent = horas.length + ' hora(s) disponible(s)';
                    }
                })
                .catch(() => {
                    selHora.innerHTML = '<option value="">Error al cargar horas</option>';
                    msg.textContent = 'Error al consultar disponibilidad.';
                });
        }

        function validarFecha() {
            const f = new Date(document.getElementById('fecha').value);
            const h = new Date(); h.setHours(0,0,0,0);
            if (f < h) { alert('No puede agendar en fechas pasadas'); return false; }
            if (!document.getElementById('hora').value) { alert('Seleccione una hora'); return false; }
            return true;
        }
    </script>
    </body>
</html>
