<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.clinica.dao.CitaDAO, com.clinica.dao.NotaMedicaDAO, com.clinica.dao.UsuarioDAO" %>
<%@ page import="com.clinica.model.Cita, com.clinica.model.NotaMedica, com.clinica.model.Usuario" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");
    if (idUsuario == null || !"Medico".equals(rol)) {
        response.sendRedirect("index.html"); return;
    }
    String nombre = (String) session.getAttribute("nombre");

    int idCita     = Integer.parseInt(request.getParameter("idCita"));
    int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));

    CitaDAO citaDAO = new CitaDAO();
    NotaMedicaDAO notaDAO = new NotaMedicaDAO();
    UsuarioDAO usuarioDAO = new UsuarioDAO();

    Cita cita = citaDAO.obtenerCitaPorId(idCita);
    NotaMedica notaExistente = notaDAO.obtenerNotaPorCita(idCita);
    Usuario paciente = usuarioDAO.obtenerUsuarioPorId(idPaciente);

    SimpleDateFormat sdfFecha = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat sdfHora  = new SimpleDateFormat("hh:mm a");
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Nota Médica</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body>
    <nav class="navbar navbar-dark bg-success">
        <div class="container-fluid">
            <a class="navbar-brand" href="dashboard-medico.jsp"><i class="bi bi-hospital"></i> Sistema Médico</a>
            <div class="d-flex align-items-center text-white">
                <span class="me-3">Dr(a). <%= nombre %></span>
                <a href="LogoutServlet" class="btn btn-outline-light btn-sm"><i class="bi bi-box-arrow-right"></i> Cerrar Sesión</a>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <h2 class="mb-4"><i class="bi bi-file-medical"></i> Nota Médica</h2>

                <!-- Info de la cita -->
                <div class="card mb-4 border-success">
                    <div class="card-header bg-success text-white">
                        <h6 class="mb-0"><i class="bi bi-person"></i> Información del Paciente</h6>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6">
                                <p class="mb-1"><strong>Paciente:</strong> <%= paciente.getNombre() %></p>
                                <p class="mb-1"><strong>Especialidad:</strong> <%= cita.getEspecialidad() %></p>
                            </div>
                            <div class="col-md-6">
                                <p class="mb-1"><strong>Fecha:</strong> <%= sdfFecha.format(cita.getFecha()) %></p>
                                <p class="mb-1"><strong>Hora:</strong> <%= sdfHora.format(cita.getHora()) %></p>
                            </div>
                        </div>
                    </div>
                </div>

                <%
                    String err = request.getParameter("error");
                    if (err != null && !err.isEmpty()) {
                %><div class="alert alert-danger"><%= err %></div><% } %>

                <div class="card shadow">
                    <div class="card-header bg-primary text-white">
                        <h5 class="mb-0"><%= notaExistente != null ? "Editar" : "Nueva" %> Nota Médica</h5>
                    </div>
                    <div class="card-body">
                        <form action="NotaMedicaServlet" method="post">
                            <input type="hidden" name="idCita"     value="<%= idCita %>">
                            <input type="hidden" name="idPaciente" value="<%= idPaciente %>">

                            <div class="mb-3">
                                <label class="form-label fw-bold">
                                    <i class="bi bi-clipboard2-pulse text-primary"></i> Diagnóstico
                                </label>
                                <textarea class="form-control" name="diagnostico" rows="4"
                                          placeholder="Describa el diagnóstico del paciente..."><%= notaExistente != null && notaExistente.getDiagnostico() != null ? notaExistente.getDiagnostico() : "" %></textarea>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-bold">
                                    <i class="bi bi-heart-pulse text-success"></i> Recomendaciones / Tratamiento
                                </label>
                                <textarea class="form-control" name="recomendacion" rows="4"
                                          placeholder="Indique las recomendaciones o tratamiento..."><%= notaExistente != null && notaExistente.getRecomendacion() != null ? notaExistente.getRecomendacion() : "" %></textarea>
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary btn-lg">
                                    <i class="bi bi-save"></i> Guardar Nota
                                </button>
                                <a href="historial.jsp" class="btn btn-outline-secondary">
                                    <i class="bi bi-arrow-left"></i> Volver al Historial
                                </a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
    </body>
</html>
