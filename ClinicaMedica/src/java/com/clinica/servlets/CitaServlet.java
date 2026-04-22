package com.clinica.servlets;

import com.clinica.dao.CitaDAO;
import com.clinica.dao.NotificacionDAO;
import com.clinica.dao.UsuarioDAO;
import com.clinica.dao.HorarioDAO;
import com.clinica.model.Cita;
import com.clinica.model.Notificacion;
import com.clinica.model.Usuario;
import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.text.SimpleDateFormat;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(name = "CitaServlet", urlPatterns = {"/CitaServlet"})
public class CitaServlet extends HttpServlet {

    private final CitaDAO         citaDAO    = new CitaDAO();
    private final NotificacionDAO notifDAO   = new NotificacionDAO();
    private final UsuarioDAO      usuarioDAO = new UsuarioDAO();
    private final HorarioDAO      horarioDAO = new HorarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        if      ("cancelar".equals(accion))  cancelarCita(request, response);
        else if ("confirmar".equals(accion)) confirmarCita(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        if      ("crear".equals(accion))  crearCita(request, response);
        else if ("editar".equals(accion))       editarCita(request, response);
        else if ("reprogramar".equals(accion)) reprogramarCita(request, response);
    }

    private void crearCita(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("idUsuario") == null) {
                response.sendRedirect("index.html"); return;
            }
            int idPaciente = (Integer) session.getAttribute("idUsuario");
            int idMedico   = Integer.parseInt(request.getParameter("idMedico"));
            String esp     = request.getParameter("especialidad");
            Date fecha     = Date.valueOf(request.getParameter("fecha"));
            Time hora      = Time.valueOf(request.getParameter("hora") + ":00");

            if (citaDAO.existeConflictoHorario(idMedico, fecha, hora)) {
                response.sendRedirect("agendar-cita.jsp?error=Ya+existe+una+cita+en+ese+horario"); return;
            }

            Cita cita   = new Cita(idPaciente, idMedico, esp, fecha, hora);
            int idNueva = citaDAO.crearCita(cita);

