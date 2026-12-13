FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    bc bison build-essential ca-certificates device-tree-compiler flex \
    gcc-arm-linux-gnueabihf libssl-dev patch python3 xz-utils && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /work
