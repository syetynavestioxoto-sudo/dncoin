FROM rust:1.97-bookworm AS builder
RUN apt-get update && apt-get install -y --no-install-recommends \
    clang cmake libclang-dev protobuf-compiler pkg-config libssl-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY . .
RUN cargo build --release --bin kaspad

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libssl3 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /src/target/release/kaspad /usr/local/bin/kaspad
RUN useradd -m -u 1000 dncoin && mkdir -p /data && chown dncoin:dncoin /data
USER dncoin
VOLUME /data
EXPOSE 26110 26111 27110 28110
ENTRYPOINT ["kaspad"]
CMD ["--appdir", "/data", \
     "--enable-mainnet-mining", \
     "--enable-unsynced-mining", \
     "--rpclisten", "0.0.0.0:26110", \
     "--rpclisten-borsh", "0.0.0.0:27110", \
     "--rpclisten-json", "0.0.0.0:28110", \
     "--listen", "0.0.0.0:26111"]
