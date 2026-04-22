/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.clinica.dao;

import com.clinica.model.Conexion;
import com.clinica.model.Cita;
import java.sql.*;
import java.util.ArrayList;
/**
 *
 * @author moyac
 */
public class CitaDAO {
    public int crearCita(Cita cita) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        int idCitaGenerado = -1;
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return -1;
            
            String sql = "INSERT INTO citas (id_paciente, id_medico, especialidad, fecha, hora, estado) " +
                        "VALUES (?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, cita.getIdPaciente());
            ps.setInt(2, cita.getIdMedico());
            ps.setString(3, cita.getEspecialidad());
            ps.setDate(4, cita.getFecha());
            ps.setTime(5, cita.getHora());
            ps.setString(6, cita.getEstado());
            
            int filasAfectadas = ps.executeUpdate();
            
            if (filasAfectadas > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    idCitaGenerado = rs.getInt(1);
                    System.out.println("✅ Cita creada con ID: " + idCitaGenerado);
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error al crear cita: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return idCitaGenerado;
    }
    
    public ArrayList<Cita> obtenerCitasPorPaciente(int idPaciente) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<Cita> citas = new ArrayList<>();
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return citas;
            
            String sql = "SELECT c.*, u.nombre as nombre_medico " +
                        "FROM citas c " +
                        "INNER JOIN usuarios u ON c.id_medico = u.id_usuario " +
                        "WHERE c.id_paciente = ? " +
                        "ORDER BY c.fecha DESC, c.hora DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idPaciente);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                Cita cita = new Cita(
                    rs.getInt("id_cita"),
                    rs.getInt("id_paciente"),
                    rs.getInt("id_medico"),
                    rs.getString("especialidad"),
                    rs.getDate("fecha"),
                    rs.getTime("hora"),
                    rs.getString("estado")
                );
                cita.setNombreMedico(rs.getString("nombre_medico"));
                cita.setFechaCreacion(rs.getTimestamp("fecha_creacion"));
                citas.add(cita);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return citas;
    }
    
    public ArrayList<Cita> obtenerCitasPorMedico(int idMedico) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<Cita> citas = new ArrayList<>();
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return citas;
            
            String sql = "SELECT c.*, u.nombre as nombre_paciente " +
                        "FROM citas c " +
                        "INNER JOIN usuarios u ON c.id_paciente = u.id_usuario " +
                        "WHERE c.id_medico = ? " +
                        "ORDER BY c.fecha DESC, c.hora DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                Cita cita = new Cita(
                    rs.getInt("id_cita"),
                    rs.getInt("id_paciente"),
                    rs.getInt("id_medico"),
                    rs.getString("especialidad"),
                    rs.getDate("fecha"),
                    rs.getTime("hora"),
                    rs.getString("estado")
                );
                cita.setNombrePaciente(rs.getString("nombre_paciente"));
                cita.setFechaCreacion(rs.getTimestamp("fecha_creacion"));
                citas.add(cita);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return citas;
    }
    
    public boolean actualizarEstadoCita(int idCita, String nuevoEstado) {
        Connection conn = null;
        PreparedStatement ps = null;
        boolean exito = false;
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            
            String sql = "UPDATE citas SET estado = ? WHERE id_cita = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, nuevoEstado);
            ps.setInt(2, idCita);
            
            int filasAfectadas = ps.executeUpdate();
            exito = (filasAfectadas > 0);
            
            if (exito) {
                System.out.println("✅ Estado de cita actualizado a: " + nuevoEstado);
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error al actualizar estado: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return exito;
    }
    
    public boolean cancelarCita(int idCita) {
        return actualizarEstadoCita(idCita, "Cancelada");
    }
    
    public boolean confirmarCita(int idCita) {
        return actualizarEstadoCita(idCita, "Confirmada");
    }
    
    public Cita obtenerCitaPorId(int idCita) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        Cita cita = null;
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return null;
            
            String sql = "SELECT c.*, " +
                        "p.nombre as nombre_paciente, " +
                        "m.nombre as nombre_medico " +
                        "FROM citas c " +
                        "INNER JOIN usuarios p ON c.id_paciente = p.id_usuario " +
                        "INNER JOIN usuarios m ON c.id_medico = m.id_usuario " +
                        "WHERE c.id_cita = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idCita);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                cita = new Cita(
                    rs.getInt("id_cita"),
                    rs.getInt("id_paciente"),
                    rs.getInt("id_medico"),
                    rs.getString("especialidad"),
                    rs.getDate("fecha"),
                    rs.getTime("hora"),
                    rs.getString("estado")
                );
                cita.setNombrePaciente(rs.getString("nombre_paciente"));
                cita.setNombreMedico(rs.getString("nombre_medico"));
                cita.setFechaCreacion(rs.getTimestamp("fecha_creacion"));
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return cita;
    }
    
    public boolean existeConflictoHorario(int idMedico, Date fecha, Time hora) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        boolean existe = false;
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            
            String sql = "SELECT COUNT(*) FROM citas " +
                        "WHERE id_medico = ? AND fecha = ? AND hora = ? " +
                        "AND estado != 'Cancelada'";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            ps.setDate(2, fecha);
            ps.setTime(3, hora);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                existe = (rs.getInt(1) > 0);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return existe;
    }

    public boolean editarCita(int idCita, int idMedico, String especialidad, Date fecha, Time hora) {
        Connection conn = null;
        PreparedStatement ps = null;
        boolean exito = false;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            String sql = "UPDATE citas SET id_medico=?, especialidad=?, fecha=?, hora=?, estado='Pendiente' WHERE id_cita=?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            ps.setString(2, especialidad);
            ps.setDate(3, fecha);
            ps.setTime(4, hora);
            ps.setInt(5, idCita);
            exito = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("❌ Error al editar cita: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) { e.printStackTrace(); }
        }
        return exito;
    }

}