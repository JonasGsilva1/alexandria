package modelo;

public class Leitor extends Usuario {
    private String cpf;
    private boolean possuiMulta;
    private int emprestimosAtivos;

    public Leitor(int id, String nome, String email, String senha, String cpf) {
        super(id, nome, email, senha);
        this.cpf = cpf;
        this.possuiMulta = false;
        this.emprestimosAtivos = 0;
    }

    @Override
    public String getPerfil() {
        return "Leitor";
    }

    public boolean podeEmprestar() {
        return !possuiMulta && emprestimosAtivos < 3;
    }

    public void incrementarEmprestimos() {
        this.emprestimosAtivos++;
    }

    public void decrementarEmprestimos() {
        if (this.emprestimosAtivos > 0) {
            this.emprestimosAtivos--;
        }
    }

    public String getCpf() { return cpf; }
    public void setCpf(String cpf) { this.cpf =  cpf; }

    public boolean isPossuiMulta() { return possuiMulta; }
    public void setPossuiMulta( boolean possuiMulta) { this.possuiMulta = possuiMulta; }

    public int getEmprestimosAtivos() { return emprestimosAtivos; }

    @Override
    public String toString() {
        return super.toString() +
                " | CPF: " + cpf +
                " | Empréstimos ativos: " + emprestimosAtivos +
                " | Multa Pendente: " + (possuiMulta ? "Sim" : "Não");
    }
}
