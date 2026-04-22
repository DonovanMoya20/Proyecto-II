/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.clinica.dao;

import com.clinica.model.Conexion;
import com.clinica.model.Notificacion;
import java.sql.*;
import java.util.ArrayList;
/**
 *
 * @author moyac
 */
public class NotificacionDAO {    
    public boolean crearNotificacion(Notificacion notificacion) {
        Connection conn = null;
        PreparedStatement ps = null;
        boolean exito = false;
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            
            String sql = "INSERT INTO notificaciones (id_usuario, id_cita, accion, mensaje) " +
                        "VALUES (?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, notificacion.getIdUsuario());
            
            if (notificacion.getIdCita() != null) {
                ps.setInt(2, notificacion.getIdCita());
            } else {
                ps.setNull(2, Types.INTEGER);
            }
            
            ps.setString(3, notificacion.getAccion());
            ps.setString(4, notificacion.getMensaje());
            
            int filasAfectadas = ps.executeUpdate();
            exito = (filasAfectadas > 0);
            
            if (exito) {
                System.out.println("✅ Notificación creada");
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error al crear notificación: " + e.getMessage());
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
    
    public ArrayList<Notificacion> obtenerNotificacionesPorUsuario(int idUsuario) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<Notificacion> notificaciones = new ArrayList<>();
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return notificaciones;
            
            String sql = "SELECT * FROM notificaciones " +
                        "WHERE id_usuario = ? " +
                        "ORDER BY fecha_hora DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                Notificacion notif = new Notificacion();
                notif.setIdNotificacion(rs.getInt("id_notificacion"));
                notif.setIdUsuario(rs.getInt("id_usuario"));
                
                int idCita = rs.getInt("id_cita");
                if (!rs.wasNull()) {
                    notif.setIdCita(idCita);
                }
                
                notif.setAccion(rs.getString("accion"));
                notif.setMensaje(rs.getString("mensaje"));
                notif.setLeida(rs.getBoolean("leida"));
                notif.setFechaHora(rs.getTimestamp("fecha_hora"));
                
                notificaciones.add(notif);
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
        return notificaciones;
    }
    
    public boolean marcarComoLeida(int idNotificacion) {
        Connection conn = null;
        PreparedStatement ps = null;
        boolean exito = false;
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            
            String sql = "UPDATE notificaciones SET leida = TRUE WHERE id_notificacion = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idNotificacion);
            
            int filasAfectadas = ps.executeUpdate();
            exito = (filasAfectadas > 0);
            
        } catch (SQLException e) {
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
    
    public int contarNotificacionesNoLeidas(int idUsuario) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        int cantidad = 0;
        
        try {
            conn = Conexion.getConnection();
            if (conn == null) return 0;
            
            String sql = "SELECT COUNT(*) FROM notificaciones " +
                        "WHERE id_usuario = ? AND leida = FALSE";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                cantidad = rs.getInt(1);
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
        return cantidad;
    }

    public void marcarTodasComoLeidas(int idUsuario) {
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return;
            String sql = "UPDATE notificaciones SET leida = TRUE WHERE id_usuario = ? AND leida = FALSE";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (ps != null) ps.close();
                if (conn != null) Conexion.closeConnection(conn);
            } catch (SQLException e) { e.printStackTrace(); }
        }
    }

}