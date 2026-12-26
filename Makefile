.PHONY: generate build verify clean

PATH := $(HOME)/go/bin:$(PATH)
export PATH

generate:
	chmod +x generate.sh && ./generate.sh

build:
	go build ./...

verify: generate build
	go vet ./...
	git diff --exit-code -- gen/

clean:
	rm -rf gen/go/brain gen/go/registry gen/go/legacy_registry gen/go/mcp
