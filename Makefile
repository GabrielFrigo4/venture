.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Venture Hub Orchestrator
# ----------------------------------------------------------------

UI = sh .scripts/ui.sh
ACTIONS_REPOS = . OptiLaser

.PHONY: help clone pull upgit status test audit format prettier lint-format hooks ci main clean \
	actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel

PRIVATE_REPOS = \
	"OptiLaser:GabrielFrigo4/optilaser"

PRETTIER_FIND = find . -type f \
	\( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
	-not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
	-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
	-not -path "*/target/*" -not -path "*/.cache/*"

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. .scripts/ui.sh; \
	_ui_help_header "Venture Hub — Orquestrador Soberano de Produtos & Startups"; \
	_ui_help_sec "Sincronização & Repositórios:"; \
	_ui_help_cmd "clone"          "Inicializa submódulos públicos e clona OptiLaser via SSH"; \
	_ui_help_cmd "main"           "Alterna submódulos e repositórios clonados para a branch main"; \
	_ui_help_cmd "pull"           "Atualiza repositórios de venture com o GitHub"; \
	_ui_help_cmd "upgit"          "Atualiza todos os repositórios Git encontrados recursivamente"; \
	_ui_help_sec "Diagnóstico & Status:"; \
	_ui_help_cmd "status"         "Exibe status Git resumido dos produtos"; \
	_ui_help_cmd "hooks"          "Configura e aplica permissões canônicas em .githooks"; \
	_ui_help_sec "Qualidade & Testes:"; \
	_ui_help_cmd "test"           "Valida integridade e sintaxe de shell scripts"; \
	_ui_help_cmd "audit"          "Executa auditoria estática de integridade e padrões"; \
	_ui_help_cmd "format"         "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"; \
	_ui_help_cmd "prettier"       "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"; \
	_ui_help_cmd "lint-format"    "Valida formatação recursiva sem alterar arquivos"; \
	_ui_help_cmd "ci"             "Executa pipeline local completa de validação"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"        "Exibe resumo dos workflows recentes no GitHub Actions"; \
	_ui_help_cmd "actions-audit"  "Audita workflows e status de execução no GitHub Actions"; \
	_ui_help_cmd "actions-logs"   "Exibe logs dos workflows com falha"; \
	_ui_help_cmd "actions-logs-all" "Exibe logs de todos os workflows recentes"; \
	_ui_help_cmd "actions-rerun"  "Reexecuta workflows com falha"; \
	_ui_help_cmd "actions-cancel" "Cancela execuções em andamento no GitHub Actions"; \
	_ui_help_sec "Manutenção & Limpeza:"; \
	_ui_help_cmd "clean"          "Remove artefatos temporários, caches e ambientes virtuais (.venv)"; \
	echo ""

### ================================
### REPOSITORIES ORCHESTRATION
### ================================
clone:
	if [ -f ".gitmodules" ]; then \
		$(UI) step "Inicializando submódulos públicos..."; \
		git submodule update --init --recursive; \
		$(UI) ok "Submódulos públicos inicializados!"; \
	fi
	$(UI) step "Verificando repositórios privados..."
	for entry in $(PRIVATE_REPOS); do \
		dir=$${entry%%:*}; \
		repo=$${entry##*:}; \
		if [ -e "$$dir/.git" ]; then \
			$(UI) info "$$dir já clonado."; \
		elif git clone "git@github.com:$$repo.git" "$$dir" 2> "/dev/null"; then \
			$(UI) ok "$$dir clonado com sucesso via SSH!"; \
		elif gh repo clone "$$repo" "$$dir" 2> "/dev/null"; then \
			$(UI) ok "$$dir clonado com sucesso via gh CLI!"; \
		else \
			$(UI) warn "$$dir: clone falhou (verifique SSH ou login no gh)."; \
		fi; \
	done
	$(MAKE) main
	$(UI) ok "Venture pronto!"

main:
	$(UI) step "Alternando ecossistema para a branch main..."
	if [ -f ".gitmodules" ]; then \
		git submodule foreach --quiet --recursive 'git checkout main 2> "/dev/null" || git switch main 2> "/dev/null" || true' 2> "/dev/null" || true; \
	fi
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if [ -e "$$r/.git" ]; then \
			$(UI) sub "$$r -> main"; \
			git -C "$$r" checkout main 2> "/dev/null" || git -C "$$r" switch main 2> "/dev/null" || $(UI) warn "$$r: falha ao alternar para main."; \
		else \
			$(UI) info "$$r: não clonado, pulando."; \
		fi; \
	done
	$(UI) ok "Repositórios ativos configurados na branch main!"

pull: main
	if [ -f ".gitmodules" ]; then \
		$(UI) step "Sincronizando submódulos públicos..."; \
		git submodule update --remote --merge 2> "/dev/null" || true; \
	fi
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if [ -e "$$r/.git" ]; then \
			$(UI) sub "Pulling $$r..."; \
			git -C "$$r" pull --ff-only 2> "/dev/null" || git -C "$$r" pull || $(UI) warn "$$r: pull falhou."; \
		fi; \
	done
	$(UI) ok "Sincronização concluída!"

upgit:
	$(UI) step "Atualizando repositórios Git..."
	find . \( -type d -name ".git" -print -prune \) -o \( -type f -name ".git" -print \) 2> "/dev/null" | awk '{ n=split($$0, a, "/"); print n, $$0 }' | sort -n -k1,1 | cut -d' ' -f2- | while read -r g; do \
		d="$$(dirname "$$g")"; \
		$(UI) sub "$$d"; \
		git -C "$$d" pull --ff-only 2> "/dev/null" || git -C "$$d" pull || $(UI) warn "Falha ao atualizar $$d"; \
	done
	$(UI) ok "Repositórios Git atualizados!"

status:
	if [ -f ".gitmodules" ]; then \
		$(UI) step "Submódulos Públicos"; \
		git submodule status; \
		echo ""; \
	fi
	$(UI) step "Venture Products"
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if [ -e "$$r/.git" ]; then \
			echo "[$$(git -C "$$r" branch --show-current 2> "/dev/null" || echo "detached")] $$r:"; \
			git -C "$$r" status -s; \
		else \
			echo "[não clonado] $$r (repositório privado)"; \
		fi; \
	done

### ================================
### QUALITY GATES & AUDIT
### ================================
hooks:
	chmod 0755 .githooks/* 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		[ -e "$$r/.git" ] && git -C "$$r" config core.hooksPath .githooks 2> "/dev/null" || true; \
	done
	$(UI) ok "Hooks configurados com sucesso em .githooks!"

test:
	$(UI) step "Validando integridade e scripts de automação..."
	find . -type f -name "*.sh" -not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" -not -path "*/OptiLaser/*" -exec sh -n {} +
	if [ -d ".githooks" ]; then \
		find .githooks -type f -exec sh -n {} +; \
	fi
	$(UI) ok "Validação de sintaxe aprovada!"

audit: test
	$(UI) step "Executando auditoria estática de integridade e padrões..."
	if [ -d ".githooks" ]; then \
		for h in .githooks/*; do \
			if [ -f "$$h" ] && [ ! -x "$$h" ]; then \
				$(UI) err "Gancho sem permissão executável: $$h"; \
				exit 1; \
			fi; \
		done; \
	fi
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if ! grep -Fxq "$$r/" .gitignore 2> "/dev/null" && ! grep -Fxq "/$$r/" .gitignore 2> "/dev/null" && ! grep -Fxq "$$r" .gitignore 2> "/dev/null"; then \
			$(UI) err "Repositório privado ausente do .gitignore: $$r"; \
			exit 1; \
		fi; \
	done
	_tmp=$$(git ls-files | grep -E '(__pycache__/|\.pyc$$|\.DS_Store$$|\.bak$$|\.swp$$|\.tmp$$)' || true); \
	if [ -n "$$_tmp" ]; then \
		$(UI) err "Arquivos temporários rastreados: $$_tmp"; \
		exit 1; \
	fi
	git ls-files | while IFS= read -r p; do \
		if [ -f "$$p" ] && grep -q -E '^(<<<<<<< |>>>>>>> )' "$$p" 2> "/dev/null"; then \
			$(UI) err "Marcador de conflito encontrado em: $$p"; \
			exit 1; \
		fi; \
	done
	$(UI) ok "Auditoria estática aprovada!"

format:
	$(UI) step "Formatando arquivos (MD, JSON, YAML, HTML, CSS) com Prettier recursivamente..."
	_run() { $(PRETTIER_FIND) -exec "$$@" --write {} +; }; \
	if command -v prettier > "/dev/null" 2>&1; then \
		_run prettier; \
	elif command -v npx > "/dev/null" 2>&1; then \
		_run npx --yes prettier; \
	else \
		$(UI) warn "Prettier não encontrado no PATH."; \
		exit 0; \
	fi
	$(UI) ok "Todos os arquivos do Venture foram formatados recursivamente!"

prettier: format

lint-format:
	$(UI) step "Validando formatação (MD, JSON, YAML, HTML, CSS) com Prettier..."
	_run() { $(PRETTIER_FIND) -exec "$$@" --check {} +; }; \
	if command -v prettier > "/dev/null" 2>&1; then \
		_run prettier || exit 1; \
	elif command -v npx > "/dev/null" 2>&1; then \
		_run npx --yes prettier || exit 1; \
	else \
		$(UI) info "Prettier não instalado; pulando validação."; \
		exit 0; \
	fi
	$(UI) ok "Formatação 100% em conformidade!"

ci: test audit lint-format status
	$(UI) ok "Pipeline local aprovada!"

### ================================
### GITHUB ACTIONS & CI/CD
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)

### ================================
### CLEANUP
### ================================
clean:
	$(UI) step "Limpando artefatos, caches e ambientes virtuais no Venture..."
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if [ -e "$$r/Makefile" ]; then \
			(cd "$$r" && $(MAKE) clean) 2> "/dev/null" || true; \
		fi; \
	done
	rm -rf .venv
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2> "/dev/null" || true
	$(UI) ok "Limpeza do Venture concluída!"

sync-template:
	if [ -n "$(ONLY)" ]; then \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --workspace-root . --only "$(ONLY)"; \
	else \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --workspace-root .; \
	fi

sync-template-check:
	if [ -n "$(ONLY)" ]; then \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --check --workspace-root . --only "$(ONLY)"; \
	else \
		PYTHONDONTWRITEBYTECODE=1 python3 -B .scripts/sync-template.py --check --workspace-root .; \
	fi
