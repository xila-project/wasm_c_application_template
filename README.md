<h1>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/brand/header-dark.svg">
  <img src=".github/brand/header-light.svg" alt="Xila WebAssembly C app template - A C and C++ starter for your first Xila application." width="1280">
</picture>
</h1>

[Documentation](https://www.xila.dev/docs/) ·
[Try Xila](https://platforms.xila.dev/) ·
[Community](https://matrix.to/#/#xila:anneraud.fr)

Build a small WebAssembly (Wasm) application in C or C++ for the Xila embedded OS. The
starter opens a window with a label and a button. Each press of the button
updates the label.

The starter needs a screen. It runs in the browser demonstration, in the Linux
runtime with a window and on a board with a screen.

## Requirements

Use a Linux host with [mise](https://mise.jdx.dev/), Make and curl. mise installs
Zig 0.17.1 (57 MB to download), which contains Clang and the C library of WASI.
It also installs uv, which runs the check. You need no Rust.

## Create your application

1. Select **Use this template** on GitHub and clone your new repository, or
   clone this repository directly.
2. Set your package identifier and version in `xila-package.json`. If you rename
   the module, update its name in `Makefile`, `mise.toml`, `xila-package.json`
   and `shortcuts/main.json`.
3. Edit `src/main.c` to implement your application. The application name and icon
   are in `src/main.c` (the running application) and in `shortcuts/main.json`
   (the launcher).
4. Make the repository your own:
   - Replace the header at the top of this README and delete `.github/brand/`,
     which holds the Xila template header assets and their notice.
   - Replace the "Part of Xila" footer at the bottom of this README.
   - Replace the copyright holder in `LICENSE`, or choose another license.
   - Rewrite the License section below to match.

### Use C++

Rename the source file. The starter is valid C and C++.

```sh
git mv src/main.c src/main.cpp
```

The `Makefile` compiles each `.c` and `.cpp` file in `src/`. It disables
exceptions and run-time type information, because Xila does not support Wasm
exception handling. The C++ standard library is not linked.

The task `ci:check-cpp` checks that `src/main.c` alone is also valid C++. It does
nothing after the rename. Delete the task and its step in the workflow when your
application has more than this file.

## Build and check the module

Review the mise configuration before trusting it.

```sh
mise trust
mise run build
mise run check
```

`mise run build` downloads the pinned C header of the graphics interface to
`target/sdk/`, checks its SHA-256 and writes `target/xila-wasm-c-app.wasm`.

`mise run check` runs the module with the test host in `scripts/check.py`. The
test host presses the button, looks for the new text of the label, closes the
window and checks the exit status. It is not Xila: it draws nothing and does not
check the arguments of the calls. Update the check when you change the window.

Run `mise run format:c` to format the tracked C and C++ sources and headers.

To see the window, open the
[browser demonstration](https://www.xila.dev/demonstration/) and log in. Open the
Help panel, choose the module, and select **Run in developer mode**. Close the
Help panel. The `CI` workflow also publishes the module as the artifact
`webassembly-application`.

## Build a package

Install the package builder on the host. Download the program for your computer from
the [release page](https://github.com/xila-project/package_manager/releases/tag/xila-package-builder-v0.11.0)
and put `xila-package` in a directory of your `PATH`. With Rust, you can build it
instead:

```sh
cargo install --locked --git https://github.com/xila-project/package_manager \
  --tag xila-package-builder-v0.11.0 xila-package-builder
```

Download the header one time, then build a package. The builder runs `make`, and
`mise exec` supplies Zig to it.

```sh
mise run sdk:download
mise exec -- xila-package build .
```

The builder does not replace a package. Before you build the same version again,
delete the old package or give another path with `--output`.

The result is `target/example.xila.wasm-c-app-0.1.0.xpk`. Copy it to Xila and run
the following command in Xila's shell.

```sh
sudo package install /temporary/example.xila.wasm-c-app-0.1.0.xpk --allow-untrusted
```

To build a signed package, generate a key pair once outside the project. Build
with the private seed and choose a different output path.

```sh
xila-package key generate ../private.seed ../developer.pub
mise exec -- xila-package build . --signing-key ../private.seed --output target/signed.xpk
```

Copy the package and the public key to Xila. Keep the private seed on the host.
Install with `sudo package install /temporary/signed.xpk --public-key /temporary/developer.pub`.
Open the application drawer and select **Xila Wasm C App**.

## Size and memory

The module of the starter has 1,103 bytes in C and in C++ (Zig 0.17.1).
`snprintf` adds about 20 KB, so the starter converts the number itself.

`LDFLAGS` in the `Makefile` sets a stack of 16 KiB and a maximum of 64 KiB for the
linear memory. Zig uses memory pages of 64 KiB, so the application has one page.
`malloc` of Zig takes one more page for each size of block, so an application that
calls it needs a larger `--max-memory`, for example 131072.

Xila reserves the maximum when the application starts. The smallest boards give 96 KiB
to each application, which holds one page. They lower a larger maximum to this limit,
so the application starts there, but `malloc` returns `NULL`. A board refuses an
application only when its initial memory is above the limit.

`int main(int argc, char **argv)` needs `--max-memory=196608`, because the C library
copies the arguments to the heap before `main`. With a smaller maximum, the
application stops before `main` with the exit status 70 and no message.

See the [guide for C, C++ and Zig](https://www.xila.dev/how-to/build-c-guest/) and
the [`xila-wasm` documentation](https://github.com/xila-project/applications/blob/main/executables/wasm/README.md)
for the supported calls and their limits.

## Update the SDK pin

The header comes from the revision of
[Xila Applications](https://github.com/xila-project/applications) in `mise.toml`.
The following command pins the head of `main` and the checksum of its header. Pass
a full commit SHA to pin another revision.

```sh
mise run sdk:update
mise run build && mise run check
```

Review the change of `mise.toml` before you commit it.

## License

This template is released under the [MIT License](LICENSE), except the
`.github/brand/` header assets, which are covered by their own notice.
Applications created from it may use any license.

<!-- xila:footer:start -->

---

Part of **[Xila](https://www.xila.dev/)** ·
[Repositories](https://github.com/xila-project) ·
[Community](https://matrix.to/#/#xila:anneraud.fr)

Special thanks to [Martin Legand](https://www.behance.net/martinlegand) for generously designing the Xila logo.

<!-- xila:footer:end -->
