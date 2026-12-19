.PHONY: lint check

lint:
	yamllint .
	ansible-lint
	shellcheck bootstrap.sh

check:
	ansible-playbook site.yml --syntax-check
	ansible-inventory --graph
