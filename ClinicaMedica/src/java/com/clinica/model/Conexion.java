package com.clinica.model;

import java.sql.*;

public class Conexion {
    private static final String URL      = "jdbc:mysql://localhost:3306/clinica_medica";
    private static final String USUARIO  = "root";
    private static final String PASSWORD = "Admin$1234";

    public static Connection getConnection() {
        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(URL, USUARIO, PASSWORD);
        } catch (ClassNotFoundException e) {
            System.err.println("❌ Driver MySQL no encontrado. Verifica que mysql-connector-j esté en Libraries.");
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("❌ Error de conexión: " + e.getMessage());
            e.printStackTrace();
        }
        return conn;
    }

    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
    }
}
