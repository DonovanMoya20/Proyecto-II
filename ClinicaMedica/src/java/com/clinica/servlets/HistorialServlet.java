package com.clinica.servlets;

import com.clinica.dao.HistorialDAO;
import com.clinica.model.Historial;
import java.io.IOException;
import java.util.ArrayList;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(name = "HistorialServlet", urlPatterns = {"/HistorialServlet"})
public class HistorialServlet extends HttpServlet {

    private final HistorialDAO historialDAO = new HistorialDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("idUsuario") == null) {
            response.sendRedirect("index.html");
            return;
        }

        int    idUsuario = (Integer) session.getAttribute("idUsuario");
        String rol       = (String)  session.getAttribute("rol");

        ArrayList<Historial> historial;

        if ("Paciente".equals(rol)) {
            historial = historialDAO.obtenerHistorialPaciente(idUsuario);

        } else if ("Medico".equals(rol)) {
            String idPacienteParam = request.getParameter("idPaciente");
            if (idPacienteParam != null && !idPacienteParam.isEmpty()) {
                historial = historialDAO.obtenerHistorialPacientePorMedico(
                    Integer.parseInt(idPacienteParam), idUsuario);
                request.setAttribute("filtrando", true);
            } else {
                historial = historialDAO.obtenerHistorialMedico(idUsuario);
                request.setAttribute("filtrando", false);
            }
        } else {
            response.sendRedirect("index.html");
            return;
        }

        request.setAttribute("historial", historial);
        request.getRequestDispatcher("historial.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
