package com.tiendapos.api.model;

import java.math.BigDecimal;

public class ItemVentaRequest {

    private Integer idProducto;
    private BigDecimal cantidad;

    public ItemVentaRequest() {
    }

    public Integer getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(Integer idProducto) {
        this.idProducto = idProducto;
    }

    public BigDecimal getCantidad() {
        return cantidad;
    }

    public void setCantidad(BigDecimal cantidad) {
        this.cantidad = cantidad;
    }
}