package com.clinica.model;

import java.sql.Timestamp;

public class Notificacion {

    private int idNotificacion;
    private int idUsuario;
    private Integer idCita;
    private String accion;
    private String mensaje;
    private boolean leida;
    private Timestamp fechaHora;

    public Notificacion() {}

    public Notificacion(int idUsuario, Integer idCita, String accion, String mensaje) {
        this.idUsuario = idUsuario;
        this.idCita    = idCita;
        this.accion    = accion;
        this.mensaje   = mensaje;
        this.leida     = false;
    }

    public int     getIdNotificacion()          { return idNotificacion; }
    public void    setIdNotificacion(int v)     { this.idNotificacion = v; }

    public int     getIdUsuario()               { return idUsuario; }
    public void    setIdUsuario(int v)          { this.idUsuario = v; }

    public Integer getIdCita()                  { return idCita; }
    public void    setIdCita(Integer v)         { this.idCita = v; }

    public String  getAccion()                  { return accion; }
    public void    setAccion(String v)          { this.accion = v; }

    public String  getMensaje()                 { return mensaje; }
    public void    setMensaje(String v)         { this.mensaje = v; }

    public boolean isLeida()                    { return leida; }
    public void    setLeida(boolean v)          { this.leida = v; }

    public Timestamp getFechaHora()             { return fechaHora; }
    public void setFechaHora(Timestamp v)       { this.fechaHora = v; }
}
