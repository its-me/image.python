ARG PYTHON_TAG=latest
FROM python:${PYTHON_TAG}

ARG PYTHON_TAG
ARG VERSION
LABEL org.opencontainers.image.version=$VERSION
LABEL org.opencontainers.image.source=https://github.com/its-me/image.python
LABEL org.opencontainers.image.title="python"
LABEL org.opencontainers.image.description="Official python:${PYTHON_TAG} image with all OS packages upgraded"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.authors="Sergey Kanafyev <sergeykanafyev@gmail.com>"
LABEL org.opencontainers.image.base.name="docker.io/library/python:${PYTHON_TAG}"

# The same Dockerfile serves both the Debian-based and the Alpine-based
# upstream variants, so the package manager is picked at build time.
RUN if command -v apk >/dev/null 2>&1; then \
        apk upgrade --no-cache; \
    else \
        apt-get update && \
        apt-get upgrade -y && \
        rm -rf /var/lib/apt/lists/*; \
    fi

RUN python3 --version

CMD ["python3"]
