package com.tiendapos.api.controller;

import com.tiendapos.api.config.RecursoNoEncontradoException;
import com.tiendapos.api.model.Miembro;
import com.tiendapos.api.repository.MiembroRepository;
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
@RequestMapping("/api/miembros")
public class MiembroController {

    private final MiembroRepository miembroRepository;

    public MiembroController(MiembroRepository miembroRepository) {
        this.miembroRepository = miembroRepository;
    }

    @GetMapping
    public ResponseEntity<Object> listar() {
        return ResponseEntity.ok(miembroRepository.listarTodos());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Object> obtenerPorId(@PathVariable int id) {
        Optional resultado = (Optional) miembroRepository.buscarPorId(id);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe el miembro con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @PostMapping
    public ResponseEntity<Object> crear(@RequestBody Miembro miembro) {
        validar(miembro);
        return ResponseEntity.status(HttpStatus.CREATED).body(miembroRepository.crear(miembro));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Object> actualizar(@PathVariable int id, @RequestBody Miembro miembro) {
        validar(miembro);
        Optional resultado = (Optional) miembroRepository.actualizar(id, miembro);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe el miembro con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Object> eliminar(@PathVariable int id) {
        if (!miembroRepository.eliminar(id)) {
            throw new RecursoNoEncontradoException("No existe el miembro con id " + id);
        }
        return ResponseEntity.noContent().build();
    }

    private void validar(Miembro m) {
        if (m == null || m.getDocumento() == null || m.getDocumento().isBlank()) {
            throw new IllegalArgumentException("El documento del miembro es obligatorio");
        }
        if (m.getNombre() == null || m.getNombre().isBlank()) {
            throw new IllegalArgumentException("El nombre del miembro es obligatorio");
        }
    }
}