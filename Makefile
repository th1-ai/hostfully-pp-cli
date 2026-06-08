.PHONY: build test lint install clean

build:
	go build -o bin/hostfully-pp-cli ./cmd/hostfully-pp-cli

test:
	go test ./...

lint:
	golangci-lint run

install:
	go install ./cmd/hostfully-pp-cli

clean:
	rm -rf bin/

build-mcp:
	go build -o bin/hostfully-pp-mcp ./cmd/hostfully-pp-mcp

install-mcp:
	go install ./cmd/hostfully-pp-mcp

build-all: build build-mcp
