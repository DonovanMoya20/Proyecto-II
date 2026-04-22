package com.clinica.dao;

import com.clinica.model.Conexion;
import com.clinica.model.Usuario;
import java.sql.*;
import java.util.ArrayList;

public class UsuarioDAO {

    public boolean registrarUsuario(Usuario usuario) {
        Connection conn = null;
        PreparedStatement ps = null;
        boolean exito = false;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            String sql = "INSERT INTO usuarios (nombre, correo, contrasena, rol, especialidad, telefono, direccion) VALUES (?,?,?,?,?,?,?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, usuario.getNombre());
            ps.setString(2, usuario.getCorreo());
            ps.setString(3, usuario.getContrasena());
            ps.setString(4, usuario.getRol());
            ps.setString(5, usuario.getEspecialidad());
            ps.setString(6, usuario.getTelefono());
            ps.setString(7, usuario.getDireccion());
            exito = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("❌ Error al registrar: " + e.getMessage());
        } finally {
            cerrar(null, ps, conn);
        }
        return exito;
    }

    public Usuario autenticarUsuario(String correo, String contrasena) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return null;
            String sql = "SELECT * FROM usuarios WHERE correo = ? AND contrasena = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, correo);
            ps.setString(2, contrasena);
            rs = ps.executeQuery();
            if (rs.next()) {
                Usuario u = mapear(rs);
                u.setFechaRegistro(rs.getTimestamp("fecha_registro"));
                return u;
            }
        } catch (SQLException e) {
            System.err.println("❌ Error al autenticar: " + e.getMessage());
        } finally {
            cerrar(rs, ps, conn);
        }
        return null;
    }

    public boolean existeCorreo(String correo) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return false;
            ps = conn.prepareStatement("SELECT COUNT(*) FROM usuarios WHERE correo = ?");
            ps.setString(1, correo);
            rs = ps.executeQuery();
            return rs.next() && rs.getInt(1) > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return false;
    }

    public ArrayList<Usuario> obtenerMedicos() {
        return obtenerMedicosPorEspecialidad(null);
    }

    public ArrayList<Usuario> obtenerMedicosPorEspecialidad(String especialidad) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        ArrayList<Usuario> lista = new ArrayList<>();
        try {
            conn = Conexion.getConnection();
            if (conn == null) return lista;
            String sql = especialidad == null
                ? "SELECT * FROM usuarios WHERE rol = 'Medico' ORDER BY nombre"
                : "SELECT * FROM usuarios WHERE rol = 'Medico' AND especialidad = ? ORDER BY nombre";
            ps = conn.prepareStatement(sql);
            if (especialidad != null) ps.setString(1, especialidad);
            rs = ps.executeQuery();
            while (rs.next()) lista.add(mapear(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return lista;
    }

    public Usuario obtenerUsuarioPorId(int id) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = Conexion.getConnection();
            if (conn == null) return null;
            ps = conn.prepareStatement("SELECT * FROM usuarios WHERE id_usuario = ?");
            ps.setInt(1, id);
            rs = ps.executeQuery();
            if (rs.next()) return mapear(rs);
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            cerrar(rs, ps, conn);
        }
        return null;
    }

    private Usuario mapear(ResultSet rs) throws SQLException {
        return new Usuario(
            rs.getInt("id_usuario"),
            rs.getString("nombre"),
            rs.getString("correo"),
            rs.getString("contrasena"),
            rs.getString("rol"),
            rs.getString("especialidad"),
            rs.getString("telefono"),
            rs.getString("direccion")
        );
    }

    private void cerrar(ResultSet rs, PreparedStatement ps, Connection conn) {
        try { if (rs   != null) rs.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (ps   != null) ps.close();   } catch (SQLException e) { e.printStackTrace(); }
        try { if (conn != null) Conexion.closeConnection(conn); } catch (Exception e) { e.printStackTrace(); }
    }
}
