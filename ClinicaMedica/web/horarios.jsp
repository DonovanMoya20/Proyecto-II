<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.HorarioDAO" %>
<%@ page import="java.util.ArrayList" %>
<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");
    if (idUsuario == null || !"Medico".equals(rol)) {
        response.sendRedirect("index.html"); return;
    }
    String nombre = (String) session.getAttribute("nombre");
    HorarioDAO horarioDAO = new HorarioDAO();
    ArrayList<String> horasActuales = horarioDAO.obtenerHorariosMedico(idUsuario);
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Mis Horarios</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-success">
        <div class="container-fluid">
            <a class="navbar-brand" href="dashboard-medico.jsp"><i class="bi bi-hospital"></i> Sistema Médico</a>
            <div class="collapse navbar-collapse">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item"><a class="nav-link" href="dashboard-medico.jsp"><i class="bi bi-house"></i> Inicio</a></li>
                    <li class="nav-item"><a class="nav-link" href="gestionar-citas.jsp"><i class="bi bi-calendar3"></i> Gestionar Citas</a></li>
                    <li class="nav-item"><a class="nav-link active" href="horarios.jsp"><i class="bi bi-clock"></i> Mis Horarios</a></li>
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
        <div class="row justify-content-center">
            <div class="col-md-7">
                <h2 class="mb-4"><i class="bi bi-clock-history"></i> Mis Horarios de Atención</h2>

                <%
                    String msg = request.getParameter("mensaje");
                    String err = request.getParameter("error");
                    if (msg != null && !msg.isEmpty()) {
                %><div class="alert alert-success"><%= msg %></div><% } %>
                <%  if (err != null && !err.isEmpty()) {
                %><div class="alert alert-danger"><%= err %></div><% } %>

                <div class="card shadow">
                    <div class="card-header bg-success text-white">
                        <h5 class="mb-0">Selecciona tus bloques disponibles</h5>
                    </div>
                    <div class="card-body">
                        <p class="text-muted">Marca las horas en que atiendes pacientes. Los pacientes solo podrán agendar en estos horarios.</p>
                        <form action="HorarioServlet" method="post">
                            <div class="row g-3">
                                <%
                                    String[] todasHoras  = {"08:00","09:00","10:00","11:00","12:00","13:00","14:00","15:00","16:00","17:00"};
                                    String[] todasLabels = {"8:00 AM","9:00 AM","10:00 AM","11:00 AM","12:00 PM","1:00 PM","2:00 PM","3:00 PM","4:00 PM","5:00 PM"};
                                    for (int i = 0; i < todasHoras.length; i++) {
                                        boolean marcada = horasActuales.contains(todasHoras[i]);
                                %>
                                <div class="col-md-4 col-6">
                                    <div class="form-check form-check-inline">
                                        <input class="form-check-input" type="checkbox"
                                               name="horas" value="<%= todasHoras[i] %>"
                                               id="h<%= i %>" <%= marcada ? "checked" : "" %>>
                                        <label class="form-check-label fw-bold" for="h<%= i %>">
                                            <i class="bi bi-clock"></i> <%= todasLabels[i] %>
                                        </label>
                                    </div>
                                </div>
                                <% } %>
                            </div>
                            <hr>
                            <div class="d-grid">
                                <button type="submit" class="btn btn-success btn-lg">
                                    <i class="bi bi-save"></i> Guardar Horarios
                                </button>
                            </div>
                        </form>
                    </div>
                </div>

                <% if (!horasActuales.isEmpty()) { %>
                <div class="card mt-3">
                    <div class="card-body">
                        <h6><i class="bi bi-check-circle text-success"></i> Horarios actuales:</h6>
                        <% for (String h : horasActuales) { %>
                            <span class="badge bg-success me-1 mb-1 fs-6"><%= h %></span>
                        <% } %>
                    </div>
                </div>
                <% } %>
            </div>
        </div>
    </div>
    </body>
</html>
