package com.tiendapos.api.controller;

import com.tiendapos.api.config.RecursoNoEncontradoException;
import com.tiendapos.api.model.Promocion;
import com.tiendapos.api.repository.PromocionRepository;
import java.util.Optional;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/promociones")
public class PromocionController {

    private final PromocionRepository promocionRepository;

    public PromocionController(PromocionRepository promocionRepository) {
        this.promocionRepository = promocionRepository;
    }

    @GetMapping
    public ResponseEntity<Object> listar() {
        return ResponseEntity.ok(promocionRepository.listarTodas());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Object> obtenerPorId(@PathVariable int id) {
        Optional resultado = (Optional) promocionRepository.buscarPorId(id);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe la promoción con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @PostMapping
    public ResponseEntity<Object> crear(@RequestBody Promocion promocion) {
        validar(promocion);
        return ResponseEntity.status(HttpStatus.CREATED).body(promocionRepository.crear(promocion));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Object> actualizar(@PathVariable int id, @RequestBody Promocion promocion) {
        validar(promocion);
        Optional resultado = (Optional) promocionRepository.actualizar(id, promocion);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe la promoción con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Object> eliminar(@PathVariable int id) {
        if (!promocionRepository.eliminar(id)) {
            throw new RecursoNoEncontradoException("No existe la promoción con id " + id);
        }
        return ResponseEntity.noContent().build();
    }

    private void validar(Promocion p) {
        if (p == null || p.getCodigo() == null || p.getCodigo().isBlank()) {
            throw new IllegalArgumentException("El código de la promoción es obligatorio");
        }
        if (p.getNombre() == null || p.getNombre().isBlank()) {
            throw new IllegalArgumentException("El nombre de la promoción es obligatorio");
        }
        if (p.getFechaInicio() == null || p.getFechaFin() == null) {
            throw new IllegalArgumentException("Las fechas de inicio y fin son obligatorias");
        }
        if (p.getFechaFin().isBefore(p.getFechaInicio())) {
            throw new IllegalArgumentException("La fecha de fin no puede ser anterior a la fecha de inicio");
        }
    }
}