            if (idNueva > 0) {
                SimpleDateFormat sf = new SimpleDateFormat("dd/MM/yyyy");
                SimpleDateFormat sh = new SimpleDateFormat("hh:mm a");
                Usuario medico   = usuarioDAO.obtenerUsuarioPorId(idMedico);
                Usuario paciente = usuarioDAO.obtenerUsuarioPorId(idPaciente);
                notifDAO.crearNotificacion(new Notificacion(idPaciente, idNueva, "Alta",
                    "Cita creada con " + medico.getNombre() + " para el " + sf.format(fecha) + " a las " + sh.format(hora)));
                notifDAO.crearNotificacion(new Notificacion(idMedico, idNueva, "Alta",
                    "Nueva cita de " + paciente.getNombre() + " para el " + sf.format(fecha) + " a las " + sh.format(hora)));
                response.sendRedirect("mis-citas.jsp?mensaje=Cita+agendada+exitosamente");
            } else {
                response.sendRedirect("agendar-cita.jsp?error=Error+al+crear+la+cita");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("agendar-cita.jsp?error=Error+inesperado");
        }
    }

    private void editarCita(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("idUsuario") == null) {
                response.sendRedirect("index.html"); return;
            }
            int idPaciente = (Integer) session.getAttribute("idUsuario");
            int idCita     = Integer.parseInt(request.getParameter("idCita"));
            int idMedico   = Integer.parseInt(request.getParameter("idMedico"));
            String esp     = request.getParameter("especialidad");
            Date fecha     = Date.valueOf(request.getParameter("fecha"));
            Time hora      = Time.valueOf(request.getParameter("hora") + ":00");

            Cita citaActual = citaDAO.obtenerCitaPorId(idCita);
            if (citaActual == null || citaActual.getIdPaciente() != idPaciente) {
                response.sendRedirect("mis-citas.jsp?error=No+tienes+permiso+para+editar+esta+cita"); return;
            }

            boolean mismoHorario = (idMedico == citaActual.getIdMedico()
                && fecha.equals(citaActual.getFecha())
                && hora.equals(citaActual.getHora()));

            if (!mismoHorario && citaDAO.existeConflictoHorario(idMedico, fecha, hora)) {
                response.sendRedirect("editar-cita.jsp?id=" + idCita + "&error=Ya+existe+una+cita+en+ese+horario"); return;
            }

            boolean exito = citaDAO.editarCita(idCita, idMedico, esp, fecha, hora);

            if (exito) {
                SimpleDateFormat sf = new SimpleDateFormat("dd/MM/yyyy");
                SimpleDateFormat sh = new SimpleDateFormat("hh:mm a");
                Usuario medico   = usuarioDAO.obtenerUsuarioPorId(idMedico);
                Usuario paciente = usuarioDAO.obtenerUsuarioPorId(idPaciente);
                notifDAO.crearNotificacion(new Notificacion(idPaciente, idCita, "Modificacion",
                    "Tu cita fue modificada: " + esp + " con " + medico.getNombre() +
                    " para el " + sf.format(fecha) + " a las " + sh.format(hora)));
                notifDAO.crearNotificacion(new Notificacion(idMedico, idCita, "Modificacion",
                    paciente.getNombre() + " modificó su cita para el " + sf.format(fecha) + " a las " + sh.format(hora)));
                response.sendRedirect("mis-citas.jsp?mensaje=Cita+actualizada+exitosamente");
            } else {
                response.sendRedirect("editar-cita.jsp?id=" + idCita + "&error=Error+al+actualizar+la+cita");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("mis-citas.jsp?error=Error+inesperado+al+editar");
        }
    }

    private void cancelarCita(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            HttpSession session = request.getSession(false);
            int idCita = Integer.parseInt(request.getParameter("id"));
            Cita cita  = citaDAO.obtenerCitaPorId(idCita);

            if (cita != null && citaDAO.cancelarCita(idCita)) {
                SimpleDateFormat sf = new SimpleDateFormat("dd/MM/yyyy");
                SimpleDateFormat sh = new SimpleDateFormat("hh:mm a");
                notifDAO.crearNotificacion(new Notificacion(cita.getIdPaciente(), idCita, "Cancelacion",
                    "Cita cancelada del " + sf.format(cita.getFecha()) + " a las " + sh.format(cita.getHora())));
                notifDAO.crearNotificacion(new Notificacion(cita.getIdMedico(), idCita, "Cancelacion",
                    "Cita cancelada por " + cita.getNombrePaciente() + " del " + sf.format(cita.getFecha())));

                String rol = session != null ? (String) session.getAttribute("rol") : "Paciente";
                response.sendRedirect("Medico".equals(rol)
                    ? "gestionar-citas.jsp?mensaje=Cita+cancelada"
                    : "mis-citas.jsp?mensaje=Cita+cancelada");
            } else {
                response.sendRedirect("mis-citas.jsp?error=Error+al+cancelar");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard-paciente.jsp");
        }
    }

    private void confirmarCita(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int idCita = Integer.parseInt(request.getParameter("id"));
            Cita cita  = citaDAO.obtenerCitaPorId(idCita);
            if (cita != null && citaDAO.confirmarCita(idCita)) {
                SimpleDateFormat sf = new SimpleDateFormat("dd/MM/yyyy");
                SimpleDateFormat sh = new SimpleDateFormat("hh:mm a");
                notifDAO.crearNotificacion(new Notificacion(cita.getIdPaciente(), idCita, "Confirmacion",
                    "Cita confirmada con " + cita.getNombreMedico() +
                    " para el " + sf.format(cita.getFecha()) + " a las " + sh.format(cita.getHora())));
                response.sendRedirect("gestionar-citas.jsp?mensaje=Cita+confirmada");
            } else {
                response.sendRedirect("gestionar-citas.jsp?error=Error+al+confirmar");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("gestionar-citas.jsp");
        }
    }

    private void reprogramarCita(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            HttpSession session = request.getSession(false);
            if (session == null || !"Medico".equals(session.getAttribute("rol"))) {
                response.sendRedirect("index.html"); return;
            }
            int idMedico   = (Integer) session.getAttribute("idUsuario");
            int idCita     = Integer.parseInt(request.getParameter("idCita"));
            int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));
            Date fecha     = Date.valueOf(request.getParameter("fecha"));
            Time hora      = Time.valueOf(request.getParameter("hora") + ":00");

            Cita citaActual = citaDAO.obtenerCitaPorId(idCita);
            if (citaActual == null) {
                response.sendRedirect("gestionar-citas.jsp?error=Cita+no+encontrada"); return;
            }

            boolean mismoHorario = fecha.equals(citaActual.getFecha()) && hora.equals(citaActual.getHora());
            if (!mismoHorario && citaDAO.existeConflictoHorario(idMedico, fecha, hora)) {
                response.sendRedirect("gestionar-citas.jsp?error=Ya+existe+una+cita+en+ese+horario"); return;
            }

            boolean exito = citaDAO.editarCita(idCita, idMedico, citaActual.getEspecialidad(), fecha, hora);

            if (exito) {
                SimpleDateFormat sf = new SimpleDateFormat("dd/MM/yyyy");
                SimpleDateFormat sh = new SimpleDateFormat("hh:mm a");
                String nombreMedico = (String) session.getAttribute("nombre");
                notifDAO.crearNotificacion(new Notificacion(idPaciente, idCita, "Modificacion",
                    "El Dr(a). " + nombreMedico + " reprogramó tu cita para el " +
                    sf.format(fecha) + " a las " + sh.format(hora)));
                response.sendRedirect("gestionar-citas.jsp?mensaje=Cita+reprogramada+exitosamente");
            } else {
                response.sendRedirect("gestionar-citas.jsp?error=Error+al+reprogramar");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("gestionar-citas.jsp?error=Error+inesperado");
        }
    }

}