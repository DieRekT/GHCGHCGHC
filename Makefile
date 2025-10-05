.PHONY: dev run audit test package sync strict-clean freeze doctor install-desktop

PY := python3

dev: ## Run in dev mode
	@bash scripts/run_dev.sh

run: dev

audit: ## Re-scan repo and report orphans/duplicates
	@$(PY) tools/repo_audit.py --mode report

test: ## Run tests
	@pytest -q || echo "Tip: create minimal tests under tests/"

package: ## Build polished tar.gz
	@tar -czf idview_polished.tar.gz . && echo "→ idview_polished.tar.gz"

sync: ## Sync from original repo using POLISH_REPORT.json rename_map + excludes
	@$(PY) tools/repo_audit.py --mode sync --apply-map POLISH_REPORT.json
	@$(PY) tools/rewrite_imports.py --map POLISH_REPORT.json --root src

strict-clean: ## Remove any file not reachable per audit (use with care)
	@$(PY) tools/repo_audit.py --mode prune --apply-map POLISH_REPORT.json

freeze: ## Pin deps to requirements.lock.txt
	@$(PY) -m pip freeze > requirements.lock.txt && echo "→ requirements.lock.txt updated"

doctor: ## Quick sanity: import graph + entrypoint import test
	@$(PY) tools/repo_audit.py --mode doctor

install-desktop: ## Install Ubuntu desktop entry + launcher + icon
	@bash scripts/install_desktop.sh


