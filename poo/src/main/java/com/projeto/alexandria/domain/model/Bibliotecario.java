package com.projeto.alexandria.domain.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;

@Entity
@Data
@EqualsAndHashCode(callSuper = true)
@NoArgsConstructor
public class Bibliotecario extends Usuario {

    @Column(nullable = false, unique = true)
    private String matricula;
}
