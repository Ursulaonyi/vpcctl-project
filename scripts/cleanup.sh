#!/bin/bash

echo "🧹 Cleaning up all VPC resources..."

VPC_METADATA="/tmp/vpcctl/vpcs.txt"

# Kill any lingering HTTP servers first
sudo pkill -f "python3 -m http.server" 2>/dev/null || true

# Delete all VPCs from metadata file
if [[ -f "$VPC_METADATA" ]]; then
    while IFS=':' read -r vpc_name vpc_cidr; do
        if [[ -n "$vpc_name" ]]; then
            echo "Deleting VPC: $vpc_name"
            sudo bash scripts/vpcctl delete "$vpc_name" 2>/dev/null || true
        fi
    done < "$VPC_METADATA"
fi

# Force delete any remaining namespaces
echo "Removing lingering namespaces..."
for ns in $(sudo ip netns list 2>/dev/null | awk '{print $1}'); do
    if [[ -n "$ns" ]]; then
        echo "  Deleting namespace: $ns"
        sudo ip netns delete "$ns" 2>/dev/null || true
    fi
done

# Extra force delete for common namespace names
sudo ip netns delete vpc1-private 2>/dev/null || true
sudo ip netns delete vpc1-public 2>/dev/null || true
sudo ip netns delete vpc2-subnet1 2>/dev/null || true
sudo ip netns delete vpc2-public 2>/dev/null || true

# Force delete any remaining bridges
echo "Removing lingering bridges..."
for bridge in $(sudo ip link show 2>/dev/null | grep "type bridge" | awk '{print $2}' | tr -d ':'); do
    if [[ -n "$bridge" ]]; then
        echo "  Deleting bridge: $bridge"
        sudo ip link set "$bridge" down 2>/dev/null || true
        sudo ip link delete "$bridge" 2>/dev/null || true
    fi
done

# Clear firewall rules
echo "Clearing iptables rules..."
sudo iptables -t nat -F 2>/dev/null || true
sudo iptables -F 2>/dev/null || true

# Disable IP forwarding
sudo sysctl -w net.ipv4.ip_forward=0 > /dev/null 2>&1

# Clear metadata
sudo rm -f "$VPC_METADATA"
sudo mkdir -p /tmp/vpcctl
sudo touch "$VPC_METADATA"

echo "✅ Cleanup complete!"
echo ""
echo "Verification:"
NS_COUNT=$(sudo ip netns list 2>/dev/null | wc -l)
BRIDGE_COUNT=$(sudo ip link show 2>/dev/null | grep "type bridge" | wc -l)
echo "  Namespaces remaining: $NS_COUNT"
echo "  Bridges remaining: $BRIDGE_COUNT"

if [[ $NS_COUNT -eq 0 ]] && [[ $BRIDGE_COUNT -eq 0 ]]; then
    echo "  ✅ All resources cleaned"
else
    echo "  ⚠️  Some resources may still exist"
    sudo ip netns list 2>/dev/null
fi