# Python Container Images

Python container images built on the [official `python` images](https://hub.docker.com/_/python), published daily, for every supported Python release in each of its Linux variants: Debian `trixie` (the default), `slim`, `bookworm`, `slim-bookworm`, and `alpine` (always the latest Alpine release).

## Workflow

- A single workflow (`.github/workflows/build.yaml`) runs daily, on pushes to `main`, and on manual dispatch, and rebuilds and republishes every image
- The Python versions and variants to build are read at run time from the official image's own metadata ([docker-library/python `versions.json`](https://github.com/docker-library/python/blob/master/versions.json)), so new Python releases are picked up and end-of-life ones dropped automatically; pre-releases (`-rc`) are built too, while upstream publishes them. `.github/python-matrix.jq` turns that file into the list of images and their tags
- Each image is built by the reusable `.github/workflows/image.yaml`: Python image first, then the uv and ruff images on top of it, each matrix-built per platform, pushed by digest to GHCR, assembled into a multi-arch manifest, then copied to Docker Hub and Quay.io
- The build matrix for each image is resolved from `python:<version>-<variant>`'s upstream manifest at run time rather than hardcoded — see [Platforms](#platforms)
- The uv and ruff releases are resolved once per run, so every image bundles the same uv and ruff versions
- Each image carries an `org.opencontainers.image.version` label set to the full Python version (e.g. `3.14.10`, visible via `docker inspect`)

## Images

Each Python version/variant combination produces the same three-tier image stack:

### Python

The official `python:<version>-<variant>` image, with all OS packages upgraded (`apt-get upgrade` / `apk upgrade`).

```
docker pull ghcr.io/its-me/python:latest          # newest Python, Debian trixie
docker pull ghcr.io/its-me/python:3.14-slim
docker pull ghcr.io/its-me/python:3.13-bookworm
docker pull ghcr.io/its-me/python:alpine          # newest Python, latest Alpine
```

### uv

Extends the Python image with [uv](https://github.com/astral-sh/uv) (`uv` and `uvx`), installed from the official prebuilt release binary for the variant's C library (glibc for Debian, musl for Alpine) and verified against its published SHA-256 checksum.

```
docker pull ghcr.io/its-me/python:uv
docker pull ghcr.io/its-me/python:3.14-slim-uv
docker pull ghcr.io/its-me/python:alpine-uv
```

### ruff

Extends the Python image with [ruff](https://github.com/astral-sh/ruff), installed from the official prebuilt release binary for the variant's C library (glibc for Debian, musl for Alpine) and verified against its published SHA-256 checksum.

```
docker pull ghcr.io/its-me/python:ruff
docker pull ghcr.io/its-me/python:3.14-slim-ruff
docker pull ghcr.io/its-me/python:alpine-ruff
```

## Platforms

Each image builds whatever Linux platforms Docker Hub currently publishes for its `python:<version>-<variant>` base, resolved from the upstream manifest at build time rather than hardcoded (Debian variants include `linux/arm/v5`, Alpine variants `linux/arm/v6`). No Windows images are built. The uv image only includes platforms uv publishes a binary for: Debian variants exclude `linux/arm/v5`, Alpine variants exclude `linux/ppc64le` and `linux/s390x`. The ruff image does the same, and Alpine variants also exclude `linux/riscv64`, for which ruff publishes no musl build.

## Tags

Tags follow the official `python` image's naming, without the Windows tags and without Alpine-version tags (e.g. no `3.14-alpine3.24`): the `alpine` variant always tracks the latest Alpine release.

| Tag pattern | Example | Description |
|-------------|---------|-------------|
| `<version>`, `<version>-trixie` | `3.14.10`, `3.14`, `3` | Default variant (Debian trixie) |
| `<version>-slim`, `<version>-slim-trixie` | `3.14-slim` | Slim Debian trixie |
| `<version>-bookworm` | `3.14-bookworm` | Debian bookworm |
| `<version>-slim-bookworm` | `3.14-slim-bookworm` | Slim Debian bookworm |
| `<version>-alpine` | `3.14-alpine` | Latest Alpine |
| `<pre-release>`, `<pre-release>-<variant>` | `3.16.0a2`, `3.16-rc`, `3.16-rc-slim`, `3.16-rc-alpine` | Python pre-release (alpha/beta/rc), in the variants upstream publishes for it; never `latest` or a major-version tag |
| `latest`, `trixie`, `slim`, `slim-trixie`, `bookworm`, `slim-bookworm`, `alpine` | | Newest Python release in that variant |
| `<any of the above>-uv` (`latest` → `uv`) | `3.14-slim-uv`, `alpine-uv`, `uv` | The matching uv image |
| `<any of the above>-ruff` (`latest` → `ruff`) | `3.14-slim-ruff`, `alpine-ruff`, `ruff` | The matching ruff image |
| `<full version>-<variant>-YYMMDD`, `…-uv-YYMMDD`, `…-ruff-YYMMDD` | `3.14.10-slim-trixie-261205`, `3.14.10-alpine-uv-261205` | Date-stamped image from that day's build, one per image on its most specific name |

`<version>` is the full Python version (`3.14.10`), its minor version (`3.14`), and, for the newest Python release only, its major version (`3`).

## Registries

| Registry | Image |
|----------|-------|
| GitHub Container Registry | `ghcr.io/its-me/python` |
| Docker Hub | `1tsme/python` |
| Quay.io | `quay.io/itsme/python` |

## License

[MIT](LICENSE)
