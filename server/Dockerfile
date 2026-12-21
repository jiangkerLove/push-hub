ARG BASE_IMAGE=debian:bookworm-slim
FROM ${BASE_IMAGE} AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl pkg-config gcc libc6-dev libssl-dev \
    && rm -rf /var/lib/apt/lists/*

ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH

RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
    | sh -s -- -y --default-toolchain stable --profile minimal

WORKDIR /app
# Build context: repository root（GitHub Actions）或 server/ 目录
COPY server/Cargo.toml server/Cargo.lock ./
COPY server/migrations ./migrations
COPY server/src ./src
RUN cargo build --release && strip target/release/push-hub-server

FROM ${BASE_IMAGE} AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates wget \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -r -u 10001 -m appuser

WORKDIR /app
COPY --from=builder /app/target/release/push-hub-server /usr/local/bin/push-hub-server
USER appuser
ENV SERVER_HOST=0.0.0.0 \
    SERVER_PORT=3000
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=5s --start-period=25s --retries=12 \
  CMD wget -qO- http://127.0.0.1:3000/health || exit 1
CMD ["push-hub-server"]