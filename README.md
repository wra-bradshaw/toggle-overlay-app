# toggle-overlay-app

A macOS CLI and background focus watcher for toggling regular apps as floating overlays.

## Usage

```sh
toggle-overlay-app <bundle-id> [options]
toggle-overlay-app <toggle|show|hide|status> <bundle-id> [options]
toggle-overlay-app watch <bundle-id>... [options]
toggle-overlay-app doctor [--json]
```

Options:
- `--strategy <auto|hide|stash>` — Hide strategy (default: `auto`)
- `--debounce-ms <ms>` — Focus-loss debounce for watch mode (default: `120`)
- `--no-warp` — Do not warp cursor to revealed window
- `--json` — Emit machine-readable JSON output
- `--verbose` — Mirror structured logs to stderr

## Installation

### Prebuilt binaries (GitHub Releases)

Every push to `main` automatically updates the rolling `latest` release with `arm64`, `x86_64`, and universal macOS tarballs:

```sh
curl -fsSL https://github.com/wra-bradshaw/toggle-overlay-app/releases/download/latest/toggle-overlay-app-darwin-universal.tar.gz \
  | tar -xz -C /usr/local/bin
```

### Build from source (SwiftPM)

Standard Swift Package Manager package — requires Xcode or Swift 6+ on macOS:

```sh
swift build -c release
.build/release/toggle-overlay-app --help
```

Or run directly:

```sh
swift run toggle-overlay-app doctor
```

### Nix Flake

```nix
{
  inputs.toggle-overlay-app.url = "github:wra-bradshaw/toggle-overlay-app";
}
```

Outputs:
- `packages.<darwin-system>.default` / `packages.<darwin-system>.toggle-overlay-app`
- `overlays.default`
- `darwinModules.default` (`services.appOverlays`)
- `devShells.<darwin-system>.default`

## Development

```sh
swift test --enable-swift-testing --disable-xctest
swift build -c release
```

## License

[MIT-0](LICENSE) (MIT No Attribution).
