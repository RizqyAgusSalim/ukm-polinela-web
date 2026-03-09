# ============================================
# Dockerfile untuk UKM Polinela Web
# ============================================

# Build stage - Compile Rust
FROM rust:1.75 as builder

WORKDIR /app

# Copy dependency files first (untuk caching)
COPY Cargo.toml Cargo.lock ./

# Download dependencies (tanpa compile code)
RUN cargo fetch

# Copy source code
COPY . .

# Build release binary
RUN cargo build --release

# Run stage - Minimal image untuk production
FROM debian:bookworm-slim

# Install dependencies yang diperlukan
RUN apt-get update && apt-get install -y \
    libssl3 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy binary dari builder stage
COPY --from=builder /app/target/release/ukm-polinela-web /app/

# Copy folder public (HTML, CSS, images)
COPY --from=builder /app/public /app/public

# Expose port
EXPOSE 3000

# Set environment variables
ENV RUST_LOG=info
ENV PORT=3000

# Run the application
CMD ["./ukm-polinela-web"]