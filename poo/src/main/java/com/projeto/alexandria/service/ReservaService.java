package com.projeto.alexandria.service;

import com.projeto.alexandria.domain.model.Leitor;
import com.projeto.alexandria.domain.model.Livro;
import com.projeto.alexandria.domain.model.Reserva;
import com.projeto.alexandria.domain.model.StatusEmprestimo;
import com.projeto.alexandria.domain.model.StatusReserva;
import com.projeto.alexandria.exception.RegraNegocioException;
import com.projeto.alexandria.repository.EmprestimoRepository;
import com.projeto.alexandria.repository.ReservaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ReservaService {

    private final ReservaRepository reservaRepository;
    private final LeitorService leitorService;
    private final LivroService livroService;
    private final EmprestimoRepository emprestimoRepository;

    @Transactional
    public Reserva solicitarReserva(Long leitorId, Long livroId) {
        Leitor leitor = leitorService.buscarPorId(leitorId);
        Livro livro = livroService.buscarPorId(livroId);

        if (livro.getQtdeDisponivel() > 0) {
            throw new RegraNegocioException("Não é possível reservar um livro que possui cópias disponíveis. Por favor, faça um empréstimo.");
        }

        if (emprestimoRepository.existsByLeitorIdAndLivroIdAndStatus(leitorId, livroId, StatusEmprestimo.ATIVO)) {
            throw new RegraNegocioException("Você já possui um empréstimo ativo deste livro.");
        }

        if (reservaRepository.existsByLeitorIdAndLivroIdAndStatus(leitorId, livroId, StatusReserva.ATIVA)) {
            throw new RegraNegocioException("Você já possui uma reserva ativa para este livro.");
        }

        Reserva reserva = new Reserva();
        reserva.setLeitor(leitor);
        reserva.setLivro(livro);
        reserva.setDataReserva(LocalDate.now());
        reserva.setStatus(StatusReserva.ATIVA);

        return reservaRepository.save(reserva);
    }

    @Transactional
    public Reserva cancelarReserva(Long reservaId) {
        Reserva reserva = reservaRepository.findById(reservaId)
                .orElseThrow(() -> new RegraNegocioException("Reserva não encontrada."));

        if (reserva.getStatus() != StatusReserva.ATIVA) {
            throw new RegraNegocioException("Apenas reservas ativas podem ser canceladas.");
        }

        reserva.setStatus(StatusReserva.CANCELADA);
        return reservaRepository.save(reserva);
    }
}
