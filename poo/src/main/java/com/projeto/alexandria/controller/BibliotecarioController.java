package com.projeto.alexandria.controller;

import com.projeto.alexandria.domain.model.Bibliotecario;
import com.projeto.alexandria.service.BibliotecarioService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/bibliotecarios")
@RequiredArgsConstructor
public class BibliotecarioController {

    private final BibliotecarioService bibliotecarioService;

    @PostMapping
    public ResponseEntity<Bibliotecario> salvar(@RequestBody Bibliotecario bibliotecario) {
        return new ResponseEntity<>(bibliotecarioService.salvar(bibliotecario), HttpStatus.CREATED);
    }

    @GetMapping
    public ResponseEntity<List<Bibliotecario>> listarTodos() {
        return ResponseEntity.ok(bibliotecarioService.listarTodos());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Bibliotecario> buscarPorId(@PathVariable Long id) {
        return ResponseEntity.ok(bibliotecarioService.buscarPorId(id));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Bibliotecario> atualizar(@PathVariable Long id, @RequestBody Bibliotecario bibliotecario) {
        Bibliotecario bibliotecarioExistente = bibliotecarioService.buscarPorId(id);
        bibliotecario.setId(bibliotecarioExistente.getId());
        return ResponseEntity.ok(bibliotecarioService.salvar(bibliotecario));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> excluir(@PathVariable Long id) {
        bibliotecarioService.excluir(id);
        return ResponseEntity.noContent().build();
    }
}
