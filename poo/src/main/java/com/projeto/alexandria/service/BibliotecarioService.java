package com.projeto.alexandria.service;

import com.projeto.alexandria.domain.model.Bibliotecario;
import com.projeto.alexandria.exception.RegraNegocioException;
import com.projeto.alexandria.repository.BibliotecarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class BibliotecarioService {

    private final BibliotecarioRepository bibliotecarioRepository;

    @Transactional
    public Bibliotecario salvar(Bibliotecario bibliotecario) {
        return bibliotecarioRepository.save(bibliotecario);
    }

    public List<Bibliotecario> listarTodos() {
        return bibliotecarioRepository.findAll();
    }

    public Bibliotecario buscarPorId(Long id) {
        return bibliotecarioRepository.findById(id)
                .orElseThrow(() -> new RegraNegocioException("Bibliotecário não encontrado."));
    }

    @Transactional
    public void excluir(Long id) {
        Bibliotecario bibliotecario = buscarPorId(id);
        bibliotecarioRepository.delete(bibliotecario);
    }
}
