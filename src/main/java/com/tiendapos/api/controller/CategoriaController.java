package com.tiendapos.api.controller;

import com.tiendapos.api.config.RecursoNoEncontradoException;
import com.tiendapos.api.model.Categoria;
import com.tiendapos.api.repository.CategoriaRepository;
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
@RequestMapping("/api/categorias")
public class CategoriaController {

    private final CategoriaRepository categoriaRepository;

    public CategoriaController(CategoriaRepository categoriaRepository) {
        this.categoriaRepository = categoriaRepository;
    }

    @GetMapping
    public ResponseEntity<Object> listar() {
        return ResponseEntity.ok(categoriaRepository.listarTodas());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Object> obtenerPorId(@PathVariable int id) {
        Optional resultado = (Optional) categoriaRepository.buscarPorId(id);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe la categoría con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @PostMapping
    public ResponseEntity<Object> crear(@RequestBody Categoria categoria) {
        validar(categoria);
        return ResponseEntity.status(HttpStatus.CREATED).body(categoriaRepository.crear(categoria));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Object> actualizar(@PathVariable int id, @RequestBody Categoria categoria) {
        validar(categoria);
        Optional resultado = (Optional) categoriaRepository.actualizar(id, categoria);
        if (resultado.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe la categoría con id " + id);
        }
        return ResponseEntity.ok(resultado.get());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Object> eliminar(@PathVariable int id) {
        if (!categoriaRepository.eliminar(id)) {
            throw new RecursoNoEncontradoException("No existe la categoría con id " + id);
        }
        return ResponseEntity.noContent().build();
    }

    private void validar(Categoria c) {
        if (c == null || c.getNombre() == null || c.getNombre().isBlank()) {
            throw new IllegalArgumentException("El nombre de la categoría es obligatorio");
        }
    }
}