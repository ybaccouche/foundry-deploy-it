.PHONY: check preflight smoke deploy

check:
	python3 scripts/validate_repo.py
	python3 -m unittest discover -s tests -v
	bash -n scripts/preflight.sh scripts/rehearse.sh

preflight:
	./scripts/preflight.sh

smoke:
	./scripts/rehearse.sh --smoke-only

deploy:
	./scripts/rehearse.sh --deploy
