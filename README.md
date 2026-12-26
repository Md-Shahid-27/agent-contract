# agent-contract

Single source of truth for shared **Protobuf contracts and generated Go/Python stubs** used by:
- [`agent-registry`](https://github.com/Md-Shahid-27/agent-registry)
- [`agent-service`](https://github.com/Md-Shahid-27/agent-service)
- [`mcp-service`](https://github.com/Md-Shahid-27/mcp-service)

This repo contains **contracts only** — no business logic, no DB models, and no server wiring.

## Layout

```text
agent-contract/
├── proto/
│   ├── brain/v1/brain.proto               # v2 BrainService (Kratos HTTP + gRPC)
│   ├── registry/v1/                       # agents.registry.v1 (Kratos HTTP + gRPC + errors)
│   ├── legacy_registry/v1/registry.proto  # wire-compatible agents.v1.AgentRegistry
│   └── mcp/v1/reads.proto                 # wire-compatible phase.{Reads,Registry,Sandbox}
├── gen/
│   ├── go/                                # Generated Go bindings (root Go module)
│   └── python/                            # Installable Python package (pyproject.toml)
├── generate.sh                            # Regenerates Go (and Python when grpcio-tools installed)
├── Makefile
└── .github/workflows/contracts.yml
```

## Regenerate Stubs

```sh
make generate
make build
```

Requires `protoc`, `protoc-gen-go`, `protoc-gen-go-grpc`, `protoc-gen-go-http`, and `protoc-gen-go-errors` on `PATH`.
Install `grpcio-tools==1.86.1` to also generate Python stubs under `gen/python/agent_contract/`.

## Using in Service Repos

### Go (`agent-registry`)
Once tagged (e.g., `v0.1.0`):

```sh
go get github.com/Md-Shahid-27/agent-contract@v0.1.0
```

Import paths:
- `github.com/Md-Shahid-27/agent-contract/gen/go/brain/v1`
- `github.com/Md-Shahid-27/agent-contract/gen/go/registry/v1`
- `github.com/Md-Shahid-27/agent-contract/gen/go/legacy_registry/v1`
- `github.com/Md-Shahid-27/agent-contract/gen/go/mcp/v1`

For fast local iteration before tagging, use a **local (uncommitted)** `go.work`:

```sh
go work init ./agent-registry ./agent-contract
```

### Python (`agent-service`, `mcp-service`)
```sh
pip install -e ../agent-contract/gen/python
```
(Or pin `agent-contract @ git+https://github.com/Md-Shahid-27/agent-contract.git@v0.1.0#subdirectory=gen/python`.)

## Versioning Rules
- Never change or reuse existing protobuf field numbers.
- Keep `package agents.v1;` (`legacy_registry`) and `package phase;` (`mcp`) unchanged for wire compatibility.
- Author new v2 contracts (`config`, `agent`, `draft`, `version`, `guardrail`, `testcase`, `scenario`, `conversation`) directly under `proto/<module>/v1/`.
