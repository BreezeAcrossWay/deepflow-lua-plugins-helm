# DeepFlow Lua Plugin Configuration Updater
# This container image contains all necessary tools to manage DeepFlow Lua plugin configurations
FROM alpine:3.18

# Install required packages
RUN apk add --no-cache \
    curl \
    jq \
    bash \
    ca-certificates \
    && rm -rf /var/cache/apk/*

# Install deepflow-ctl
RUN curl -L -o /usr/local/bin/deepflow-ctl \
    https://deepflow-ce.oss-cn-beijing.aliyuncs.com/bin/ctl/stable/linux/amd64/deepflow-ctl \
    && chmod +x /usr/local/bin/deepflow-ctl

# Add configuration update script
COPY scripts/update-config.sh /usr/local/bin/update-config.sh
RUN chmod +x /usr/local/bin/update-config.sh

# Create workspace directory
WORKDIR /workspace

# Health check to ensure deepflow-ctl is working
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD deepflow-ctl version || exit 1

# Set default environment variables
ENV CONFIG_PATH="/config" \
    LUA_PATH="/lua" \
    VERBOSE="false"

# Default entrypoint
ENTRYPOINT ["/usr/local/bin/update-config.sh"]

# Labels for metadata
LABEL maintainer="BreezeAcrossWay <github.com/BreezeAcrossWay>" \
      description="DeepFlow Lua Plugin Configuration Updater" \
      version="1.0.0" \
      source="https://github.com/BreezeAcrossWay/deepflow-lua-plugins-helm"
