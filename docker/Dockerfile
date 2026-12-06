ARG DEBIAN_IMAGE=debian:12-slim@sha256:7c7b2c966bc9ee8cedfeef67e0e279108992c77681fa595db4a9d65c06ccc587
FROM ${DEBIAN_IMAGE} AS builder
# 构建来源维护：DEBIAN_IMAGE 的 digest 固定基础镜像，不保证 registry 永久可得，亦不锁定后续 APT 安装。
# 以下排错不提供材料备份；采用新材料须在候选中重验，已发布身份只能通过后继 release 修复。

ARG HYPHY_VERSION=2.5.104
ARG HYPHY_COMMIT=8756090f34916767d1c1f743cdd38a0adfc1a78e
ARG HYPHY_SOURCE_SHA256=608b16322071453812be3c032d9ab575c74d245969c03dca298b2a041933d6a0
ARG HYPHY_PATCH_SHA256=e3533dcedc57b5a0a7f68c86903ffa10ffbcf47075e0ffca7e063cb246459220

ENV DEBIAN_FRONTEND=noninteractive

# 构建工具、OpenBLAS/OpenMPI 等从活动 Debian 仓库安装，版本/可获得性可能变化。
# 失败先查网络、仓库分支与包身份；恢复旧闭包需可信同版本包/快照，不静默换源或忽略缺包。
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      cmake \
      curl \
      gzip \
      patch \
      libcurl4-openssl-dev \
      libopenblas-dev \
      libopenmpi-dev \
      zlib1g-dev; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build

# 此 URL 实际按 HYPHY_VERSION 的 tag 下载；HYPHY_COMMIT 仅写入 provenance，不是这里的下载 ref。
# SHA256 不匹配先排除错误页/截断，再核对官方 tag 与记录 commit；不能只重算哈希就接纳新内容。
# 旧归档须匹配原哈希；更换为 commit 来源或新材料仍需核验内容、重新构建并验证串行/MPI 及各声明平台。
# Authorized numerical bracketing fix only; formulas, models and thresholds stay upstream.
# Require the original file and patch hashes; never rebase this patch silently on a new upstream.
COPY docker/patches/bracket-direction.patch /build/bracket-direction.patch
RUN set -eux; \
    curl -fL --retry 5 --retry-delay 3 --retry-all-errors --connect-timeout 20 --max-time 300 \
      "https://codeload.github.com/veg/hyphy/tar.gz/refs/tags/${HYPHY_VERSION}" -o hyphy.tar.gz; \
    echo "${HYPHY_PATCH_SHA256}  bracket-direction.patch" | sha256sum -c -; \
    echo "${HYPHY_SOURCE_SHA256}  hyphy.tar.gz" | sha256sum -c -; \
    mkdir source; \
    tar -xzf hyphy.tar.gz --strip-components=1 -C source; \
    echo 'e6f04e43e756b930c9cc71376ed47ffd734de3dde9bd7c8ed9f81d1ce1ea86f7  source/src/core/likefunc.cpp' | sha256sum -c -; \
    patch --batch --fuzz=0 -d source -p1 < bracket-direction.patch; \
    echo '8e3769a143309c9dca637a35fd7e4ff5b73d7decadc6cb29a794cd386d6ecd0e  source/src/core/likefunc.cpp' | sha256sum -c -; \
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
    cp bracket-direction.patch /opt/hyphy/share/doc/taffish/; \
    mkdir -p /opt/hyphy/share/taffish-smoke/fubar/data; \
    cp source/tests/hbltests/libv3/FUBAR-phase1.wbf source/tests/hbltests/libv3/shared.bf \
      /opt/hyphy/share/taffish-smoke/fubar/; \
    cp source/tests/hbltests/libv3/data/FUBAR-phase1.fas source/tests/hbltests/libv3/data/FUBAR-phase1.nwk \
      /opt/hyphy/share/taffish-smoke/fubar/data/; \
    printf '%s\n' \
      "upstream_repo=https://github.com/veg/hyphy" \
      "upstream_tag=${HYPHY_VERSION}" \
      "upstream_commit=${HYPHY_COMMIT}" \
      "source_archive=https://codeload.github.com/veg/hyphy/tar.gz/refs/tags/${HYPHY_VERSION}" \
      "upstream_version_url=https://github.com/veg/hyphy/tree/${HYPHY_VERSION}" \
      "source_archive_sha256=${HYPHY_SOURCE_SHA256}" \
      "local_patch=bracket-direction.patch" \
      "local_patch_sha256=${HYPHY_PATCH_SHA256}" \
      "architecture=${arch}" \
      "cmake_flags=${cmake_simd_flags} -DTARGET_NATIVE=OFF" \
      > /opt/hyphy/share/doc/taffish/source.txt; \
    strip /opt/hyphy/bin/hyphy /opt/hyphy/bin/HYPHYMPI; \
    rm -rf /build/hyphy.tar.gz /build/build /build/source

COPY docker/smoke /tmp/taffish-smoke

RUN set -eux; \
    mkdir -p /opt/hyphy/share/taffish-smoke; \
    cp /tmp/taffish-smoke/language.bf \
       /tmp/taffish-smoke/aicc.bf \
       /tmp/taffish-smoke/mpi.bf \
       /tmp/taffish-smoke/cd2-reduced.fna \
       /opt/hyphy/share/taffish-smoke/; \
    gzip -n -c /tmp/taffish-smoke/cd2-reduced.fna \
      > /opt/hyphy/share/taffish-smoke/cd2-reduced.fna.gz; \
    rm -rf /tmp/taffish-smoke

FROM ${DEBIAN_IMAGE}

ARG HYPHY_VERSION=2.5.104

ENV DEBIAN_FRONTEND=noninteractive \
    PATH=/opt/hyphy/bin:${PATH} \
    HYPHY_PATH=/opt/hyphy/share/hyphy \
    OMPI_ALLOW_RUN_AS_ROOT=1 \
    OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1 \
    TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=hyphy

# runtime 同样使用活动 APT 仓库；更新运行库时须与 builder 的 OpenBLAS/OpenMPI 等 ABI 一起复核。
# 下方 debian-packages.tsv 只记录最终已安装版本，不是完整重建锁；保留 ldd/版本及运行期功能门。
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

# MPI_Init may require runtime IPC/network facilities unavailable in BuildKit.
# Exercise MPI identity and two-rank execution after the image is built.
RUN set -eux; \
    chmod 0755 /usr/local/bin/hyphy-smoke; \
    ln -s /opt/hyphy/bin/hyphy /usr/local/bin/hyphy; \
    ln -s /opt/hyphy/bin/HYPHYMP /usr/local/bin/HYPHYMP; \
    ln -s /opt/hyphy/bin/HYPHYMPI /usr/local/bin/HYPHYMPI; \
    dpkg-query -W -f='${Package}\t${Version}\t${Installed-Size}\n' \
      > /opt/hyphy/share/doc/taffish/debian-packages.tsv; \
    hyphy-smoke identity-serial; \
    hyphy-smoke help; \
    hyphy-smoke hbl; \
    for binary in /opt/hyphy/bin/hyphy /opt/hyphy/bin/HYPHYMPI; do \
      if ldd "$binary" | grep -F 'not found'; then exit 1; fi; \
    done

WORKDIR /data

LABEL org.opencontainers.image.title="HyPhy" \
      org.opencontainers.image.version="2.5.104" \
      org.opencontainers.image.source="https://github.com/veg/hyphy" \
      org.opencontainers.image.licenses="MIT"
