# DeepFlow Lua Plugins Helm Chart

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![Helm Chart](https://img.shields.io/badge/Helm-v3-blue.svg)](https://helm.sh/)
[![DeepFlow](https://img.shields.io/badge/DeepFlow-Compatible-green.svg)](https://deepflow.io/)

A Helm chart for managing DeepFlow Lua plugins to extend CRD (Custom Resource Definition) workload recognition capabilities.

## 🎯 Overview

This Helm chart solves a common problem: **DeepFlow doesn't natively recognize CRD workloads** like `GameDeployment`, `TKEGameDeployment`, `CloneSet`, etc. Without proper recognition, these custom resources appear as unknown workload types in DeepFlow's observability data.

This chart uses a **proven Lua plugin approach** (originally from BlueKing community) to automatically map CRD resources to standard Kubernetes workload types.

### Problem Solved

| Before | After |
|--------|--------|
| ❌ `workload_type`: `unknown` | ✅ `workload_type`: `Deployment` |
| ❌ `workload_name`: `""` | ✅ `workload_name`: `game-server-1` |

## 🚀 Quick Start

### Prerequisites

- Kubernetes 1.19+
- Helm 3.0+
- DeepFlow 6.1+ deployed and running
- Access to create RBAC resources

### Installation

1. **Add the Helm repository** (once available):
   ```bash
   helm repo add deepflow https://charts.deepflow.io
   helm repo update
   ```

2. **Install with default configuration**:
   ```bash
   helm install deepflow-lua-plugins deepflow/deepflow-lua-plugins \
     --set deepflow.server.host=your-deepflow-server.namespace \
     --set agentGroups.default.groupName=your-agent-group-name
   ```

3. **Verify the installation**:
   ```bash
   kubectl logs -l job-name -n default | grep "Configuration update completed"
   ```

### Quick Configuration

Create a `my-values.yaml` file:

```yaml
deepflow:
  server:
    host: "deepflow-server.deepflow"
    port: 20035

agentGroups:
  default:
    enabled: true
    groupName: "your-actual-agent-group-name"  # Get this from: deepflow-ctl agent-group list

plugins:
  crdWorkload:
    enabled: true
    targetGroups: ["default"]
```

Then install:
```bash
helm install deepflow-lua-plugins . -f my-values.yaml
```

## 📋 Configuration

### Required Configuration

| Parameter | Description | Required |
|-----------|-------------|----------|
| `deepflow.server.host` | DeepFlow server hostname or IP | Yes |
| `agentGroups.default.groupName` | Actual DeepFlow agent group name | Yes |

### Complete Configuration Reference

<details>
<summary>Click to expand full configuration options</summary>

```yaml
# DeepFlow server connection
deepflow:
  server:
    host: "deepflow-server.deepflow"
    port: 20035
    auth:
      enabled: false
      # token: "auth-token"

# Container image
image:
  repository: "deepflow/lua-plugin-updater"
  tag: "v1.0.0"
  pullPolicy: IfNotPresent

# Agent groups
agentGroups:
  default:
    enabled: true
    groupName: "default"  # MUST match actual DeepFlow agent group
    globalConfig:
      limits:
        max_millicpus: 1000
        max_memory: 1024
      tunning:
        process_scheduling_priority: 0

# Plugins
plugins:
  crdWorkload:
    enabled: true
    targetGroups: ["default"]
    # Lua script is pre-configured with BlueKing's proven solution

# Advanced options
advanced:
  validation:
    enabled: true
    timeout: 30
  onFailure:
    keepFailedJobs: true
    retryCount: 3
  debug:
    enabled: false
    verbose: false

# Kubernetes resources
resources:
  limits:
    cpu: 200m
    memory: 256Mi
  requests:
    cpu: 100m
    memory: 128Mi

nodeSelector: {}
tolerations: []
affinity: {}

serviceAccount:
  create: true
  automount: true
```

</details>

## 🎮 Usage Examples

### Gaming Workloads

For gaming environments with `GameDeployment` resources:

```bash
helm install deepflow-lua-plugins . -f examples/gaming-values.yaml
```

This will automatically recognize:
- `GameDeployment` → `workload_type: Deployment`
- `TKEGameDeployment` → `workload_type: Deployment`
- `GameStatefulSet` → `workload_type: StatefulSet`

### Production Environment

```bash
helm install deepflow-lua-plugins . -f examples/production-values.yaml
```

### Multiple Agent Groups

```yaml
agentGroups:
  frontend:
    enabled: true
    groupName: "frontend-cluster"
  backend:
    enabled: true  
    groupName: "backend-cluster"

plugins:
  crdWorkload:
    enabled: true
    targetGroups: ["frontend", "backend"]  # Apply to both groups
```

## 🔍 How It Works

### Recognition Logic

The Lua plugin uses **annotation-based detection**:

```lua
-- Example: GameDeployment resource
annotations = {
  "tkex.bkbcs.tencent.com/gamedeployment-index-on": "true"
}

-- Plugin logic:
for key in pairs(annotations) do
    if string.find(string.lower(key), "deployment") then
        return "Deployment", resource_name  -- ✅ Recognized!
    end
end
```

### Supported CRD Patterns

| CRD Type | Annotation Pattern | Mapped To |
|----------|-------------------|-----------|
| `GameDeployment` | `*deployment*` | `Deployment` |
| `TKEGameDeployment` | `*deployment*` | `Deployment` |
| `AdvancedStatefulSet` | `*statefulset*` | `StatefulSet` |
| `CloneSet` | `*deployment*` or direct | `Deployment` |

## 🔧 Troubleshooting

### 1. Check Job Status

```bash
kubectl get jobs -l app.kubernetes.io/name=deepflow-lua-plugins
kubectl logs job/deepflow-lua-plugins-apply-xxxxx
```

### 2. Verify Agent Group Name

```bash
# You need deepflow-ctl for this
deepflow-ctl agent-group list -i your-deepflow-server:20035
```

### 3. Check DeepFlow Agent Logs

```bash
kubectl logs -n deepflow daemonset/deepflow-agent | grep -i lua
```

Expected output:
```
Loading Lua plugin: crd_workload
Plugin loaded successfully
```

### 4. Verify in DeepFlow WebUI

Look for flow data with:
- `workload_type`: `Deployment` (instead of unknown)
- `workload_name`: `your-gamedeployment-name`

### Common Issues

| Issue | Solution |
|-------|----------|
| "Agent group not found" | Check `agentGroups.*.groupName` matches actual names |
| "Connection refused" | Verify `deepflow.server.host` and `port` |
| "Lua plugin not loaded" | Check DeepFlow Agent version (6.1+ required) |

## 🏗️ Building Custom Container Image

If you need to build your own container image:

```bash
cd docker/
./build.sh

# Or with custom registry:
REGISTRY=your-registry.com ./build.sh
```

Then update your values:
```yaml
image:
  repository: "your-registry.com/deepflow/lua-plugin-updater"
  tag: "v1.0.0"
```

## 🤝 Contributing

We welcome contributions! This project benefits the entire DeepFlow community.

### Development Setup

1. Clone the repository
2. Make changes to templates or values
3. Test with `helm template .`
4. Test deployment in a dev cluster

### Supported CRDs

Currently tested with:
- ✅ GameDeployment
- ✅ TKEGameDeployment  
- ✅ CloneSet
- ✅ AdvancedStatefulSet

Want to add support for other CRDs? Open an issue or PR!

## 📚 References

- [DeepFlow Documentation](https://deepflow.io/docs/)
- [DeepFlow GitHub](https://github.com/deepflowio/deepflow)
- [Helm Documentation](https://helm.sh/docs/)
- [Kubernetes CRDs](https://kubernetes.io/docs/concepts/extend-kubernetes/api-extension/custom-resources/)

## 📄 License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.

## 🙋 Support

- **Documentation**: [DeepFlow Docs](https://deepflow.io/docs/)
- **Community**: [DeepFlow Community](https://github.com/deepflowio/deepflow/discussions)
- **Issues**: [GitHub Issues](https://github.com/your-org/deepflow-lua-plugins-helm/issues)

---

**Made with ❤️ for the DeepFlow community**
