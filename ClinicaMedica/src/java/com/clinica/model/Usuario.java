package com.clinica.model;

import java.sql.Timestamp;

public class Usuario {

    private int idUsuario;
    private String nombre;
    private String correo;
    private String contrasena;  
    private String rol;
    private String especialidad;
    private String telefono;
    private String direccion;
    private Timestamp fechaRegistro;

    public Usuario() {}

    public Usuario(String nombre, String correo, String contrasena, String rol,
                   String telefono, String direccion) {
        this.nombre     = nombre;
        this.correo     = correo;
        this.contrasena = contrasena;
        this.rol        = rol;
        this.telefono   = telefono;
        this.direccion  = direccion;
    }

    public Usuario(int idUsuario, String nombre, String correo, String contrasena,
                   String rol, String especialidad, String telefono, String direccion) {
        this.idUsuario   = idUsuario;
        this.nombre      = nombre;
        this.correo      = correo;
        this.contrasena  = contrasena;
        this.rol         = rol;
        this.especialidad= especialidad;
        this.telefono    = telefono;
        this.direccion   = direccion;
    }

    public int    getIdUsuario()   { return idUsuario; }
    public void   setIdUsuario(int idUsuario) { this.idUsuario = idUsuario; }

    public String getNombre()      { return nombre; }
    public void   setNombre(String nombre) { this.nombre = nombre; }

    public String getCorreo()      { return correo; }
    public void   setCorreo(String correo) { this.correo = correo; }

    public String getContrasena()  { return contrasena; }
    public void   setContrasena(String contrasena) { this.contrasena = contrasena; }

    public String getRol()         { return rol; }
    public void   setRol(String rol) { this.rol = rol; }

    public String getEspecialidad(){ return especialidad; }
    public void   setEspecialidad(String especialidad) { this.especialidad = especialidad; }

    public String getTelefono()    { return telefono; }
    public void   setTelefono(String telefono) { this.telefono = telefono; }

    public String getDireccion()   { return direccion; }
    public void   setDireccion(String direccion) { this.direccion = direccion; }

    public Timestamp getFechaRegistro() { return fechaRegistro; }
    public void setFechaRegistro(Timestamp fechaRegistro) { this.fechaRegistro = fechaRegistro; }
}
