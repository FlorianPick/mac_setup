.PHONY: lint check test

lint:
	yamllint .
	ansible-lint
	shellcheck -x bootstrap.sh tests/bootstrap_test.sh tests/site_limit_test.sh

check:
	ansible-playbook site.yml --syntax-check
	ansible-inventory --graph

test:
	bash tests/bootstrap_test.sh
	bash tests/site_limit_test.sh
