---
description: Regras de domínio Venture Hub para produtos comerciais, R&D aplicado, escolha explícita de licença, ADRs e proteção de dados de clientes.
globs: "**/*"
always_on: true
---

# Padrões de Domínio — Venture Hub (Produtos & R&D Aplicado)

Projetos derivados do `Venture/Template` abrigam produtos comerciais, protótipos de startup, pesquisa aplicada e motores de decisão multi-stack (sem stack fixa imposta pelo template).

## 1. Licenciamento Explícito

- O arquivo `LICENSE` incluído pelo template é apenas um *default* inicial; revise e defina explicitamente a licença final (comercial/proprietária ou open source) **antes** de qualquer publicação externa.
- Quando optar por licença proprietária, utilize `LICENSE.proprietary.example` como base e atualize o `README.md` de forma coerente.

## 2. Decisões Arquiteturais (ADRs)

- Registre escolhas técnicas relevantes (stack, persistência, deploy, trade-offs de performance e segurança) em `docs/adr/` usando `docs/adr/0000-template.md`.
- Preserve o histórico de decisões: ao substituir uma decisão, marque o ADR anterior como *Substituído* e aponte para o novo em vez de apagá-lo.

## 3. Segurança, Dados & Releases Reproduzíveis

- Proibido versionar credenciais, chaves privadas, `.env` reais, dumps de produção ou dados pessoais de clientes.
- Pipelines de build e deploy devem ser determinísticos, fixar versões de ferramentas quando aplicável e falhar fechado (`fail-closed`) se verificações de qualidade ou auditoria de CI não puderem rodar.
- Remover `.agents/` não pode quebrar build, testes, empacotamento nem operação em produção.

## 4. Checklist de Release & Operação

- Revise licença (`LICENSE`), notas de release, migrações de banco/estado e compatibilidade reversa antes de cada tag de produção.
- Garanta smoke tests automatizados dos fluxos críticos (instalação, saúde HTTP/CLI e rollback) no CI antes do deploy.
- Documente variáveis de ambiente obrigatórias, limites operacionais e procedimentos de recuperação em `README.md` e `docs/`.
