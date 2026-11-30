package com.tiendapos.api.controller;

import com.tiendapos.api.repository.VistaRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/consultas/vistas")
public class VistaController {

    private final VistaRepository vistaRepository;

    public VistaController(VistaRepository vistaRepository) {
        this.vistaRepository = vistaRepository;
    }

    @GetMapping("/inventario-productos")
    public ResponseEntity inventarioProductos() {
        return ResponseEntity.ok(vistaRepository.consultarInventarioProductos());
    }

    @GetMapping("/resumen-ventas")
    public ResponseEntity resumenVentas() {
        return ResponseEntity.ok(vistaRepository.consultarResumenVentas());
    }

    @GetMapping("/ranking-productos")
    public ResponseEntity rankingProductos() {
        return ResponseEntity.ok(vistaRepository.consultarRankingProductos());
    }
}