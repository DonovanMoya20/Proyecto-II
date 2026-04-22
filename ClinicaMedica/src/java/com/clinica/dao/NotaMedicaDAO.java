package com.clinica.dao;

import com.clinica.model.Conexion;
import com.clinica.model.NotaMedica;
import java.sql.*;
import java.util.ArrayList;

public class NotaMedicaDAO {

    public boolean guardarNota(NotaMedica nota) {
        Connection conn = null;
        PreparedStatement ps = null;
        boolean exito = false;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;

            String sqlCheck = "SELECT id_nota FROM notas_medicas WHERE id_cita = ?";
            PreparedStatement psCheck = conn.prepareStatement(sqlCheck);
            psCheck.setInt(1, nota.getIdCita());
            ResultSet rs = psCheck.executeQuery();

            if (rs.next()) {
                String sql = "UPDATE notas_medicas SET diagnostico=?, recomendacion=? WHERE id_cita=?";
                ps = conn.prepareStatement(sql);
                ps.setString(1, nota.getDiagnostico());
                ps.setString(2, nota.getRecomendacion());
                ps.setInt(3, nota.getIdCita());
            } else {
                String sql = "INSERT INTO notas_medicas (id_cita, id_medico, id_paciente, diagnostico, recomendacion) VALUES (?,?,?,?,?)";
                ps = conn.prepareStatement(sql);
                ps.setInt(1, nota.getIdCita());
                ps.setInt(2, nota.getIdMedico());
                ps.setInt(3, nota.getIdPaciente());
                ps.setString(4, nota.getDiagnostico());
                ps.setString(5, nota.getRecomendacion());
            }
            rs.close();
            psCheck.close();

            exito = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(null, ps, conn);
        }
        return exito;
    }

    public NotaMedica obtenerNotaPorCita(int idCita) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return null;
            String sql = "SELECT n.*, m.nombre as nombre_medico FROM notas_medicas n " +
                         "JOIN usuarios m ON n.id_medico = m.id_usuario WHERE n.id_cita = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idCita);
            rs = ps.executeQuery();
            if (rs.next()) {
                NotaMedica nota = new NotaMedica();
                nota.setIdNota(rs.getInt("id_nota"));
                nota.setIdCita(rs.getInt("id_cita"));
                nota.setIdMedico(rs.getInt("id_medico"));
                nota.setIdPaciente(rs.getInt("id_paciente"));
                nota.setDiagnostico(rs.getString("diagnostico"));
                nota.setRecomendacion(rs.getString("recomendacion"));
                nota.setFechaNota(rs.getTimestamp("fecha_nota"));
                nota.setNombreMedico(rs.getString("nombre_medico"));
                return nota;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return null;
    }

    /** Todas las notas de un paciente (para su historial) */
    public ArrayList<NotaMedica> obtenerNotasPorPaciente(int idPaciente) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<NotaMedica> notas = new ArrayList<>();
        try {
            conn = Conexion.getConnection();
            if (conn == null) return notas;
            String sql = "SELECT n.*, m.nombre as nombre_medico, c.especialidad " +
                         "FROM notas_medicas n " +
                         "JOIN usuarios m ON n.id_medico = m.id_usuario " +
                         "JOIN citas c ON n.id_cita = c.id_cita " +
                         "WHERE n.id_paciente = ? ORDER BY n.fecha_nota DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idPaciente);
            rs = ps.executeQuery();
            while (rs.next()) {
                NotaMedica nota = new NotaMedica();
                nota.setIdNota(rs.getInt("id_nota"));
                nota.setIdCita(rs.getInt("id_cita"));
                nota.setIdMedico(rs.getInt("id_medico"));
                nota.setIdPaciente(rs.getInt("id_paciente"));
                nota.setDiagnostico(rs.getString("diagnostico"));
                nota.setRecomendacion(rs.getString("recomendacion"));
                nota.setFechaNota(rs.getTimestamp("fecha_nota"));
                nota.setNombreMedico(rs.getString("nombre_medico"));
                nota.setEspecialidad(rs.getString("especialidad"));
                notas.add(nota);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return notas;
    }

    private void cerrar(ResultSet rs, PreparedStatement ps, Connection conn) {
        try { if (rs   != null) rs.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (ps   != null) ps.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (conn != null) Conexion.closeConnection(conn); } catch (Exception e) { e.printStackTrace(); }
    }
}
