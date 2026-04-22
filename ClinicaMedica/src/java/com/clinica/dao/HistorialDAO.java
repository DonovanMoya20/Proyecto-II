package com.clinica.dao;

import com.clinica.model.Conexion;
import com.clinica.model.Historial;
import java.sql.*;
import java.util.ArrayList;


public class HistorialDAO {

    public ArrayList<Historial> obtenerHistorialPaciente(int idPaciente) {
        String sql =
            "SELECT c.id_cita, c.id_paciente, c.id_medico, " +
            "       c.especialidad, c.fecha, c.hora, c.estado, c.fecha_creacion, " +
            "       u.nombre AS nombre_medico, " +
            "       n.id_nota, n.diagnostico, n.recomendacion, n.fecha_nota " +
            "FROM citas c " +
            "INNER JOIN usuarios u ON c.id_medico = u.id_usuario " +
            "LEFT  JOIN notas_medicas n ON c.id_cita = n.id_cita " +
            "WHERE c.id_paciente = ? " +
            "ORDER BY c.fecha DESC, c.hora DESC";
        return ejecutarConsulta(sql, idPaciente, "paciente");
    }

    public ArrayList<Historial> obtenerHistorialMedico(int idMedico) {
        String sql =
            "SELECT c.id_cita, c.id_paciente, c.id_medico, " +
            "       c.especialidad, c.fecha, c.hora, c.estado, c.fecha_creacion, " +
            "       u.nombre AS nombre_paciente, " +
            "       n.id_nota, n.diagnostico, n.recomendacion, n.fecha_nota " +
            "FROM citas c " +
            "INNER JOIN usuarios u ON c.id_paciente = u.id_usuario " +
            "LEFT  JOIN notas_medicas n ON c.id_cita = n.id_cita " +
            "WHERE c.id_medico = ? " +
            "ORDER BY c.fecha DESC, c.hora DESC";
        return ejecutarConsulta(sql, idMedico, "medico");
    }

    public ArrayList<Historial> obtenerHistorialPacientePorMedico(int idPaciente, int idMedico) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<Historial> lista = new ArrayList<>();
        try {
            conn = Conexion.getConnection();
            if (conn == null) return lista;
            String sql =
                "SELECT c.id_cita, c.id_paciente, c.id_medico, " +
                "       c.especialidad, c.fecha, c.hora, c.estado, c.fecha_creacion, " +
                "       p.nombre AS nombre_paciente, m.nombre AS nombre_medico, " +
                "       n.id_nota, n.diagnostico, n.recomendacion, n.fecha_nota " +
                "FROM citas c " +
                "INNER JOIN usuarios p ON c.id_paciente = p.id_usuario " +
                "INNER JOIN usuarios m ON c.id_medico   = m.id_usuario " +
                "LEFT  JOIN notas_medicas n ON c.id_cita = n.id_cita " +
                "WHERE c.id_paciente = ? AND c.id_medico = ? " +
                "ORDER BY c.fecha DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idPaciente);
            ps.setInt(2, idMedico);
            rs = ps.executeQuery();
            while (rs.next()) {
                Historial h = mapear(rs);
                h.setNombrePaciente(rs.getString("nombre_paciente"));
                h.setNombreMedico(rs.getString("nombre_medico"));
                lista.add(h);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return lista;
    }


    private ArrayList<Historial> ejecutarConsulta(String sql, int idUsuario, String tipo) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<Historial> lista = new ArrayList<>();
        try {
            conn = Conexion.getConnection();
            if (conn == null) return lista;
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            rs = ps.executeQuery();
            while (rs.next()) {
                Historial h = mapear(rs);
                if ("paciente".equals(tipo)) {
                    h.setNombreMedico(rs.getString("nombre_medico"));
                } else {
                    h.setNombrePaciente(rs.getString("nombre_paciente"));
                }
                lista.add(h);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return lista;
    }

    private Historial mapear(ResultSet rs) throws SQLException {
        Historial h = new Historial();
        h.setIdCita(rs.getInt("id_cita"));
        h.setIdPaciente(rs.getInt("id_paciente"));
        h.setIdMedico(rs.getInt("id_medico"));
        h.setEspecialidad(rs.getString("especialidad"));
        h.setFecha(rs.getDate("fecha"));
        h.setHora(rs.getTime("hora"));
        h.setEstado(rs.getString("estado"));
        h.setFechaCreacion(rs.getTimestamp("fecha_creacion"));

        int idNota = rs.getInt("id_nota");
        if (!rs.wasNull()) {
            h.setIdNota(idNota);
            h.setDiagnostico(rs.getString("diagnostico"));
            h.setRecomendacion(rs.getString("recomendacion"));
            h.setFechaNota(rs.getTimestamp("fecha_nota"));
        }
        return h;
    }

    private void cerrar(ResultSet rs, PreparedStatement ps, Connection conn) {
        try { if (rs   != null) rs.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (ps   != null) ps.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (conn != null) Conexion.closeConnection(conn); } catch (Exception e) { e.printStackTrace(); }
    }
}
