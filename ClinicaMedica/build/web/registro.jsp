<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Registro - Sistema de Citas Medicas</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    </head>
    <body class="bg-light">
    <div class="container">
        <div class="row justify-content-center mt-5">
            <div class="col-md-6">
                <div class="text-center mb-4">
                    <i class="bi bi-person-plus-fill text-success" style="font-size: 3rem;"></i>
                    <h2 class="mt-2">Crear Cuenta</h2>
                </div>
                <%
                    String error = request.getParameter("error");
                    if (error != null && !error.isEmpty()) {
                %>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <%= error %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>
                <div class="card shadow">
                    <div class="card-body p-4">
                        <form action="RegistroServlet" method="post" onsubmit="return validarFormulario()">
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-person"></i> Nombre Completo *</label>
                                <input type="text" class="form-control" name="nombre" placeholder="Juan Pérez" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-envelope"></i> Correo Electrónico *</label>
                                <input type="email" class="form-control" name="correo" placeholder="ejemplo@correo.com" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-lock"></i> Contraseña *</label>
                                <input type="password" class="form-control" id="contrasena" name="contrasena" placeholder="Mínimo 6 caracteres" minlength="6" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-telephone"></i> Teléfono *</label>
                                <input type="tel" class="form-control" name="telefono" placeholder="555-1234" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-geo-alt"></i> Dirección *</label>
                                <input type="text" class="form-control" name="direccion" placeholder="Calle Principal 123" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label"><i class="bi bi-person-badge"></i> Tipo de Usuario *</label>
                                <select class="form-select" id="rol" name="rol" onchange="mostrarEspecialidad()" required>
                                    <option value="">Seleccione...</option>
                                    <option value="Paciente">Paciente</option>
                                    <option value="Medico">Médico</option>
                                </select>
                            </div>
                            <div class="mb-3" id="campoEspecialidad" style="display:none;">
                                <label class="form-label"><i class="bi bi-bandaid"></i> Especialidad *</label>
                                <select class="form-select" id="especialidad" name="especialidad">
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
                            <div class="alert alert-info">
                                <small><i class="bi bi-info-circle"></i> Los campos marcados con (*) son obligatorios</small>
                            </div>
                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-success btn-lg">
                                    <i class="bi bi-check-circle"></i> Registrarse
                                </button>
                                <a href="index.html" class="btn btn-outline-secondary">
                                    <i class="bi bi-arrow-left"></i> Volver al Login
                                </a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <script>
        function mostrarEspecialidad() {
            const rol = document.getElementById('rol').value;
            const campo = document.getElementById('campoEspecialidad');
            const sel   = document.getElementById('especialidad');
            if (rol === 'Medico') { campo.style.display = 'block'; sel.required = true; }
            else                  { campo.style.display = 'none';  sel.required = false; sel.value = ''; }
        }
        function validarFormulario() {
            if (document.getElementById('contrasena').value.length < 6) {
                alert('La contraseña debe tener al menos 6 caracteres'); return false;
            }
            if (document.getElementById('rol').value === 'Medico' &&
                !document.getElementById('especialidad').value) {
                alert('Debe seleccionar una especialidad'); return false;
            }
            return true;
        }
    </script>
    </body>
</html>
