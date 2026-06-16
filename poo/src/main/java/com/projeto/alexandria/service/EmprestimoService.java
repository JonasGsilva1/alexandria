package com.projeto.alexandria.service;

import com.projeto.alexandria.domain.model.Emprestimo;
import com.projeto.alexandria.domain.model.Leitor;
import com.projeto.alexandria.domain.model.Livro;
import com.projeto.alexandria.domain.model.StatusEmprestimo;
import com.projeto.alexandria.exception.RegraNegocioException;
import com.projeto.alexandria.repository.EmprestimoRepository;
import com.projeto.alexandria.repository.LeitorRepository;
import com.projeto.alexandria.repository.LivroRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;

@Service
@RequiredArgsConstructor
public class EmprestimoService {

    private final EmprestimoRepository emprestimoRepository;
    private final LeitorRepository leitorRepository;
    private final LivroRepository livroRepository;

    @Transactional
    public Emprestimo solicitarEmprestimo(Long leitorId, Long livroId) {
        Leitor leitor = leitorRepository.findById(leitorId)
                .orElseThrow(() -> new RegraNegocioException("Leitor não encontrado."));
        
        Livro livro = livroRepository.findById(livroId)
                .orElseThrow(() -> new RegraNegocioException("Livro não encontrado."));

        // Validações
        if (livro.getQtdeDisponivel() <= 0) {
            throw new RegraNegocioException("O livro não possui cópias disponíveis para empréstimo.");
        }

        if (leitor.isPossuiMulta()) {
            throw new RegraNegocioException("O leitor possui multas pendentes e não pode realizar novos empréstimos.");
        }

        if (leitor.getEmprestimosAtivos() >= 3) {
            throw new RegraNegocioException("O leitor já atingiu o limite máximo de 3 empréstimos ativos simultâneos.");
        }

        // Lógica de Atualização
        livro.setQtdeDisponivel(livro.getQtdeDisponivel() - 1);
        livroRepository.save(livro);

        leitor.setEmprestimosAtivos(leitor.getEmprestimosAtivos() + 1);
        leitorRepository.save(leitor);

        // Criação do Emprestimo
        Emprestimo emprestimo = new Emprestimo();
        emprestimo.setLeitor(leitor);
        emprestimo.setLivro(livro);
        emprestimo.setDataEmprestimo(LocalDate.now());
        emprestimo.setDataPrevistaDevolucao(LocalDate.now().plusDays(14));
        emprestimo.setStatus(StatusEmprestimo.ATIVO);

        return emprestimoRepository.save(emprestimo);
    }

    @Transactional
    public Emprestimo devolverEmprestimo(Long emprestimoId) {
        Emprestimo emprestimo = emprestimoRepository.findById(emprestimoId)
                .orElseThrow(() -> new RegraNegocioException("Empréstimo não encontrado."));

        if (emprestimo.getStatus() != StatusEmprestimo.ATIVO) {
            throw new RegraNegocioException("Este empréstimo já foi devolvido ou está em outro status.");
        }

        LocalDate dataDevolucao = LocalDate.now();
        emprestimo.setDataDevolucaoReal(dataDevolucao);

        Leitor leitor = emprestimo.getLeitor();
        Livro livro = emprestimo.getLivro();

        // Lógica de Multa
        if (dataDevolucao.isAfter(emprestimo.getDataPrevistaDevolucao())) {
            leitor.setPossuiMulta(true);
        }

        // Atualização
        emprestimo.setStatus(StatusEmprestimo.DEVOLVIDO);
        
        livro.setQtdeDisponivel(livro.getQtdeDisponivel() + 1);
        livroRepository.save(livro);

        leitor.setEmprestimosAtivos(leitor.getEmprestimosAtivos() - 1);
        leitorRepository.save(leitor);

        return emprestimoRepository.save(emprestimo);
    }
}
