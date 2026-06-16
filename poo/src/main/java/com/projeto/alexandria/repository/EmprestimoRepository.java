package com.projeto.alexandria.repository;

import com.projeto.alexandria.domain.model.Emprestimo;
import com.projeto.alexandria.domain.model.StatusEmprestimo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EmprestimoRepository extends JpaRepository<Emprestimo, Long> {
    boolean existsByLeitorIdAndLivroIdAndStatus(Long leitorId, Long livroId, StatusEmprestimo status);
}
