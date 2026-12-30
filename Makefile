# `xila-package build` runs this file. `mise run build` gets the header first.
SOURCES = $(wildcard src/*.c src/*.cpp)
HEADER = target/sdk/include/xila/graphics.h
MODULE = target/xila-wasm-c-app.wasm

CPPFLAGS += -I target/sdk/include
CFLAGS = -target wasm32-wasi -Oz -Wall -Wextra -Werror
CXXFLAGS = -fno-exceptions -fno-rtti
# The stack and the maximum of the linear memory, in bytes.
LDFLAGS = -s -Wl,-z,stack-size=16384 -Wl,--max-memory=65536

$(MODULE): $(SOURCES) $(wildcard src/*.h src/*.hpp) $(HEADER) Makefile mise.toml
	zig cc $(CPPFLAGS) $(CFLAGS) $(if $(filter %.cpp,$(SOURCES)),$(CXXFLAGS)) $(LDFLAGS) -o $@ $(SOURCES)

$(HEADER):
	@echo "Run mise run sdk:download first." >&2; exit 1
