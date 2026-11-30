package com.tiendapos.api.controller;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final JdbcTemplate jdbcTemplate;

    public AuthController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @PostMapping("/login")
    public ResponseEntity login(@RequestBody Map body) {
        String identificador = body.get("usuario") != null ? String.valueOf(body.get("usuario")) : null;
        if (identificador == null || identificador.isBlank()) {
            identificador = body.get("nombre") != null ? String.valueOf(body.get("nombre")) : null;
        }
        String password = body.get("password") != null ? String.valueOf(body.get("password")) : null;

        if (identificador == null || identificador.isBlank() || password == null || password.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Ingresa usuario/nombre y contraseña"));
        }

        List filas = jdbcTemplate.queryForList(
                "SELECT id_empleado, usuario, nombre, contrasena_hash "
                + "FROM empleado "
                + "WHERE LOWER(TRIM(usuario)) = LOWER(TRIM(?)) OR LOWER(TRIM(nombre)) = LOWER(TRIM(?))",
                identificador,
                identificador
        );

        if (filas.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "Credenciales inválidas"));
        }

        Map emp = (Map) filas.get(0);
        String guardada = String.valueOf(emp.get("contrasena_hash")).trim();
        String entrada = password.trim();

        boolean valida = entrada.equals(guardada) || sha256(entrada).equalsIgnoreCase(guardada);

        if (!valida) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "Credenciales inválidas"));
        }

        return ResponseEntity.ok(Map.of(
                "idEmpleado", emp.get("id_empleado"),
                "usuario", emp.get("usuario"),
                "nombre", emp.get("nombre")
        ));
    }

    private String sha256(String texto) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(texto.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (Exception e) {
            return "";
        }
    }
}