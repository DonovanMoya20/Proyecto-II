package com.clinica.servlets;

import com.clinica.dao.NotaMedicaDAO;
import com.clinica.model.NotaMedica;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(name = "NotaMedicaServlet", urlPatterns = {"/NotaMedicaServlet"})
public class NotaMedicaServlet extends HttpServlet {

    private final NotaMedicaDAO notaDAO = new NotaMedicaDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"Medico".equals(session.getAttribute("rol"))) {
            response.sendRedirect("index.html"); return;
        }

        try {
            int idMedico   = (Integer) session.getAttribute("idUsuario");
            int idCita     = Integer.parseInt(request.getParameter("idCita"));
            int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));
            String diagnostico   = request.getParameter("diagnostico");
            String recomendacion = request.getParameter("recomendacion");

            NotaMedica nota = new NotaMedica(idCita, idMedico, idPaciente, diagnostico, recomendacion);
            boolean exito = notaDAO.guardarNota(nota);

            if (exito) {
                response.sendRedirect("historial.jsp?mensaje=Nota+m%C3%A9dica+guardada+correctamente");
            } else {
                response.sendRedirect("nota-medica.jsp?idCita=" + idCita + "&idPaciente=" + idPaciente + "&error=Error+al+guardar+nota");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("historial.jsp?error=Error+inesperado");
        }
    }
}
