package com.projeto.alexandria.repository;

import com.projeto.alexandria.domain.model.Reserva;
import com.projeto.alexandria.domain.model.StatusReserva;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ReservaRepository extends JpaRepository<Reserva, Long> {
    List<Reserva> findByLivroIdAndStatus(Long livroId, StatusReserva status);
    List<Reserva> findByLeitorIdAndStatus(Long leitorId, StatusReserva status);
    boolean existsByLeitorIdAndLivroIdAndStatus(Long leitorId, Long livroId, StatusReserva status);
}
