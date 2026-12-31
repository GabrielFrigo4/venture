# 💼 Venture Hub

> **Orquestrador Federado de Produtos de Software, Startups & Motores de Decisão**<br />
> _O ecossistema de soluções de engenharia aplicada ao mercado de Gabriel Frigo._<br />
> 🌐 **Site oficial:** [https://vnt.gabrielfrigo.dev.br](https://vnt.gabrielfrigo.dev.br)

<div align="center">

[![Site](https://img.shields.io/badge/Site-vnt.gabrielfrigo.dev.br-0ea5e9?logo=googlechrome&logoColor=white)](https://vnt.gabrielfrigo.dev.br)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Backend: Go](https://img.shields.io/badge/Backend-Go-00ADD8?logo=go&logoColor=white)](https://go.dev)
[![Engine: OR-Tools](https://img.shields.io/badge/Engine-Google%20OR--Tools-4285F4?logo=google&logoColor=white)](https://developers.google.com/optimization)
[![Database: PocketBase](https://img.shields.io/badge/Database-PocketBase-B8DBE8?logo=pocketbase&logoColor=white)](https://pocketbase.io)
[![CI](https://github.com/GabrielFrigo4/venture/actions/workflows/ci.yml/badge.svg)](https://github.com/GabrielFrigo4/venture/actions/workflows/ci.yml)
[![Ecosystem](https://img.shields.io/badge/Ecosystem-Federated_Hub-purple.svg)](https://github.com/GabrielFrigo4)

</div>

---

## 📖 Visão Geral

O repositório **Venture** orquestra iniciativas comerciais, produtos digitais de alta performance e ferramentas operacionais orientadas a dados e otimização logística:

```mermaid
flowchart TD
    subgraph VH ["💼 Venture Hub"]
        direction LR
        OL["`**OptiLaser**
• Motor de Decisão Logística (VRPTW)
• Go + PocketBase + OR-Tools`"]
        OR["`**Orbs**
• Avaliação Discursiva Local-First
• Tríade Pura (Forge / Pack / Core) • Rust`"]
        OL ~~~ OR
    end
```

---

## 🧩 Os Componentes do Venture

| Componente      | Foco & Responsabilidade                                                               | Tecnologias Centrais                    | Status de Acesso                                                   |
| :-------------- | :------------------------------------------------------------------------------------ | :-------------------------------------- | :----------------------------------------------------------------- |
| **`OptiLaser`** | Roteirização ótima com janelas de tempo, controle de disparos e dashboard operacional | Go, Google OR-Tools, PocketBase, Podman | 🔒 Privado (clonável via `make clone` com credenciais SSH válidas) |
| **`Orbs`**      | Avaliação discursiva _local-first_ auditável (`Forge → Pack → Core`) e laboratório    | Rust (workspace `std`, WASM, CLI)       | 🔒 Privado (`GabrielFrigo4/orbs`)                                  |

---

## 🚀 Como Obter e Operar

Clonagem do Hub e navegação:

```sh
git clone "https://github.com/GabrielFrigo4/venture.git"
cd venture
```

Inicialização do ecossistema (clona o repositório privado OptiLaser via SSH se autorizado):

```sh
make clone
```

### Operações com o Makefile

| Comando       | Descrição                                       |
| :------------ | :---------------------------------------------- |
| `make status` | Verifica estado de sincronização dos submódulos |
| `make pull`   | Atualiza com as branches principais remotas     |
| `make test`   | Executa validações e testes de integridade      |

---

## 📜 Governança e Princípios

- **Princípios de Engenharia:** Consulte [PRINCIPLES.md](PRINCIPLES.md) para os 22 princípios canônicos aplicados.
- **AI Agent Briefing:** Instruções de operação para agentes autônomos em [AGENTS.md](AGENTS.md).
