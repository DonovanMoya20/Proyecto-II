package com.clinica.servlets;

import com.clinica.dao.UsuarioDAO;
import com.clinica.model.Usuario;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(name = "RegistroServlet", urlPatterns = {"/RegistroServlet"})
public class RegistroServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String nombre       = request.getParameter("nombre");
            String correo       = request.getParameter("correo");
            String contrasena   = request.getParameter("contrasena");
            String rol          = request.getParameter("rol");
            String telefono     = request.getParameter("telefono");
            String direccion    = request.getParameter("direccion");
            String especialidad = request.getParameter("especialidad");
            if (especialidad != null && especialidad.trim().isEmpty()) {
                especialidad = null;
            }

            if (usuarioDAO.existeCorreo(correo)) {
                response.sendRedirect("registro.jsp?error=El+correo+ya+est%C3%A1+registrado");
                return;
            }

            Usuario usuario = new Usuario(0, nombre, correo, contrasena, rol, especialidad, telefono, direccion);

            if (usuarioDAO.registrarUsuario(usuario)) {
                response.sendRedirect("index.html?mensaje=Registro+exitoso.+Inicia+sesi%C3%B3n");
            } else {
                response.sendRedirect("registro.jsp?error=Error+al+registrar+usuario");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("registro.jsp?error=Error+inesperado");
        }
    }
}
