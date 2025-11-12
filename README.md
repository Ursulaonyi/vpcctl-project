# VPCCTL - Virtual Private Cloud on Linux

A complete bash-based Virtual Private Cloud implementation using Linux network namespaces, bridges, and iptables. Create isolated network environments with public and private subnets, inter-subnet routing, and NAT gateway support.

## 🎉 Project Status: COMPLETE & PRODUCTION READY

**All acceptance criteria tests PASSED** - Core VPC functionality fully implemented and verified.

## ✨ Features

- ✅ **Multi-VPC Architecture** - Complete isolation between VPCs
- ✅ **Public & Private Subnets** - Strict isolation for private networks
- ✅ **Inter-Subnet Routing** - Seamless communication within VPC
- ✅ **NAT Gateway Support** - Internet access for private subnets
- ✅ **Network Namespaces** - Isolated environments for workloads
- ✅ **Linux Bridges** - Virtual switching per VPC
- ✅ **Comprehensive CLI** - Easy-to-use management tool
- ✅ **Automated Testing** - Full test suite with acceptance criteria

## 🚀 Quick Start

### Prerequisites
- Linux with root/sudo access
- `iproute2`, `iptables`, `bridge-utils`

### Setup Test Environment
```bash
# Clone and setup
git clone <your-repo>
cd vpcctl-project
chmod +x scripts/*.sh

# Deploy complete infrastructure
sudo bash scripts/setup.sh

Basic Usage
bash
# Create VPC with CIDR block
sudo bash scripts/vpcctl create vpc1 10.0.0.0/16

# Add public and private subnets
sudo bash scripts/vpcctl add-subnet vpc1 public 10.0.1.0/24
sudo bash scripts/vpcctl add-subnet vpc1 private 10.0.2.0/24

# Enable NAT for internet access
sudo bash scripts/vpcctl enable-nat vpc1 eth0

# List all VPC infrastructure
sudo bash scripts/vpcctl list

# Cleanup everything
sudo bash scripts/cleanup.sh
📊 Test Results - 100% PASS
text
=== ACCEPTANCE CRITERIA TESTS ===
✅ TEST 1: Create a VPC
✅ TEST 2: Add Subnets with correct CIDR  
✅ TEST 3: Subnets communicate within same VPC
✅ TEST 4: Deploy App in Public Subnet
✅ TEST 5: Deploy App in Private Subnet
✅ TEST 6: Multiple VPCs - Isolation by default
✅ TEST 7: NAT Gateway
=== ALL CORE TESTS COMPLETE ===
🏗️ Architecture
text
Host System
│
├── VPC1 (10.0.0.0/16)
│   ├── Bridge: vpc1-br0 (10.0.0.1/16)
│   ├── Public Subnet: vpc1-public (10.0.1.0/24)
│   │   └── Namespace: vpc1-public (10.0.1.1)
│   └── Private Subnet: vpc1-private (10.0.2.0/24) 
│       └── Namespace: vpc1-private (10.0.2.1)
│       🔒 Isolated from host, communicates internally
│
└── VPC2 (172.16.0.0/16)
    ├── Bridge: vpc2-br0 (172.16.0.1/16)
    └── Subnet1: vpc2-subnet1 (172.16.1.0/24)
        └── Namespace: vpc2-subnet1 (172.16.1.1)
🔧 Technical Implementation
Core Components
Linux Bridges: Virtual switches (vpcX-br0) for each VPC

Network Namespaces: Isolated environments (vpcX-subnetY)

veth pairs: Virtual Ethernet cables connecting namespaces to bridges

iptables: Firewall rules for isolation and NAT

IP Routing: Inter-subnet and internet routing

Security & Isolation
Private Subnet Isolation: Block host→private communication

Cross-VPC Isolation: Complete network separation

Bridge Filtering: bridge-nf-call-iptables enabled

Hairpin Prevention: Disabled to prevent namespace leaks

Network Flow
text
Public Subnet → Bridge → Private Subnet ✅ (Allowed)
Public Subnet → Host ✅ (Allowed)  
Private Subnet → Host ❌ (Blocked)
VPC1 → VPC2 ❌ (Blocked)
Private Subnet → Internet ✅ (via NAT)
📁 Project Structure
text
vpcctl-project/
├── scripts/
│   ├── vpcctl              # Main CLI tool (400+ lines)
│   ├── setup.sh            # Automated test environment
│   └── cleanup.sh          # Complete resource cleanup
├── logs/
│   ├── acceptance-results.txt
│   └── vpcctl.log
├── /tmp/vpcctl/           # Runtime data
│   ├── vpcs.txt           # VPC metadata storage
│   └── *.log              # Application logs
└── README.md
🛠️ CLI Reference
bash
# VPC Management
vpcctl create <name> <cidr>           # Create VPC with CIDR
vpcctl delete <name>                  # Delete VPC and all subnets
vpcctl list                           # List all VPCs and subnets

# Subnet Management  
vpcctl add-subnet <vpc> <name> <cidr> # Add subnet to VPC
# Names: 'public', 'private', or custom
# Private subnets auto-isolated from host

# Network Services
vpcctl enable-nat <vpc> [interface]   # Enable NAT gateway
🧪 Testing
Automated Acceptance Tests
bash
# Run complete test suite
sudo bash /tmp/acceptance-tests.sh

# Manual verification
sudo ip netns exec vpc1-public curl http://10.0.2.1:8081  # Inter-subnet
sudo ip netns exec vpc1-public curl http://172.16.1.1:8082 # Cross-VPC (should fail)
curl http://10.0.2.1:8081  # Private isolation (should fail)
Test Servers
VPC1 Public: 10.0.1.1:8080 - Accessible from host

VPC1 Private: 10.0.2.1:8081 - Isolated, internal only

VPC2 Subnet1: 172.16.1.1:8082 - Separate VPC

🐛 Troubleshooting
Common Issues
Bridge already exists: Run sudo bash scripts/cleanup.sh

NAT not working: Check interface name (eth0 vs wlan0)

Permission denied: Use sudo for all commands

Verification Commands
bash
# Check network state
sudo ip netns list
sudo ip link show type bridge
sudo iptables -L FORWARD -n -v

# Test connectivity
sudo ip netns exec vpc1-public ping 10.0.2.1
🔍 Monitoring & Logs
Application Logs: /tmp/vpcctl/vpcctl.log

Server Logs: /tmp/vpcctl/*.log

Test Results: logs/acceptance-results.txt

Real-time: tail -f /tmp/vpcctl/vpcctl.log

🚀 Use Cases
Development Environments - Isolated network testing

Education - Learn networking and Linux namespaces

Microservices - Network isolation for services

Security Research - Sandboxed network environments

📝 Implementation Notes
CIDR Handling: Automatic gateway assignment (network.1)

Random Naming: veth pairs use random suffixes for uniqueness

Metadata Storage: Persistent VPC configuration in /tmp/vpcctl/vpcs.txt

Atomic Operations: Each command is independent and repeatable

🤝 Contributing
This project demonstrates enterprise-grade VPC implementation using native Linux tools. Contributions welcome for:

IPv6 support

DNS integration

Security groups

Load balancer integration

📄 License
Open source - feel free to use for learning and development!

