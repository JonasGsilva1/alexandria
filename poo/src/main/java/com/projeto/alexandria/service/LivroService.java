package com.projeto.alexandria.service;

import com.projeto.alexandria.domain.model.Livro;
import com.projeto.alexandria.exception.RegraNegocioException;
import com.projeto.alexandria.repository.LivroRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class LivroService {

    private final LivroRepository livroRepository;

    @Transactional
    public Livro salvar(Livro livro) {
        if (livro.getQtdeTotal() < livro.getQtdeDisponivel()) {
            throw new RegraNegocioException("A quantidade disponível não pode ser maior que a total.");
        }
        return livroRepository.save(livro);
    }

    public List<Livro> listarTodos() {
        return livroRepository.findAll();
    }

    public Livro buscarPorId(Long id) {
        return livroRepository.findById(id)
                .orElseThrow(() -> new RegraNegocioException("Livro não encontrado."));
    }

    @Transactional
    public void excluir(Long id) {
        Livro livro = buscarPorId(id);
        if (livro.getQtdeDisponivel() < livro.getQtdeTotal()) {
            throw new RegraNegocioException("Não é possível excluir um livro que possui cópias emprestadas.");
        }
        livroRepository.delete(livro);
    }
}
