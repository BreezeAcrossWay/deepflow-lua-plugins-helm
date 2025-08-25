#!/bin/bash

set -e

echo "🐙 Setting up DeepFlow Lua Plugins Helm Chart for GitHub"
echo "======================================================"

# Repository information
GITHUB_USER="BreezeAcrossWay"
REPO_NAME="deepflow-lua-plugins-helm"
REPO_URL="https://github.com/${GITHUB_USER}/${REPO_NAME}.git"

echo "📋 Repository: ${REPO_URL}"
echo ""

# Initialize git repository
echo "📦 Initializing Git repository..."
git init

# Create initial commit
echo "📄 Adding all files..."
git add .

echo "📝 Creating initial commit..."
git commit -m "🎉 Initial release: DeepFlow Lua Plugins Helm Chart

✨ Features:
- CRD workload recognition (GameDeployment → Deployment)
- Production-ready Helm chart with RBAC
- Pre-built container image with deepflow-ctl
- Comprehensive documentation and examples
- BlueKing community proven Lua script

🎯 Solves the problem of DeepFlow not recognizing CRD resources like:
- GameDeployment
- TKEGameDeployment 
- CloneSet
- AdvancedStatefulSet

🚀 Quick start:
helm install deepflow-lua-plugins . \\
  --set deepflow.server.host=your-deepflow-server \\
  --set agentGroups.default.groupName=your-agent-group

📖 Documentation: README.md
🐳 Container: docker/
📋 Examples: examples/
"

# Set up remote
echo "🔗 Setting up remote repository..."
git branch -M main
git remote add origin ${REPO_URL}

echo ""
echo "✅ Git repository initialized successfully!"
echo ""
echo "🚀 Next steps:"
echo "   1. Create repository on GitHub: ${REPO_URL}"
echo "   2. Push to GitHub:"
echo "      git push -u origin main"
echo ""
echo "   3. Set up GitHub Pages (optional):"
echo "      - Go to repository Settings"
echo "      - Enable GitHub Pages from main branch"
echo ""
echo "   4. Create releases:"
echo "      - Create tags for versions: git tag v0.1.0"
echo "      - Push tags: git push --tags"
echo ""
echo "   5. Add to Helm repository:"
echo "      - Package chart: helm package ."
echo "      - Upload to your Helm repo or GitHub releases"

echo ""
echo "📋 Repository ready for:"
echo "   ✅ Open source under Apache 2.0 license"
echo "   ✅ Community contributions"
echo "   ✅ DeepFlow ecosystem integration" 
echo "   ✅ Production deployment"
