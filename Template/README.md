# Venture Template

Template soberano da camada 2 para repositórios do hub `Venture`.

- **Camada 1 (Base Universal):** governança, hooks, CI, audit e scripts sincronizados a partir de `Environment/Template`.
- **Camada 2 (Soberania `Venture`):** `Produtos comerciais, startups, pesquisa aplicada e motores de decisão (multi-stack; cada projeto escolhe sua linguagem, runtime, pipeline de CI e licença).`

> [!NOTE]
> Projetos comerciais ou confidenciais devem substituir o arquivo `LICENSE` padrão por uma licença proprietária antes de compartilhar código ou publicar artefatos.

## Sincronização

Execute a partir da raiz do hub `Venture`:

```sh
make sync-template-check
make sync-template
```
