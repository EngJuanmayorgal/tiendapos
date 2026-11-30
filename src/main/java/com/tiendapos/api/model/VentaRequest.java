package com.tiendapos.api.model;

import java.util.List;

public class VentaRequest {

    private Integer idEmpleado;
    private List<ItemVentaRequest> items;

    public VentaRequest() {
    }

    public Integer getIdEmpleado() {
        return idEmpleado;
    }

    public void setIdEmpleado(Integer idEmpleado) {
        this.idEmpleado = idEmpleado;
    }

    public List<ItemVentaRequest> getItems() {
        return items;
    }

    public void setItems(List<ItemVentaRequest> items) {
        this.items = items;
    }
}