.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Venture Hub Orchestrator
# ----------------------------------------------------------------

.PHONY: help clone pull upgit status test audit format prettier lint-format hooks ci main clean

PRIVATE_REPOS = \
	"OptiLaser:GabrielFrigo4/optilaser"

PRETTIER_FIND = find . -type f \
	\( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
	-not -path "*/OSS/*" -not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
	-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
	-not -path "*/target/*" -not -path "*/.cache/*"

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	_e=$$'\e'; \
	cmd() { printf "    $${_e}[36mmake %-22s$${_e}[0m %s\n" "$$1" "$$2"; }; \
	sec() { printf "\n  $${_e}[1;33m%s$${_e}[0m\n" "$$1"; }; \
	printf "\n  $${_e}[1;37mVenture Hub — Orquestrador Soberano de Produtos & Startups$${_e}[0m\n"; \
	printf "  ===============================================================\n"; \
	sec "Sincronização & Repositórios:"; \
	cmd "clone"          "Inicializa submódulos públicos e clona OptiLaser via SSH"; \
	cmd "main"           "Alterna submódulos e repositórios clonados para a branch main"; \
	cmd "pull"           "Atualiza repositórios de venture com o GitHub"; \
	cmd "upgit"          "Atualiza todos os repositórios Git encontrados recursivamente"; \
	sec "Diagnóstico & Status:"; \
	cmd "status"         "Exibe status Git resumido dos produtos"; \
	cmd "hooks"          "Configura e aplica permissões canônicas em .githooks"; \
	sec "Qualidade & Testes:"; \
	cmd "test"           "Valida integridade e sintaxe de shell scripts"; \
	cmd "audit"          "Executa auditoria estática de integridade e padrões"; \
	cmd "format"         "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"; \
	cmd "prettier"       "Formata recursivamente arquivos (MD, JSON, YAML, HTML, CSS) com Prettier"; \
	cmd "lint-format"    "Valida formatação recursiva sem alterar arquivos"; \
	cmd "ci"             "Executa pipeline local completa de validação"; \
	sec "Manutenção & Limpeza:"; \
	cmd "clean"          "Remove artefatos temporários, caches e ambientes virtuais (.venv)"; \
	echo ""

### ================================
### REPOSITORIES ORCHESTRATION
### ================================
clone:
	if [ -f ".gitmodules" ]; then \
		echo "📦 Inicializando submódulos públicos..."; \
		git submodule update --init --recursive; \
		printf "✅ Submódulos públicos inicializados!\n\n"; \
	fi
	echo "🔐 Verificando repositórios privados..."
	for entry in $(PRIVATE_REPOS); do \
		dir=$${entry%%:*}; \
		repo=$${entry##*:}; \
		if [ -e "$$dir/.git" ]; then \
			echo "  ℹ️  $$dir já clonado."; \
		elif git clone "git@github.com:$$repo.git" "$$dir" 2> "/dev/null"; then \
			echo "  ✅ $$dir clonado com sucesso via SSH!"; \
		elif gh repo clone "$$repo" "$$dir" 2> "/dev/null"; then \
			echo "  ✅ $$dir clonado com sucesso via gh CLI!"; \
		else \
			echo "  ⚠️  $$dir: clone falhou (verifique SSH ou login no gh)."; \
		fi; \
	done
	echo ""
	$(MAKE) main
	echo "🎉 Venture pronto!"

main:
	echo "🌿 Alternando ecossistema para a branch main..."
	if [ -f ".gitmodules" ]; then \
		git submodule foreach --quiet --recursive 'git checkout main 2> "/dev/null" || git switch main 2> "/dev/null" || true' 2> "/dev/null" || true; \
	fi
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if [ -e "$$r/.git" ]; then \
			echo "  🌿 $$r -> main"; \
			git -C "$$r" checkout main 2> "/dev/null" || git -C "$$r" switch main 2> "/dev/null" || echo "  ⚠️  $$r: falha ao alternar para main."; \
		else \
			echo "  ⏭️  $$r: não clonado, pulando."; \
		fi; \
	done
	printf "✅ Repositórios ativos configurados na branch main!\n\n"

pull: main
	if [ -f ".gitmodules" ]; then \
		echo "🔄 Sincronizando submódulos públicos..."; \
		git submodule update --remote --merge 2> "/dev/null" || true; \
	fi
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if [ -e "$$r/.git" ]; then \
			echo "⬇️  Pulling $$r..."; \
			git -C "$$r" pull --ff-only 2> "/dev/null" || git -C "$$r" pull || echo "⚠️  $$r: pull falhou."; \
		fi; \
	done
	echo "✅ Sincronização concluída!"

upgit:
	echo "🔄 Atualizando repositórios Git..."
	find . \( -type d -name ".git" -print -prune \) -o \( -type f -name ".git" -print \) 2> "/dev/null" | awk '{ n=split($$0, a, "/"); print n, $$0 }' | sort -n -k1,1 | cut -d' ' -f2- | while read -r g; do \
		d="$$(dirname "$$g")"; \
		echo "# ----------------------------------------------------------------"; \
		echo "# $$d"; \
		echo "# ----------------------------------------------------------------"; \
		git -C "$$d" pull --ff-only 2> "/dev/null" || git -C "$$d" pull || echo "⚠️  Falha ao atualizar $$d"; \
		echo ""; \
	done
	echo "✅ Repositórios Git atualizados!"

status:
	if [ -f ".gitmodules" ]; then \
		echo "=== 🌐 Submódulos Públicos ==="; \
		git submodule status; \
		echo ""; \
	fi
	echo "=== 🚀 Venture Products ==="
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
	echo "✅ Hooks configurados com sucesso em .githooks!"

test:
	echo "🧪 Validando integridade e scripts de automação..."
	find . -type f -name "*.sh" -not -path "*/.git/*" -not -path "*/OSS/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" -not -path "*/OptiLaser/*" -exec sh -n {} +
	if [ -d ".githooks" ]; then \
		find .githooks -type f -exec sh -n {} +; \
	fi
	echo "✅ Validação de sintaxe aprovada!"

audit: test
	echo "🔍 Executando auditoria estática de integridade e padrões..."
	if [ -d ".githooks" ]; then \
		for h in .githooks/*; do \
			if [ -f "$$h" ] && [ ! -x "$$h" ]; then \
				echo "❌ Gancho sem permissão executável: $$h" >&2; \
				exit 1; \
			fi; \
		done; \
	fi
	for entry in $(PRIVATE_REPOS); do \
		r=$${entry%%:*}; \
		if ! grep -Fxq "$$r/" .gitignore 2> "/dev/null" && ! grep -Fxq "/$$r/" .gitignore 2> "/dev/null" && ! grep -Fxq "$$r" .gitignore 2> "/dev/null"; then \
			echo "❌ Repositório privado ausente do .gitignore: $$r" >&2; \
			exit 1; \
		fi; \
	done
	_tmp=$$(git ls-files | grep -E '(__pycache__/|\.pyc$$|\.DS_Store$$|\.bak$$|\.swp$$|\.tmp$$)' || true); \
	if [ -n "$$_tmp" ]; then \
		echo "❌ Arquivos temporários rastreados: $$_tmp" >&2; \
		exit 1; \
	fi
	git ls-files | while IFS= read -r p; do \
		if [ -f "$$p" ] && grep -q -E '^(<<<<<<< |>>>>>>> )' "$$p" 2> "/dev/null"; then \
			echo "❌ Marcador de conflito encontrado em: $$p" >&2; \
			exit 1; \
		fi; \
	done
	echo "✅ Auditoria estática aprovada!"

format:
	echo "🎨 Formatando arquivos (MD, JSON, YAML, HTML, CSS) com Prettier recursivamente..."
	_run() { $(PRETTIER_FIND) -exec "$$@" --write {} +; }; \
	if command -v prettier > "/dev/null" 2>&1; then \
		_run prettier; \
	elif command -v npx > "/dev/null" 2>&1; then \
		_run npx --yes prettier; \
	else \
		echo "⚠️ Prettier não encontrado no PATH."; \
		exit 0; \
	fi
	echo "✅ Todos os arquivos do Venture foram formatados recursivamente!"

prettier: format

lint-format:
	echo "🔍 Validando formatação (MD, JSON, YAML, HTML, CSS) com Prettier..."
	_run() { $(PRETTIER_FIND) -exec "$$@" --check {} +; }; \
	if command -v prettier > "/dev/null" 2>&1; then \
		_run prettier || exit 1; \
	elif command -v npx > "/dev/null" 2>&1; then \
		_run npx --yes prettier || exit 1; \
	else \
		echo "ℹ️ Prettier não instalado; pulando validação."; \
		exit 0; \
	fi
	echo "✅ Formatação 100% em conformidade!"

ci: test audit lint-format status
	echo "✅ Pipeline local aprovada!"

### ================================
### CLEANUP
### ================================
clean:
	echo "🧹 Limpando artefatos, caches e ambientes virtuais no Venture..."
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
	echo "✅ Limpeza do Venture concluída!"
