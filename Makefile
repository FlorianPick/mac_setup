.PHONY: lint check test

lint:
	yamllint .
	ansible-lint

check:
	ansible-playbook site.yml --syntax-check
	ansible-inventory --graph
