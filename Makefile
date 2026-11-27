.PHONY: check preflight smoke deploy promote evals

check:
	python3 scripts/validate_repo.py
	python3 -m unittest discover -s tests -v
	bash -n scripts/preflight.sh scripts/rehearse.sh scripts/promote_dev_test.sh scripts/run_simple_evals.sh

preflight:
	./scripts/preflight.sh

smoke:
	./scripts/rehearse.sh --smoke-only

deploy:
	./scripts/rehearse.sh --deploy

promote:
	./scripts/promote_dev_test.sh --deploy

evals:
	./scripts/run_simple_evals.sh
