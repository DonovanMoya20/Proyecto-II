package com.clinica.servlets;

import com.clinica.dao.HorarioDAO;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Date;
import java.util.ArrayList;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(name = "HorarioServlet", urlPatterns = {"/HorarioServlet"})
public class HorarioServlet extends HttpServlet {

    private final HorarioDAO horarioDAO = new HorarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");
        if ("disponibles".equals(accion)) {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();

            try {
                int idMedico = Integer.parseInt(request.getParameter("idMedico"));
                Date fecha   = Date.valueOf(request.getParameter("fecha"));
                ArrayList<String> horas = horarioDAO.obtenerHorasDisponibles(idMedico, fecha);

                StringBuilder json = new StringBuilder("[");
                for (int i = 0; i < horas.size(); i++) {
                    json.append("\"").append(horas.get(i)).append("\"");
                    if (i < horas.size() - 1) json.append(",");
                }
                json.append("]");
                out.print(json.toString());
            } catch (Exception e) {
                out.print("[]");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"Medico".equals(session.getAttribute("rol"))) {
            response.sendRedirect("index.html"); return;
        }

        int idMedico = (Integer) session.getAttribute("idUsuario");
        String[] horas = request.getParameterValues("horas"); // puede ser null si no marcó nada

        boolean exito = horarioDAO.guardarHorarios(idMedico, horas);

        if (exito) {
            response.sendRedirect("horarios.jsp?mensaje=Horarios+guardados+correctamente");
        } else {
            response.sendRedirect("horarios.jsp?error=Error+al+guardar+horarios");
        }
    }
}
