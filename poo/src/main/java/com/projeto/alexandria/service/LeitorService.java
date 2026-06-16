package com.projeto.alexandria.service;

import com.projeto.alexandria.domain.model.Leitor;
import com.projeto.alexandria.exception.RegraNegocioException;
import com.projeto.alexandria.repository.LeitorRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class LeitorService {

    private final LeitorRepository leitorRepository;

    @Transactional
    public Leitor salvar(Leitor leitor) {
        return leitorRepository.save(leitor);
    }

    public List<Leitor> listarTodos() {
        return leitorRepository.findAll();
    }

    public Leitor buscarPorId(Long id) {
        return leitorRepository.findById(id)
                .orElseThrow(() -> new RegraNegocioException("Leitor não encontrado."));
    }

    @Transactional
    public void excluir(Long id) {
        Leitor leitor = buscarPorId(id);
        if (leitor.getEmprestimosAtivos() > 0) {
            throw new RegraNegocioException("Não é possível excluir um leitor com empréstimos ativos.");
        }
        leitorRepository.delete(leitor);
    }

    @Transactional
    public Leitor pagarMulta(Long id) {
        Leitor leitor = buscarPorId(id);
        if (!leitor.isPossuiMulta()) {
            throw new RegraNegocioException("O leitor não possui multas pendentes.");
        }
        leitor.setPossuiMulta(false);
        return leitorRepository.save(leitor);
    }
}
