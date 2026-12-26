#!/bin/sh
set -eu

go mod download
KRATOS_DIR="$(go list -m -f '{{.Dir}}' github.com/go-kratos/kratos/v2)"
if [ -z "$KRATOS_DIR" ] || [ ! -d "$KRATOS_DIR/third_party" ]; then
  echo "ERROR: could not locate kratos third_party directory" >&2
  exit 1
fi
KRATOS_TP="$KRATOS_DIR/third_party"
PROTOC_INC="${PROTOC_INC:-$HOME/.local/protoc/include}"

# Clean generated Go outputs before regenerating so removed protos never leave stale files.
rm -rf gen/go/brain gen/go/registry gen/go/legacy_registry gen/go/mcp
mkdir -p gen/go

# 1. Kratos HTTP + gRPC + error-reason contracts (brain/v1, registry/v1).
protoc -Iproto -I"$KRATOS_TP" -I"$PROTOC_INC" \
  --go_out=gen/go --go_opt=paths=source_relative \
  --go-grpc_out=gen/go --go-grpc_opt=paths=source_relative \
  --go-http_out=gen/go --go-http_opt=paths=source_relative \
  --go-errors_out=gen/go --go-errors_opt=paths=source_relative \
  proto/brain/v1/brain.proto \
  proto/registry/v1/error_reason.proto \
  proto/registry/v1/registry.proto

# 2. Pure gRPC contracts (wire-compatible legacy agents.v1 and mcp phase).
protoc -Iproto -I"$PROTOC_INC" \
  --go_out=gen/go --go_opt=paths=source_relative \
  --go-grpc_out=gen/go --go-grpc_opt=paths=source_relative \
  proto/legacy_registry/v1/registry.proto \
  proto/mcp/v1/reads.proto

# 3. Optional Python stubs (requires grpcio-tools==1.86.1).
PYTHON="${PYTHON:-python3}"
if "$PYTHON" -c "import grpc_tools.protoc" >/dev/null 2>&1; then
  rm -rf gen/python/agent_contract/legacy_registry gen/python/agent_contract/mcp
  mkdir -p gen/python/agent_contract/legacy_registry/v1 gen/python/agent_contract/mcp/v1
  touch gen/python/agent_contract/legacy_registry/__init__.py
  touch gen/python/agent_contract/legacy_registry/v1/__init__.py
  touch gen/python/agent_contract/mcp/__init__.py
  touch gen/python/agent_contract/mcp/v1/__init__.py
  "$PYTHON" -m grpc_tools.protoc -Iproto \
    --python_out=gen/python/agent_contract \
    --grpc_python_out=gen/python/agent_contract \
    proto/legacy_registry/v1/registry.proto \
    proto/mcp/v1/reads.proto
else
  echo "Skipping Python stubs (install grpcio-tools==1.86.1 to generate gen/python/)." >&2
fi
