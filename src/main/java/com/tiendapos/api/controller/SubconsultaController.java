package com.tiendapos.api.controller;

import com.tiendapos.api.repository.SubconsultaRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/consultas/subconsultas")
public class SubconsultaController {

    private final SubconsultaRepository subconsultaRepository;

    public SubconsultaController(SubconsultaRepository subconsultaRepository) {
        this.subconsultaRepository = subconsultaRepository;
    }

    @GetMapping("/productos-sobre-promedio-categoria")
    public ResponseEntity<Object> productosSobrePromedioCategoria() {
        return ResponseEntity.ok(subconsultaRepository.productosSobrePromedioCategoria());
    }

    @GetMapping("/productos-sin-ventas")
    public ResponseEntity<Object> productosSinVentas() {
        return ResponseEntity.ok(subconsultaRepository.productosSinVentas());
    }

    @GetMapping("/miembros-sobre-promedio-compras")
    public ResponseEntity<Object> miembrosSobrePromedioCompras() {
        return ResponseEntity.ok(subconsultaRepository.miembrosSobrePromedioCompras());
    }
}