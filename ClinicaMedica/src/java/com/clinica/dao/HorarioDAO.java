package com.clinica.dao;

import com.clinica.model.Conexion;
import java.sql.*;
import java.util.ArrayList;

public class HorarioDAO {

    public ArrayList<String> obtenerHorariosMedico(int idMedico) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<String> horas = new ArrayList<>();
        try {
            conn = Conexion.getConnection();
            if (conn == null) return horas;
            String sql = "SELECT hora FROM horarios_medico WHERE id_medico = ? AND activo = TRUE ORDER BY hora";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            rs = ps.executeQuery();
            while (rs.next()) {
                horas.add(rs.getTime("hora").toString().substring(0, 5));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return horas;
    }

    public boolean guardarHorarios(int idMedico, String[] horas) {
        Connection conn = null;
        PreparedStatement psDel = null;
        PreparedStatement psIns = null;
        boolean exito = false;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            conn.setAutoCommit(false);

            psDel = conn.prepareStatement("DELETE FROM horarios_medico WHERE id_medico = ?");
            psDel.setInt(1, idMedico);
            psDel.executeUpdate();

            if (horas != null) {
                psIns = conn.prepareStatement("INSERT INTO horarios_medico (id_medico, hora) VALUES (?, ?)");
                for (String hora : horas) {
                    psIns.setInt(1, idMedico);
                    psIns.setTime(2, Time.valueOf(hora + ":00"));
                    psIns.addBatch();
                }
                psIns.executeBatch();
            }

            conn.commit();
            exito = true;
        } catch (SQLException e) {
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            e.printStackTrace();
        } finally {
            try { if (psDel != null) psDel.close(); } catch (SQLException e) { e.printStackTrace(); }
            cerrar(null, psIns, conn);
        }
        return exito;
    }

    public ArrayList<String> obtenerHorasDisponibles(int idMedico, Date fecha) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<String> disponibles = new ArrayList<>();
        try {
            conn = Conexion.getConnection();
            if (conn == null) return disponibles;
            String sql =
                "SELECT h.hora FROM horarios_medico h " +
                "WHERE h.id_medico = ? AND h.activo = TRUE " +
                "AND h.hora NOT IN (" +
                "  SELECT c.hora FROM citas c " +
                "  WHERE c.id_medico = ? AND c.fecha = ? AND c.estado != 'Cancelada'" +
                ") ORDER BY h.hora";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            ps.setInt(2, idMedico);
            ps.setDate(3, fecha);
            rs = ps.executeQuery();
            while (rs.next()) {
                disponibles.add(rs.getTime("hora").toString().substring(0, 5));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return disponibles;
    }

    private void cerrar(ResultSet rs, PreparedStatement ps, Connection conn) {
        try { if (rs   != null) rs.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (ps   != null) ps.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (conn != null) Conexion.closeConnection(conn); } catch (Exception e) { e.printStackTrace(); }
    }
}
