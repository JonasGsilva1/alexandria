package com.projeto.alexandria.controller;

import com.projeto.alexandria.domain.model.Leitor;
import com.projeto.alexandria.service.LeitorService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/leitores")
@RequiredArgsConstructor
public class LeitorController {

    private final LeitorService leitorService;

    @PostMapping
    public ResponseEntity<Leitor> salvar(@RequestBody Leitor leitor) {
        return new ResponseEntity<>(leitorService.salvar(leitor), HttpStatus.CREATED);
    }

    @GetMapping
    public ResponseEntity<List<Leitor>> listarTodos() {
        return ResponseEntity.ok(leitorService.listarTodos());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Leitor> buscarPorId(@PathVariable Long id) {
        return ResponseEntity.ok(leitorService.buscarPorId(id));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Leitor> atualizar(@PathVariable Long id, @RequestBody Leitor leitor) {
        Leitor leitorExistente = leitorService.buscarPorId(id);
        leitor.setId(leitorExistente.getId());
        return ResponseEntity.ok(leitorService.salvar(leitor));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> excluir(@PathVariable Long id) {
        leitorService.excluir(id);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{id}/pagar-multa")
    public ResponseEntity<Leitor> pagarMulta(@PathVariable Long id) {
        return ResponseEntity.ok(leitorService.pagarMulta(id));
    }
}
