package com.projeto.alexandria.controller;

import com.projeto.alexandria.domain.model.Reserva;
import com.projeto.alexandria.service.ReservaService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/reservas")
@RequiredArgsConstructor
public class ReservaController {

    private final ReservaService reservaService;

    @PostMapping("/solicitar")
    public ResponseEntity<Reserva> solicitarReserva(
            @RequestParam Long leitorId,
            @RequestParam Long livroId) {
        
        Reserva reserva = reservaService.solicitarReserva(leitorId, livroId);
        return new ResponseEntity<>(reserva, HttpStatus.CREATED);
    }

    @PutMapping("/{id}/cancelar")
    public ResponseEntity<Reserva> cancelarReserva(@PathVariable("id") Long id) {
        Reserva reserva = reservaService.cancelarReserva(id);
        return ResponseEntity.ok(reserva);
    }
}
