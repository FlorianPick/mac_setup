.PHONY: lint check test

lint:
	yamllint .
	ansible-lint
	shellcheck bootstrap.sh tests/site_limit_test.sh

check:
	ansible-playbook site.yml --syntax-check
	ansible-inventory --graph

test:
	bash tests/site_limit_test.sh
