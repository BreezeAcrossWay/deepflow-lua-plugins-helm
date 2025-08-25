#!/bin/bash

set -e

# Configuration
IMAGE_NAME="deepflow/lua-plugin-updater"
VERSION="v1.0.0"
REGISTRY="${REGISTRY:-}" # Can be overridden with environment variable

# If registry is provided, prefix the image name
if [[ -n "$REGISTRY" ]]; then
    FULL_IMAGE_NAME="${REGISTRY}/${IMAGE_NAME}"
else
    FULL_IMAGE_NAME="${IMAGE_NAME}"
fi

echo "🔨 Building DeepFlow Lua Plugin Updater Image"
echo "============================================="
echo "📋 Image: ${FULL_IMAGE_NAME}"
echo "🏷️  Version: ${VERSION}"
echo ""

# Build the image
echo "🔨 Building image..."
docker build -t "${FULL_IMAGE_NAME}:${VERSION}" -t "${FULL_IMAGE_NAME}:latest" .

echo "✅ Image built successfully!"
echo ""
echo "📋 Image details:"
docker images "${FULL_IMAGE_NAME}" | head -2

# Ask if user wants to push
echo ""
read -p "🚀 Do you want to push the image to registry? (y/N): " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "📤 Pushing images..."
    docker push "${FULL_IMAGE_NAME}:${VERSION}"
    docker push "${FULL_IMAGE_NAME}:latest"
    echo "✅ Images pushed successfully!"
    echo ""
    echo "📋 Usage in Helm chart:"
    echo "image:"
    echo "  repository: ${FULL_IMAGE_NAME}"
    echo "  tag: ${VERSION}"
else
    echo "⏭️  Skipping push. You can push later with:"
    echo "docker push ${FULL_IMAGE_NAME}:${VERSION}"
    echo "docker push ${FULL_IMAGE_NAME}:latest"
fi

echo ""
echo "🧪 To test the image locally:"
echo "docker run --rm -e DEEPFLOW_SERVER=your-server:20035 ${FULL_IMAGE_NAME}:${VERSION} --help"
