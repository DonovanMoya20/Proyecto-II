package com.clinica.model;

import java.sql.Date;
import java.sql.Time;
import java.sql.Timestamp;

public class Historial {

    private int    idCita;
    private int    idPaciente;
    private int    idMedico;
    private String nombrePaciente;
    private String nombreMedico;
    private String especialidad;
    private Date   fecha;
    private Time   hora;
    private String estado;
    private Timestamp fechaCreacion;
    private Integer idNota;
    private String  diagnostico;
    private String  recomendacion;
    private Timestamp fechaNota;

    public Historial() {}

    public int    getIdCita()              { return idCita; }
    public void   setIdCita(int v)         { this.idCita = v; }

    public int    getIdPaciente()          { return idPaciente; }
    public void   setIdPaciente(int v)     { this.idPaciente = v; }

    public int    getIdMedico()            { return idMedico; }
    public void   setIdMedico(int v)       { this.idMedico = v; }

    public String getNombrePaciente()      { return nombrePaciente; }
    public void   setNombrePaciente(String v) { this.nombrePaciente = v; }

    public String getNombreMedico()        { return nombreMedico; }
    public void   setNombreMedico(String v)   { this.nombreMedico = v; }

    public String getEspecialidad()        { return especialidad; }
    public void   setEspecialidad(String v)   { this.especialidad = v; }

    public Date   getFecha()               { return fecha; }
    public void   setFecha(Date v)         { this.fecha = v; }

    public Time   getHora()                { return hora; }
    public void   setHora(Time v)          { this.hora = v; }

    public String getEstado()              { return estado; }
    public void   setEstado(String v)      { this.estado = v; }

    public Timestamp getFechaCreacion()         { return fechaCreacion; }
    public void      setFechaCreacion(Timestamp v) { this.fechaCreacion = v; }

    public Integer getIdNota()             { return idNota; }
    public void    setIdNota(Integer v)    { this.idNota = v; }

    public String  getDiagnostico()        { return diagnostico; }
    public void    setDiagnostico(String v)   { this.diagnostico = v; }

    public String  getRecomendacion()      { return recomendacion; }
    public void    setRecomendacion(String v) { this.recomendacion = v; }

    public Timestamp getFechaNota()             { return fechaNota; }
    public void      setFechaNota(Timestamp v)  { this.fechaNota = v; }

    public boolean tieneNota() {
        return idNota != null;
    }
}
