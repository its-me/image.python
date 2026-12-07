# Python container images

Python container images built on the [official `python` images](https://hub.docker.com/_/python), for every supported Python release in each Linux variant: Debian `trixie` (the default), `slim`, `bookworm`, `slim-bookworm`, and `alpine` (always the latest Alpine release). Each version/variant comes as a Python image plus uv and ruff images on top of it, rebuilt daily.

## Images

Each Python version/variant produces the same three-tier image stack.

### Python

**Dockerfile:** [`Dockerfile`](Dockerfile)\
**Base:** `python:<version>-<variant>`

The official Python image, with all OS packages upgraded (`apt-get upgrade` / `apk upgrade`).

```
docker pull ghcr.io/its-me/python:latest          # newest Python, Debian trixie
docker pull ghcr.io/its-me/python:3.14-slim
docker pull ghcr.io/its-me/python:3.13-bookworm
docker pull ghcr.io/its-me/python:alpine          # newest Python, latest Alpine
```

### uv

**Dockerfile:** [`Dockerfile.uv`](Dockerfile.uv)\
**Base:** the Python image of the same version/variant

Adds [uv](https://github.com/astral-sh/uv) (`uv` and `uvx`), installed from the official prebuilt release binary for the variant's C library (glibc for Debian, musl for Alpine) and verified against its published SHA-256 checksum.

```
docker pull ghcr.io/its-me/python:uv
docker pull ghcr.io/its-me/python:3.14-slim-uv
docker pull ghcr.io/its-me/python:alpine-uv
```

### ruff

**Dockerfile:** [`Dockerfile.ruff`](Dockerfile.ruff)\
**Base:** the Python image of the same version/variant

Adds [ruff](https://github.com/astral-sh/ruff), installed from the official prebuilt release binary for the variant's C library (glibc for Debian, musl for Alpine) and verified against its published SHA-256 checksum.

```
docker pull ghcr.io/its-me/python:ruff
docker pull ghcr.io/its-me/python:3.14-slim-ruff
docker pull ghcr.io/its-me/python:alpine-ruff
```

## Tags

Tags follow the official `python` image's naming, without the Windows tags and without Alpine-version tags (e.g. no `3.14-alpine3.24`): the `alpine` variant always tracks the latest Alpine release. `<version>` is the full Python version (`3.14.10`), its minor version (`3.14`), and, for the newest Python release only, its major version (`3`).

| Tag | Description |
|-----|-------------|
| `<version>`, `<version>-trixie` | Default variant, Debian trixie (e.g. `3.14.10`, `3.14`, `3`) |
| `<version>-slim`, `<version>-slim-trixie` | Slim Debian trixie (e.g. `3.14-slim`) |
| `<version>-bookworm` | Debian bookworm (e.g. `3.14-bookworm`) |
| `<version>-slim-bookworm` | Slim Debian bookworm (e.g. `3.14-slim-bookworm`) |
| `<version>-alpine` | Latest Alpine (e.g. `3.14-alpine`) |
| `<pre-release>`, `<pre-release>-<variant>` | Python pre-release (alpha/beta/rc) in the variants upstream publishes for it, never `latest` or a major-version tag (e.g. `3.16.0a2`, `3.16-rc`, `3.16-rc-slim`) |
| `latest`, `trixie`, `slim`, `slim-trixie`, `bookworm`, `slim-bookworm`, `alpine` | Newest Python release in that variant |
| `<any of the above>-uv` (`latest` → `uv`) | The matching uv image (e.g. `3.14-slim-uv`, `alpine-uv`, `uv`) |
| `<any of the above>-ruff` (`latest` → `ruff`) | The matching ruff image (e.g. `3.14-slim-ruff`, `alpine-ruff`, `ruff`) |
| `<full version>-<variant>-YYMMDD`, `…-uv-YYMMDD`, `…-ruff-YYMMDD` | Date-stamped image from that day's build, one per image on its most specific name (e.g. `3.14.10-slim-trixie-261205`) |

## Platforms

Each image builds whatever Linux platforms Docker Hub currently publishes for its `python:<version>-<variant>` base, resolved from the upstream manifest at build time (Debian variants include `linux/arm/v5`, Alpine variants `linux/arm/v6`). No Windows images are built. The uv image only includes platforms uv publishes a binary for: Debian variants exclude `linux/arm/v5`, Alpine variants exclude `linux/ppc64le` and `linux/s390x`. The ruff image does the same, and Alpine variants also exclude `linux/riscv64`, for which ruff publishes no musl build.

## Registries

| Registry | Image |
|----------|-------|
| GitHub Container Registry | [`ghcr.io/its-me/python`](https://ghcr.io/its-me/python) |
| Docker Hub | [`1tsme/python`](https://hub.docker.com/r/1tsme/python) |
| Quay.io | [`quay.io/itsme/python`](https://quay.io/repository/itsme/python) |

## How it's built

- A single workflow (`.github/workflows/build.yaml`) rebuilds and republishes every image: daily at 00:00 UTC, on pushes to `main`, and on manual dispatch
- The Python versions and variants are read at run time from the official image's metadata ([docker-library/python `versions.json`](https://github.com/docker-library/python/blob/master/versions.json)), so new releases are picked up and end-of-life ones dropped automatically; `.github/python-matrix.jq` turns that file into the list of images and their tags
- Each image is built by the reusable `.github/workflows/image.yaml`: per platform, pushed by digest to GHCR, assembled into a multi-arch manifest, then copied to Docker Hub and Quay.io; the Python image first, then the uv and ruff images on top of it
- The platform matrix is resolved from `python:<version>-<variant>`'s upstream manifest at run time, see [Platforms](#platforms)
- The uv and ruff releases are resolved once per run, so every image bundles the same versions
- Each image carries an `org.opencontainers.image.version` label set to the full Python version (e.g. `3.14.10`, visible via `docker inspect`)

## License

[MIT](LICENSE)
