package com.tiendapos.api.controller;

import com.tiendapos.api.config.RecursoNoEncontradoException;
import com.tiendapos.api.model.Empleado;
import com.tiendapos.api.repository.EmpleadoRepository;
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
@RequestMapping("/api/empleados")
public class EmpleadoController {

    private final EmpleadoRepository empleadoRepository;

    public EmpleadoController(EmpleadoRepository empleadoRepository) {
        this.empleadoRepository = empleadoRepository;
    }

    @GetMapping
    public ResponseEntity<Object> listar() {
        return ResponseEntity.ok(empleadoRepository.listarTodos());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Object> obtenerPorId(@PathVariable int id) {
        Optional resultado = (Optional) empleadoRepository.buscarPorId(id);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe el empleado con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @PostMapping
    public ResponseEntity<Object> crear(@RequestBody Empleado empleado) {
        validar(empleado);
        return ResponseEntity.status(HttpStatus.CREATED).body(empleadoRepository.crear(empleado));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Object> actualizar(@PathVariable int id, @RequestBody Empleado empleado) {
        validar(empleado);
        Optional resultado = (Optional) empleadoRepository.actualizar(id, empleado);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe el empleado con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Object> eliminar(@PathVariable int id) {
        if (!empleadoRepository.eliminar(id)) {
            throw new RecursoNoEncontradoException("No existe el empleado con id " + id);
        }
        return ResponseEntity.noContent().build();
    }

    private void validar(Empleado e) {
        if (e == null || e.getUsuario() == null || e.getUsuario().isBlank()) {
            throw new IllegalArgumentException("El usuario del empleado es obligatorio");
        }
        if (e.getNombre() == null || e.getNombre().isBlank()) {
            throw new IllegalArgumentException("El nombre del empleado es obligatorio");
        }
    }
}