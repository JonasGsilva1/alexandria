package com.projeto.alexandria.controller;

import com.projeto.alexandria.domain.model.Emprestimo;
import com.projeto.alexandria.service.EmprestimoService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/emprestimos")
@RequiredArgsConstructor
public class EmprestimoController {

    private final EmprestimoService emprestimoService;

    @PostMapping("/solicitar")
    public ResponseEntity<Emprestimo> solicitarEmprestimo(
            @RequestParam Long leitorId,
            @RequestParam Long livroId) {
        
        Emprestimo emprestimo = emprestimoService.solicitarEmprestimo(leitorId, livroId);
        return new ResponseEntity<>(emprestimo, HttpStatus.CREATED);
    }

    @PutMapping("/{id}/devolver")
    public ResponseEntity<Emprestimo> devolverEmprestimo(@PathVariable("id") Long id) {
        
        Emprestimo emprestimo = emprestimoService.devolverEmprestimo(id);
        return ResponseEntity.ok(emprestimo);
    }
}
