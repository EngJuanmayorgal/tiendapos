package com.tiendapos.api.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Venta {

    private Integer idVenta;
    private LocalDateTime fechaHora;
    private BigDecimal total;
    private String estado;
    private String motivoAnulacion;
    private LocalDateTime fechaHoraAnulacion;
    private Integer idEmpleado;
    private Integer idEmpleadoAnulacion;

    public Venta() {
    }

    public Integer getIdVenta() {
        return idVenta;
    }

    public void setIdVenta(Integer idVenta) {
        this.idVenta = idVenta;
    }

    public LocalDateTime getFechaHora() {
        return fechaHora;
    }

    public void setFechaHora(LocalDateTime fechaHora) {
        this.fechaHora = fechaHora;
    }

    public BigDecimal getTotal() {
        return total;
    }

    public void setTotal(BigDecimal total) {
        this.total = total;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public String getMotivoAnulacion() {
        return motivoAnulacion;
    }

    public void setMotivoAnulacion(String motivoAnulacion) {
        this.motivoAnulacion = motivoAnulacion;
    }

    public LocalDateTime getFechaHoraAnulacion() {
        return fechaHoraAnulacion;
    }

    public void setFechaHoraAnulacion(LocalDateTime fechaHoraAnulacion) {
        this.fechaHoraAnulacion = fechaHoraAnulacion;
    }

    public Integer getIdEmpleado() {
        return idEmpleado;
    }

    public void setIdEmpleado(Integer idEmpleado) {
        this.idEmpleado = idEmpleado;
    }

    public Integer getIdEmpleadoAnulacion() {
        return idEmpleadoAnulacion;
    }

    public void setIdEmpleadoAnulacion(Integer idEmpleadoAnulacion) {
        this.idEmpleadoAnulacion = idEmpleadoAnulacion;
    }
}
