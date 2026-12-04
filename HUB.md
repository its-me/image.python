<!-- Python images (Debian trixie/bookworm, slim, latest Alpine), with uv and ruff layers. Updated daily. -->

# Python Container Images

Python container images built on the [official `python` images](https://hub.docker.com/_/python), published daily, for every supported Python release in each of its Linux variants: Debian `trixie` (the default), `slim`, `bookworm`, `slim-bookworm`, and `alpine` (always the latest Alpine release).

## Images

Each Python version/variant combination produces the same three-tier image stack:

### Python

The official `python:<version>-<variant>` image, with all OS packages upgraded (`apt-get upgrade` / `apk upgrade`).

```
docker pull 1tsme/python:latest          # newest Python, Debian trixie
docker pull 1tsme/python:3.14-slim
docker pull 1tsme/python:3.13-bookworm
docker pull 1tsme/python:alpine          # newest Python, latest Alpine
```

### uv

Extends the Python image with [uv](https://github.com/astral-sh/uv) (`uv` and `uvx`), installed from the official prebuilt release binary for the variant's C library (glibc for Debian, musl for Alpine) and verified against its published SHA-256 checksum.

```
docker pull 1tsme/python:uv
docker pull 1tsme/python:3.14-slim-uv
docker pull 1tsme/python:alpine-uv
```

### ruff

Extends the Python image with [ruff](https://github.com/astral-sh/ruff), installed from the official prebuilt release binary for the variant's C library (glibc for Debian, musl for Alpine) and verified against its published SHA-256 checksum.

```
docker pull 1tsme/python:ruff
docker pull 1tsme/python:3.14-slim-ruff
docker pull 1tsme/python:alpine-ruff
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

Source: https://github.com/its-me/image.python
