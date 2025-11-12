#!/bin/bash

set -e

echo "🚀 Setting up VPC infrastructure for testing..."

# Clean first
echo "Cleaning up any existing resources..."
sudo bash scripts/cleanup.sh 2>/dev/null || true
sleep 1

# Create VPC1 with public and private subnets
echo ""
echo "📦 Creating VPC1 (10.0.0.0/16)..."
sudo bash scripts/vpcctl create vpc1 10.0.0.0/16
sudo bash scripts/vpcctl add-subnet vpc1 public 10.0.1.0/24
sudo bash scripts/vpcctl add-subnet vpc1 private 10.0.2.0/24

# Create VPC2 for isolation testing
echo ""
echo "📦 Creating VPC2 (172.16.0.0/16)..."
sudo bash scripts/vpcctl create vpc2 172.16.0.0/16
sudo bash scripts/vpcctl add-subnet vpc2 subnet1 172.16.1.0/24

# Enable NAT for public subnets
echo ""
echo "🌐 Enabling NAT..."
sudo bash scripts/vpcctl enable-nat vpc1 eth0 2>/dev/null || true
sudo bash scripts/vpcctl enable-nat vpc2 eth0 2>/dev/null || true

# Start test servers
echo ""
echo "🌐 Starting test servers..."

# Kill any existing servers first
pkill -f "python3 -m http.server" 2>/dev/null || true
sleep 1

# VPC1 Public - bind to 10.0.1.1
sudo ip netns exec vpc1-public bash -c 'python3 -m http.server 8080 --bind 10.0.1.1 > /tmp/vpcctl/vpc1-public-8080.log 2>&1 &'
echo "VPC1 Public server started on 10.0.1.1:8080"

# VPC1 Private - bind to 10.0.2.1
sudo ip netns exec vpc1-private bash -c 'python3 -m http.server 8081 --bind 10.0.2.1 > /tmp/vpcctl/vpc1-private-8081.log 2>&1 &'
echo "VPC1 Private server started on 10.0.2.1:8081"

# VPC2 Subnet1 - bind to 172.16.1.1
sudo ip netns exec vpc2-subnet1 bash -c 'python3 -m http.server 8082 --bind 172.16.1.1 > /tmp/vpcctl/vpc2-subnet1-8082.log 2>&1 &'
echo "VPC2 Subnet1 server started on 172.16.1.1:8082"

sleep 3

# Verify servers are running
echo ""
echo "Verifying servers..."
ps aux | grep "python3 -m http.server" | grep -v grep

echo ""
echo "✅ Setup complete!"
echo ""
echo "=== VPC Infrastructure Ready ==="
sudo bash scripts/vpcctl list
echo ""
echo "Servers running:"
echo "  VPC1 Public:  10.0.1.1:8080"
echo "  VPC1 Private: 10.0.2.1:8081"
echo "  VPC2 Subnet1: 172.16.1.1:8082"