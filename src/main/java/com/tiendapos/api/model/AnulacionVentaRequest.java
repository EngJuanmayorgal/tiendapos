package com.tiendapos.api.model;

public class AnulacionVentaRequest {

    private Integer idEmpleadoAnulacion;
    private String motivoAnulacion;

    public AnulacionVentaRequest() {
    }

    public Integer getIdEmpleadoAnulacion() {
        return idEmpleadoAnulacion;
    }

    public void setIdEmpleadoAnulacion(Integer idEmpleadoAnulacion) {
        this.idEmpleadoAnulacion = idEmpleadoAnulacion;
    }

    public String getMotivoAnulacion() {
        return motivoAnulacion;
    }

    public void setMotivoAnulacion(String motivoAnulacion) {
        this.motivoAnulacion = motivoAnulacion;
    }
}