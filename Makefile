.PHONY: check

check:
	sh -n install.sh
	shellcheck -s sh install.sh tests/install.sh tests/gate-layout.sh \
		tests/gate-layout-tests.sh tests/fixtures/bin/sha256sum
	./tests/gate-layout-tests.sh
	./tests/install.sh
