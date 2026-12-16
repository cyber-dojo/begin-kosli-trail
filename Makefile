# Runs the shunit2 suite in tests/, which reads action.yml with yq (on PATH,
# or the image test.env pins, run in docker).

.PHONY: test

test:
	./tests/run_tests.sh
