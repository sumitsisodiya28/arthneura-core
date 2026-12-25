FROM docker.io/paritytech/ci-unified:latest as builder

WORKDIR /polkadot
COPY . /polkadot

ENV RUSTUP_TOOLCHAIN=1.96.0-x86_64-unknown-linux-gnu
RUN rustup toolchain install $RUSTUP_TOOLCHAIN
RUN rustup component add rust-src --toolchain $RUSTUP_TOOLCHAIN
RUN rustup target add wasm32-unknown-unknown --toolchain $RUSTUP_TOOLCHAIN
RUN rustup component add rust-src --toolchain $RUSTUP_TOOLCHAIN
RUN cargo fetch
RUN SKIP_WASM_BUILD=1 cargo build --locked --release

FROM docker.io/parity/base-bin:latest

COPY --from=builder /polkadot/target/release/solochain-template-node /usr/local/bin

FROM docker.io/parity/base-bin:latest

COPY --from=builder /polkadot/target/release/solochain-template-node /usr/local/bin

USER root
RUN useradd -m -u 1001 -U -s /bin/sh -d /polkadot polkadot && \
	mkdir -p /data /polkadot/.local/share && \
	chown -R polkadot:polkadot /data && \
	ln -s /data /polkadot/.local/share/polkadot && \
	rm -rf /usr/bin /usr/sbin && \
	/usr/local/bin/solochain-template-node --version

USER polkadot

EXPOSE 30333 9933 9944 9615
VOLUME ["/data"]

ENTRYPOINT ["/usr/local/bin/solochain-template-node"]
