package com.clinica.model;

import java.sql.Date;
import java.sql.Time;
import java.sql.Timestamp;

public class Cita {

    private int idCita;
    private int idPaciente;
    private int idMedico;
    private String especialidad;
    private Date fecha;
    private Time hora;
    private String estado;
    private Timestamp fechaCreacion;
    private String nombrePaciente;
    private String nombreMedico;

    public Cita() {}

    public Cita(int idPaciente, int idMedico, String especialidad, Date fecha, Time hora) {
        this.idPaciente  = idPaciente;
        this.idMedico    = idMedico;
        this.especialidad= especialidad;
        this.fecha       = fecha;
        this.hora        = hora;
        this.estado      = "Pendiente";
    }

    public Cita(int idCita, int idPaciente, int idMedico, String especialidad,
                Date fecha, Time hora, String estado) {
        this.idCita      = idCita;
        this.idPaciente  = idPaciente;
        this.idMedico    = idMedico;
        this.especialidad= especialidad;
        this.fecha       = fecha;
        this.hora        = hora;
        this.estado      = estado;
    }

    public int    getIdCita()       { return idCita; }
    public void   setIdCita(int v)  { this.idCita = v; }

    public int    getIdPaciente()   { return idPaciente; }
    public void   setIdPaciente(int v) { this.idPaciente = v; }

    public int    getIdMedico()     { return idMedico; }
    public void   setIdMedico(int v){ this.idMedico = v; }

    public String getEspecialidad() { return especialidad; }
    public void   setEspecialidad(String v) { this.especialidad = v; }

    public Date   getFecha()        { return fecha; }
    public void   setFecha(Date v)  { this.fecha = v; }

    public Time   getHora()         { return hora; }
    public void   setHora(Time v)   { this.hora = v; }

    public String getEstado()       { return estado; }
    public void   setEstado(String v){ this.estado = v; }

    public Timestamp getFechaCreacion()       { return fechaCreacion; }
    public void setFechaCreacion(Timestamp v) { this.fechaCreacion = v; }

    public String getNombrePaciente()         { return nombrePaciente; }
    public void   setNombrePaciente(String v) { this.nombrePaciente = v; }

    public String getNombreMedico()           { return nombreMedico; }
    public void   setNombreMedico(String v)   { this.nombreMedico = v; }
}
