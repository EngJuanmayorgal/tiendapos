package com.tiendapos.api.controller;

import com.tiendapos.api.model.AnulacionVentaRequest;
import com.tiendapos.api.model.VentaRequest;
import com.tiendapos.api.service.VentaService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/ventas")
public class VentaController {

    private final VentaService ventaService;

    public VentaController(VentaService ventaService) {
        this.ventaService = ventaService;
    }

    @PostMapping
    public ResponseEntity registrarVenta(@RequestBody VentaRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ventaService.registrarVenta(request));
    }

    @PutMapping("/{id}/anular")
    public ResponseEntity anularVenta(@PathVariable int id, @RequestBody AnulacionVentaRequest request) {
        return ResponseEntity.ok(ventaService.anularVenta(id, request));
    }

    @GetMapping
    public ResponseEntity<?> listarVentas() {
        return ResponseEntity.ok(ventaService.listarVentas());
    }

}
