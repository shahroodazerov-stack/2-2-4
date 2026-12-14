.PHONY: build audit verify docs screenshots clean

build:
	lake build

audit:
	lake env lean TwoPlusTwo/Audit.lean

verify:
	./scripts/verify.sh

docs:
	./scripts/build_docs.sh

screenshots:
	python3 scripts/screenshots.py

clean:
	lake clean
	rm -f docs/thesis.html
