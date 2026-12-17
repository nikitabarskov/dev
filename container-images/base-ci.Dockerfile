FROM docker.io/library/fedora:46@sha256:78bb31de333664aa76c4bf54306791cd294c0bd4fbcfc4346e2286261de544c4 AS main

LABEL org.opencontainers.image.title="base-ci" \
      org.opencontainers.image.description="Base CI image with mise on Fedora" \
      org.opencontainers.image.maintainer="Nikita Barskov <nbarskov@gmail.com>" \
      org.opencontainers.image.source="https://github.com/nikitabarskov/container-images"

RUN --mount=type=cache,target=/var/cache/dnf,sharing=locked \
    dnf copr enable -y jdxcode/mise && \
    dnf install -y \
    --setopt=install_weak_deps=False \
    --nodocs \
    git \
    tar \
    mise \
    libatomic && \
    dnf clean all && \
    useradd --create-home --shell /bin/bash ci && \
    mise --version

USER ci
