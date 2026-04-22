package com.clinica.servlets;

import com.clinica.dao.UsuarioDAO;
import com.clinica.model.Usuario;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String correo     = request.getParameter("correo");
        String contrasena = request.getParameter("contrasena");

        try {
            Usuario usuario = usuarioDAO.autenticarUsuario(correo, contrasena);

            if (usuario != null) {
                HttpSession session = request.getSession();
                session.setAttribute("usuario",   usuario);
                session.setAttribute("idUsuario", usuario.getIdUsuario());
                session.setAttribute("nombre",    usuario.getNombre());
                session.setAttribute("rol",       usuario.getRol());

                if ("Paciente".equals(usuario.getRol())) {
                    response.sendRedirect("dashboard-paciente.jsp");
                } else {
                    response.sendRedirect("dashboard-medico.jsp");
                }
            } else {
                response.sendRedirect("index.html?error=Correo+o+contrase%C3%B1a+incorrectos");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("index.html?error=Error+al+iniciar+sesi%C3%B3n");
        }
    }
}
