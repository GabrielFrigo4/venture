# {{PROJECT_NAME}}

> {{PROJECT_DESCRIPTION}}

Scaffold de domínio do hub **Venture** para produtos comerciais, pesquisa aplicada e motores de decisão. A camada universal de governança, hooks, CI e auditoria deriva de `Environment/Template`; cada repositório mantém autonomia total sobre stack, licença, suíte de testes e estratégia de entrega.

## Visão Geral

- **Multi-stack sem imposição:** o projeto define sua própria linguagem, runtime e empacotamento (ex.: Go, Rust, Python, TypeScript).
- **Decisões rastreáveis:** decisões arquiteturais e trade-offs relevantes são registrados em `docs/adr/`.
- **Quality gates unificados:** shims `.githooks/` em POSIX `sh` delegam para `.scripts/{lib,hooks,tasks}/`, compartilhados com `.github/workflows/ci.yml` e `Makefile`.
- **Segurança de dados por padrão:** zero segredos, credenciais ou dados de clientes versionados no Git.

## Início Rápido

Inicialize o repositório a partir do template:

```sh
sh init.sh "MeuProduto" "Descrição objetiva do produto" meu-produto
```

Configure hooks e valide o baseline local:

```sh
make hooks
make help
make test
make audit
make ci
```

No Windows nativo sem `make`:

```sh
py -3 -B .scripts/tasks hooks
py -3 -B .scripts/tasks test
py -3 -B .scripts/tasks audit
```

## Política de Licença Explícita

> **Ação obrigatória antes de publicar ou compartilhar código:** defina explicitamente a licença do repositório.

- O arquivo `LICENSE` mantém o texto padrão MIT apenas para compatibilidade de sincronização do template base.
- Para projetos **comerciais, privados ou confidenciais**, substitua `LICENSE` pelo cabeçalho proprietário usando [`LICENSE.proprietary.example`](LICENSE.proprietary.example) como referência (preenchendo `{{PROJECT_NAME}}` e o ano/titular).
- Para projetos **open source**, confirme se a licença escolhida é compatível com todas as dependências distribuídas.

## Registro de Decisões Arquiteturais (ADRs)

Registre escolhas de arquitetura, modelagem de domínio, licenciamento, persistência e deploy em `docs/adr/` numeradas sequencialmente (`0001-titulo.md`, `0002-titulo.md`, ...), copiando [`docs/adr/0000-template.md`](docs/adr/0000-template.md).

- Mantenha cada ADR curto e objetivo: Contexto, Decisão, Alternativas, Consequências e Status.
- Quando uma decisão for substituída, marque a antiga como `Substituído` e aponte para o novo número.

## Release Checklist

- [ ] Licença explícita revisada (`LICENSE` proprietária ou open source confirmada).
- [ ] ADRs atualizadas para mudanças estruturais e de contrato.
- [ ] Varredura de segredos e dados de clientes concluída (zero credenciais ou dumps reais no Git).
- [ ] Artefatos de build/deploy reproduzíveis validados (versões/digests fixados quando aplicável e rollback documentado).
- [ ] `make ci` aprovado localmente e pipeline verde em `.github/workflows/ci.yml`.
- [ ] `README.md`, `TODO.md` e `VERSION` sincronizados com o release.

## Estrutura do Repositório

```text
.
├── .agents/
│   └── rules/
│       ├── clean-code.md
│       ├── principles.md
│       └── venture-domain.md
├── .githooks/
├── .github/
│   └── workflows/
│       └── ci.yml
├── .scripts/
│   ├── audit/
│   ├── hooks/
│   ├── lib/
│   ├── tasks/
│   ├── _compat.py
│   ├── _ui.py
│   ├── actions.py
│   └── ui.sh
├── docs/
│   └── adr/
│       └── 0000-template.md
├── tests/
│   └── test_template_smoke.py
├── AGENTS.md
├── CONTRIBUTING.md
├── init.sh
├── LICENSE
├── LICENSE.proprietary.example
├── Makefile
├── PRINCIPLES.md
├── README.md
├── TODO.md
└── VERSION
```

- **`.agents/rules/`:** regras canônicas herdadas (`clean-code.md`, `principles.md`) e regra de domínio (`venture-domain.md`).
- **`.githooks/`, `.github/workflows/ci.yml`, `.scripts/`:** governança, CI e auditoria estática sincronizadas do `Environment/Template`.
- **`docs/adr/`:** decisões arquiteturais versionadas junto ao código.
- **`LICENSE.proprietary.example`:** modelo explícito de cabeçalho proprietário para substituição do `LICENSE` padrão quando aplicável.
- **`tests/test_template_smoke.py`:** validação mínima de integridade do scaffold.

## Governança

Consulte [PRINCIPLES.md](PRINCIPLES.md), [AGENTS.md](AGENTS.md) e [CONTRIBUTING.md](CONTRIBUTING.md).
