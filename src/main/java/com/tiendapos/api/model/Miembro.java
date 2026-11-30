package com.tiendapos.api.model;

import java.time.LocalDate;

public class Miembro {

    private Integer idMiembro;
    private String documento;
    private String nombre;
    private String telefono;
    private LocalDate fechaAfiliacion;
    private Boolean autorizaMensajes;
    private String estado;

    public Miembro() {
    }

    public Integer getIdMiembro() {
        return idMiembro;
    }

    public void setIdMiembro(Integer idMiembro) {
        this.idMiembro = idMiembro;
    }

    public String getDocumento() {
        return documento;
    }

    public void setDocumento(String documento) {
        this.documento = documento;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public LocalDate getFechaAfiliacion() {
        return fechaAfiliacion;
    }

    public void setFechaAfiliacion(LocalDate fechaAfiliacion) {
        this.fechaAfiliacion = fechaAfiliacion;
    }

    public Boolean getAutorizaMensajes() {
        return autorizaMensajes;
    }

    public void setAutorizaMensajes(Boolean autorizaMensajes) {
        this.autorizaMensajes = autorizaMensajes;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }
}