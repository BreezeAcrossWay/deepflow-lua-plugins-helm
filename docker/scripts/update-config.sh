#!/bin/bash

set -e

echo "🚀 DeepFlow Lua Plugin Configuration Updater"
echo "============================================"

# Environment variable validation
: ${DEEPFLOW_SERVER:?"DEEPFLOW_SERVER environment variable is required"}

echo "📋 Configuration:"
echo "   🖥️  DeepFlow Server: $DEEPFLOW_SERVER"
echo "   📁 Config Path: ${CONFIG_PATH:-/config}"
echo "   📄 Lua Scripts Path: ${LUA_PATH:-/lua}"
echo "   🔍 Verbose Mode: ${VERBOSE:-false}"
echo ""

# Test DeepFlow Server connectivity
echo "📡 Testing DeepFlow Server connectivity..."
if ! timeout 10 curl -f -s "http://${DEEPFLOW_SERVER}/v1/health" > /dev/null; then
    echo "❌ Cannot connect to DeepFlow Server at $DEEPFLOW_SERVER"
    echo ""
    echo "🔧 Troubleshooting:"
    echo "   1. Check if DeepFlow Server is running:"
    echo "      kubectl get pods -n deepflow | grep deepflow-server"
    echo ""
    echo "   2. Verify the server address and port:"
    echo "      kubectl get svc -n deepflow deepflow-server"
    echo ""
    echo "   3. Test network connectivity from this pod:"
    echo "      nslookup $DEEPFLOW_SERVER"
    exit 1
fi
echo "✅ DeepFlow Server connectivity verified"

# Display deepflow-ctl version
echo ""
echo "🔧 Tool Information:"
deepflow-ctl version
echo ""

# Process configuration files
echo "⚙️ Processing configuration files..."

config_files_found=0
successful_updates=0

# Check if config directory exists
if [[ ! -d "${CONFIG_PATH}" ]]; then
    echo "❌ Configuration directory ${CONFIG_PATH} not found"
    exit 1
fi

# Process each configuration file
for config_file in "${CONFIG_PATH}"/*.yaml; do
    if [[ -f "$config_file" ]]; then
        config_files_found=$((config_files_found + 1))
        filename=$(basename "$config_file")
        group_name="${filename%-config.yaml}"
        
        echo ""
        echo "📋 Processing configuration: $filename"
        echo "   🏷️  Group: $group_name"
        
        # Get agent group ID
        echo "   🔍 Looking up agent group ID..."
        GROUP_ID=$(deepflow-ctl agent-group list -i ${DEEPFLOW_SERVER} --output json 2>/dev/null | \
            jq -r ".[] | select(.name==\"$group_name\") | .id" 2>/dev/null || echo "")
        
        if [[ -z "$GROUP_ID" || "$GROUP_ID" == "null" ]]; then
            echo "   ❌ Agent group '$group_name' not found"
            echo "   📋 Available groups:"
            deepflow-ctl agent-group list -i ${DEEPFLOW_SERVER} 2>/dev/null || echo "   Failed to list groups"
            continue
        fi
        
        echo "   ✅ Found agent group ID: $GROUP_ID"
        
        # Show configuration content if verbose mode is enabled
        if [[ "${VERBOSE}" == "true" ]]; then
            echo "   📄 Configuration content:"
            cat "$config_file" | sed 's/^/      /'
            echo ""
        fi
        
        # Apply configuration
        echo "   🔧 Applying configuration..."
        if deepflow-ctl agent-group-config update "$GROUP_ID" -i ${DEEPFLOW_SERVER} -f "$config_file" 2>/dev/null; then
            echo "   ✅ Configuration applied successfully"
            successful_updates=$((successful_updates + 1))
        else
            echo "   ❌ Failed to apply configuration"
            echo "   🔍 Checking current configuration..."
            deepflow-ctl agent-group-config list "$GROUP_ID" -i ${DEEPFLOW_SERVER} -o yaml 2>/dev/null || echo "   Failed to retrieve current config"
            continue
        fi
        
        # Verify configuration
        echo "   🔍 Verifying configuration..."
        if deepflow-ctl agent-group-config list "$GROUP_ID" -i ${DEEPFLOW_SERVER} -o yaml 2>/dev/null | grep -q "lua_plugins"; then
            echo "   ✅ Lua plugins configuration verified"
        else
            echo "   ⚠️  Configuration applied but lua_plugins section not found in verification"
        fi
        
    fi
done

echo ""
echo "📊 Processing Summary:"
echo "   📁 Configuration files found: $config_files_found"
echo "   ✅ Successful updates: $successful_updates"
echo "   ❌ Failed updates: $((config_files_found - successful_updates))"

if [[ $config_files_found -eq 0 ]]; then
    echo ""
    echo "⚠️  No configuration files found in ${CONFIG_PATH}"
    echo "Expected files: {group-name}-config.yaml"
    exit 1
elif [[ $successful_updates -eq 0 ]]; then
    echo ""
    echo "❌ All configuration updates failed"
    exit 1
elif [[ $successful_updates -lt $config_files_found ]]; then
    echo ""
    echo "⚠️  Some configuration updates failed, but continuing..."
fi

echo ""
echo "🎉 Configuration update process completed!"
echo ""
echo "📋 What was updated:"
echo "   🔌 Plugin type: CRD Workload Recognition"
echo "   📜 Script source: BlueKing community solution"
echo "   🎯 Purpose: Map CRD resources to standard workload types"
echo "   📊 Recognition: GameDeployment → Deployment, etc."
echo ""
echo "🔍 Verification steps:"
echo "   1. Check DeepFlow Agent logs:"
echo "      kubectl logs -n <namespace> daemonset/deepflow-agent | grep -i lua"
echo ""
echo "   2. Monitor flow data in DeepFlow WebUI:"
echo "      Look for 'workload_type' and 'workload_name' labels"
echo ""
echo "   3. Test with your CRD resources:"
echo "      Verify GameDeployment shows as workload_type=Deployment"
echo ""
echo "📞 Support resources:"
echo "   📖 DeepFlow Docs: https://deepflow.io/docs/"
echo "   🐙 GitHub: https://github.com/deepflowio/deepflow"
echo "   💬 Community: Join DeepFlow community for support"

exit 0
