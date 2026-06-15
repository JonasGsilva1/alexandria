# Alexandria 📚

O **Alexandria** é um sistema de gerenciamento de biblioteca desenvolvido em Java. Este projeto está atualmente em desenvolvimento e foca na estruturação inicial de entidades, repositórios e serviços para gerenciar o acervo e as operações de empréstimo de uma biblioteca.

## Estrutura do Projeto

A arquitetura do projeto está dividida em camadas, refletindo os pacotes principais do código-fonte:

- **modelo**: Contém as classes de domínio que representam as entidades do sistema.
  - `Usuario` (Abstrata), `Leitor`, `Bibliotecario`, `Livro`, `Emprestimo`.
- **repositorio**: Responsável pelo armazenamento e recuperação dos dados (simulação de persistência).
  - `RepositorioLivro`, `RepositorioLeitor`, `RepositorioEmprestimo`.
- **servico**: Contém a lógica de negócio e regras do sistema.
  - `ServicoBiblioteca`, `ServicoEmprestimo`.

## Tecnologias Utilizadas

- **Java**
- **IntelliJ IDEA**

## Como Executar

Por enquanto, o projeto encontra-se em fase de modelagem de classes e testes iniciais de arquitetura. O ponto de entrada padrão da aplicação encontra-se no arquivo `src/Main.java`.

1. Clone o repositório ou baixe o código-fonte.
2. Abra o projeto em sua IDE (recomendado: IntelliJ IDEA).
3. Execute a classe `Main.java` localizada no diretório `src`.

## Status do Projeto

🚧 **Em construção:** Algumas classes (como `Livro` e `Emprestimo`) ainda estão sendo definidas e as lógicas de negócio dos serviços e repositórios serão implementadas nas próximas etapas.
