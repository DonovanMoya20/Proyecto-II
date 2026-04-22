package com.clinica.model;

import java.sql.Timestamp;

public class NotaMedica {

    private int idNota;
    private int idCita;
    private int idMedico;
    private int idPaciente;
    private String diagnostico;
    private String recomendacion;
    private Timestamp fechaNota;
    private String nombreMedico;
    private String nombrePaciente;
    private String especialidad;

    public NotaMedica() {}

    public NotaMedica(int idCita, int idMedico, int idPaciente, String diagnostico, String recomendacion) {
        this.idCita        = idCita;
        this.idMedico      = idMedico;
        this.idPaciente    = idPaciente;
        this.diagnostico   = diagnostico;
        this.recomendacion = recomendacion;
    }

    public int       getIdNota()            { return idNota; }
    public void      setIdNota(int v)       { this.idNota = v; }
    public int       getIdCita()            { return idCita; }
    public void      setIdCita(int v)       { this.idCita = v; }
    public int       getIdMedico()          { return idMedico; }
    public void      setIdMedico(int v)     { this.idMedico = v; }
    public int       getIdPaciente()        { return idPaciente; }
    public void      setIdPaciente(int v)   { this.idPaciente = v; }
    public String    getDiagnostico()       { return diagnostico; }
    public void      setDiagnostico(String v)    { this.diagnostico = v; }
    public String    getRecomendacion()     { return recomendacion; }
    public void      setRecomendacion(String v)  { this.recomendacion = v; }
    public Timestamp getFechaNota()         { return fechaNota; }
    public void      setFechaNota(Timestamp v)   { this.fechaNota = v; }
    public String    getNombreMedico()      { return nombreMedico; }
    public void      setNombreMedico(String v)   { this.nombreMedico = v; }
    public String    getNombrePaciente()    { return nombrePaciente; }
    public void      setNombrePaciente(String v) { this.nombrePaciente = v; }
    public String    getEspecialidad()      { return especialidad; }
    public void      setEspecialidad(String v)   { this.especialidad = v; }
}
