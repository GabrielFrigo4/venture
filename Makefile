.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Venture Hub Orchestrator
# ----------------------------------------------------------------

_PY_           = python3
_PY_Windows_NT = python
PYTHON        ?= $(_PY_$(OS))
PY  = $(PYTHON) -B -X utf8
UI  = $(PY) .scripts/_ui.py
HUB = $(PY) .scripts/hub.py

ACTIONS_REPOS = . OptiLaser Orbs

.PHONY: help clone pull upgit status test audit format prettier lint-format hooks ci main clean \
	actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel \
	sync-template sync-template-check

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	$(UI) help-header "Venture Hub - Orquestrador Soberano de Produtos & Startups"
	$(UI) help-sec "Sincronizacao & Repositorios:"
	$(UI) help-cmd "clone"            "Inicializa submodulos publicos e clona OptiLaser via SSH"
	$(UI) help-cmd "main"             "Alterna submodulos e repositorios clonados para a branch main"
	$(UI) help-cmd "pull"             "Atualiza repositorios de venture com o GitHub"
	$(UI) help-cmd "upgit"            "Atualiza todos os repositorios Git encontrados recursivamente"
	$(UI) help-sec "Diagnostico & Status:"
	$(UI) help-cmd "status"           "Exibe status Git resumido dos produtos"
	$(UI) help-cmd "hooks"            "Configura e aplica permissoes canonicas em .githooks"
	$(UI) help-sec "Qualidade & Testes:"
	$(UI) help-cmd "test"             "Valida integridade e sintaxe de shell scripts"
	$(UI) help-cmd "audit"            "Executa auditoria estatica de integridade e padroes"
	$(UI) help-cmd "format"           "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"
	$(UI) help-cmd "prettier"         "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"
	$(UI) help-cmd "lint-format"      "Valida formatacao recursiva sem alterar arquivos"
	$(UI) help-cmd "ci"               "Executa pipeline local completa de validacao"
	$(UI) help-sec "CI/CD & GitHub Actions:"
	$(UI) help-cmd "actions"          "Exibe resumo dos workflows recentes no GitHub Actions"
	$(UI) help-cmd "actions-audit"    "Audita workflows e status de execucao no GitHub Actions"
	$(UI) help-cmd "actions-logs"     "Exibe logs dos workflows com falha"
	$(UI) help-cmd "actions-logs-all" "Exibe logs de todos os workflows recentes"
	$(UI) help-cmd "actions-rerun"    "Reexecuta workflows com falha"
	$(UI) help-cmd "actions-cancel"   "Cancela execucoes em andamento no GitHub Actions"
	$(UI) help-sec "Manutencao & Limpeza:"
	$(UI) help-cmd "clean"            "Remove artefatos temporarios, caches e ambientes virtuais (.venv)"
	$(UI) help-sec "Templates:"
	$(UI) help-cmd "sync-template"       "Propaga Template para o hub (ONLY=...)"
	$(UI) help-cmd "sync-template-check" "Verifica drift do hub em relacao ao Template"

### ================================
### REPOSITORIES ORCHESTRATION
### ================================
clone:
	$(HUB) clone

main:
	$(HUB) main

pull:
	$(HUB) pull

upgit:
	$(HUB) upgit

status:
	$(HUB) status

### ================================
### QUALITY GATES & AUDIT
### ================================
hooks:
	$(HUB) hooks

test:
	$(HUB) test

audit:
	$(HUB) audit

format:
	$(HUB) prettier

prettier: format

lint-format:
	$(HUB) prettier --check

ci: test audit lint-format status
	$(UI) ok "Pipeline local aprovada!"

### ================================
### GITHUB ACTIONS & CI/CD
### ================================
actions:
	$(PY) .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	$(PY) .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	$(PY) .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	$(PY) .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	$(PY) .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	$(PY) .scripts/actions.py cancel $(ACTIONS_REPOS)

### ================================
### CLEANUP
### ================================
clean:
	$(HUB) clean

sync-template:
	$(HUB) sync-template --only "$(ONLY)"

sync-template-check:
	$(HUB) sync-template --check --only "$(ONLY)"
