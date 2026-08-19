FROM debian:12-slim AS builder

ARG HYPHY_VERSION=2.5.101
ARG HYPHY_COMMIT=646e16eb4243e5e5588ac340483fcb987552751d
ARG HYPHY_SOURCE_SHA256=7eb3ff9c660e9a88b3e5f3ed8c553dc9ed6ab254259a9d00612d8347795c961f

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      cmake \
      curl \
      gzip \
      libcurl4-openssl-dev \
      libopenblas-dev \
      libopenmpi-dev \
      zlib1g-dev; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN set -eux; \
    curl --http1.1 -fSL --retry 5 --retry-delay 5 --retry-all-errors \
      -o hyphy.tar.gz \
      "https://github.com/veg/hyphy/archive/refs/tags/${HYPHY_VERSION}.tar.gz"; \
    echo "${HYPHY_SOURCE_SHA256}  hyphy.tar.gz" | sha256sum -c -; \
    mkdir source; \
    tar -xzf hyphy.tar.gz --strip-components=1 -C source; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) cmake_simd_flags='-DNOAVX=ON -DNOSSE4=ON'; set -- -DNOAVX=ON -DNOSSE4=ON ;; \
      arm64) cmake_simd_flags='-DNOAVX=ON'; set -- -DNOAVX=ON ;; \
      *) echo "unsupported architecture: $arch" >&2; exit 1 ;; \
    esac; \
    cmake -S source -B build \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=/opt/hyphy \
      "$@" \
      -DTARGET_NATIVE=OFF; \
    cmake --build build --parallel "$(nproc)" --target hyphy HYPHYMPI; \
    cmake --install build; \
    ln -s hyphy /opt/hyphy/bin/HYPHYMP; \
    mkdir -p /opt/hyphy/share/doc/hyphy /opt/hyphy/share/doc/taffish; \
    cp source/LICENSE source/README.md source/2.5.101.md /opt/hyphy/share/doc/hyphy/; \
    printf '%s\n' \
      "upstream_repo=https://github.com/veg/hyphy" \
      "upstream_tag=${HYPHY_VERSION}" \
      "upstream_commit=${HYPHY_COMMIT}" \
      "source_archive=https://github.com/veg/hyphy/archive/refs/tags/${HYPHY_VERSION}.tar.gz" \
      "source_archive_sha256=${HYPHY_SOURCE_SHA256}" \
      "architecture=${arch}" \
      "cmake_flags=${cmake_simd_flags} -DTARGET_NATIVE=OFF" \
      > /opt/hyphy/share/doc/taffish/source.txt; \
    strip /opt/hyphy/bin/hyphy /opt/hyphy/bin/HYPHYMPI; \
    rm -rf /build/hyphy.tar.gz /build/build /build/source

COPY docker/smoke /tmp/taffish-smoke

RUN set -eux; \
    mkdir -p /opt/hyphy/share/taffish-smoke; \
    cp /tmp/taffish-smoke/language.bf \
       /tmp/taffish-smoke/mpi.bf \
       /tmp/taffish-smoke/cd2-reduced.fna \
       /opt/hyphy/share/taffish-smoke/; \
    gzip -n -c /tmp/taffish-smoke/cd2-reduced.fna \
      > /opt/hyphy/share/taffish-smoke/cd2-reduced.fna.gz; \
    rm -rf /tmp/taffish-smoke

FROM debian:12-slim

ARG HYPHY_VERSION=2.5.101

ENV DEBIAN_FRONTEND=noninteractive \
    PATH=/opt/hyphy/bin:${PATH} \
    HYPHY_PATH=/opt/hyphy/share/hyphy \
    OMPI_ALLOW_RUN_AS_ROOT=1 \
    OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1 \
    TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=hyphy

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      libcurl4 \
      libgomp1 \
      libopenblas0-pthread \
      libopenmpi3 \
      openmpi-bin \
      zlib1g; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY --from=builder /opt/hyphy /opt/hyphy
COPY docker/hyphy-smoke.sh /usr/local/bin/hyphy-smoke

RUN set -eux; \
    chmod 0755 /usr/local/bin/hyphy-smoke; \
    ln -s /opt/hyphy/bin/hyphy /usr/local/bin/hyphy; \
    ln -s /opt/hyphy/bin/HYPHYMP /usr/local/bin/HYPHYMP; \
    ln -s /opt/hyphy/bin/HYPHYMPI /usr/local/bin/HYPHYMPI; \
    dpkg-query -W -f='${Package}\t${Version}\t${Installed-Size}\n' \
      > /opt/hyphy/share/doc/taffish/debian-packages.tsv; \
    hyphy --version | grep -F "HYPHY ${HYPHY_VERSION}"; \
    hyphy --help | grep -F 'MEME'; \
    HYPHYMP --version | grep -F "HYPHY ${HYPHY_VERSION}"; \
    HYPHYMPI --version | grep -F "HYPHY ${HYPHY_VERSION}"; \
    hyphy /opt/hyphy/share/taffish-smoke/language.bf | grep -F 'TAFFISH_HYPHY_HBL_OK'; \
    for binary in /opt/hyphy/bin/hyphy /opt/hyphy/bin/HYPHYMPI; do \
      if ldd "$binary" | grep -F 'not found'; then exit 1; fi; \
    done

WORKDIR /data

LABEL org.opencontainers.image.title="HyPhy" \
      org.opencontainers.image.version="2.5.101" \
      org.opencontainers.image.source="https://github.com/veg/hyphy" \
      org.opencontainers.image.licenses="MIT"
