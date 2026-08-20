FROM ubuntu:22.04

# Avoid prompts during apt installs
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies including C, C++, Java compilers, Python, Go, Node.js, plus unzip and curl
RUN apt-get update && apt-get install -y \
    build-essential \
    gcc \
    g++ \
    default-jdk \
    python3 \
    python3-pip \
    golang \
    nodejs \
    npm \
    unzip \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user (matching runAsUser: 1000 in Kubernetes)
RUN useradd -m -u 1000 codemender

# Create workspace directory and set permissions
RUN mkdir -p /workspace && chown codemender:codemender /workspace

WORKDIR /opt/codemender

# Download and install the latest stable codemender CLI
RUN tmp_dir="$(mktemp -d)" && \
    curl -fsSL -o "$tmp_dir/cm-linux-amd64.zip" \
    "https://artifactregistry.googleapis.com/download/v1/projects/cmoc-prod/locations/us/repositories/codemender-cli-production/files/cm%3Astable%3Acm-linux-amd64.zip:download?alt=media" && \ 
    unzip -q "$tmp_dir/cm-linux-amd64.zip" -d "$tmp_dir" && \            
    install -m 755 "$tmp_dir/cm" /usr/local/bin/cm && \
    rm -rf "$tmp_dir"

# Switch to the non-root user
USER codemender

# Initialize the codemender workspace
RUN cm init

# Set the entrypoint to a shell or the codemender binary if known.
# Since we might need to manually run it via `connect.sh` or configure it later,
# we'll default to keeping the container alive.
CMD ["sleep", "infinity"]
