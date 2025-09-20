#!/bin/bash

# Termius SSH Configuration Helper
# This script generates configuration files and instructions for Termius

set -euo pipefail

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
print_step() { echo -e "${BLUE}[STEP]${NC} $1"; }
print_warn() { echo -e "${YELLOW}[NOTE]${NC} $1"; }

# Configuration
DROPLET_IP="${1:-}"
SSH_KEY_PATH="$HOME/.ssh/id_ed25519_cece"
USERNAME="cece"

# Check if IP was provided
if [ -z "$DROPLET_IP" ]; then
    if [ -f "droplet_ip.txt" ]; then
        DROPLET_IP=$(cat droplet_ip.txt)
        print_info "Using IP from droplet_ip.txt: $DROPLET_IP"
    else
        print_warn "Usage: $0 <droplet-ip>"
        echo "Or run setup-droplet.sh first to get the IP automatically"
        exit 1
    fi
fi

# Generate SSH config entry
generate_ssh_config() {
    print_info "Generating SSH config entry..."

    local ssh_config="$HOME/.ssh/config"
    local config_entry="
# Cece DigitalOcean Droplet
Host cece-server
    HostName $DROPLET_IP
    User $USERNAME
    Port 22
    IdentityFile $SSH_KEY_PATH
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null"

    # Check if entry already exists
    if grep -q "Host cece-server" "$ssh_config" 2>/dev/null; then
        print_warn "SSH config entry for 'cece-server' already exists"
        print_info "You can connect with: ssh cece-server"
    else
        echo "$config_entry" >> "$ssh_config"
        print_info "SSH config entry added to $ssh_config"
        print_info "You can now connect with: ssh cece-server"
    fi
}

# Generate Termius import file
generate_termius_import() {
    print_info "Generating Termius import configuration..."

    # Create Termius export format (YAML)
    cat > termius_import.yaml <<EOF
# Termius Import Configuration
# Import this file in Termius: Settings > Import/Export > Import from File

version: 1
groups:
  - name: "DigitalOcean"
    id: "digitalocean-group"

hosts:
  - label: "Cece Server"
    group: "digitalocean-group"
    address: "$DROPLET_IP"
    port: 22
    username: "$USERNAME"
    tags:
      - "digitalocean"
      - "cece"
      - "ubuntu"
    ssh_config: |
      StrictHostKeyChecking no
      UserKnownHostsFile /dev/null
EOF

    print_info "Termius YAML configuration saved to: termius_import.yaml"

    # Also create JSON format for compatibility
    cat > termius_import.json <<EOF
{
  "version": "1.0",
  "hosts": [
    {
      "label": "Cece Server",
      "address": "$DROPLET_IP",
      "port": 22,
      "username": "$USERNAME",
      "authentication": {
        "type": "key",
        "key": {
          "name": "cece-key",
          "private_key_path": "$SSH_KEY_PATH"
        }
      },
      "tags": ["digitalocean", "cece", "ubuntu"],
      "ssh_options": {
        "StrictHostKeyChecking": "no"
      }
    }
  ],
  "keys": [
    {
      "name": "cece-key",
      "private_key_path": "$SSH_KEY_PATH",
      "public_key_path": "${SSH_KEY_PATH}.pub"
    }
  ]
}
EOF

    print_info "Termius JSON configuration saved to: termius_import.json"
}

# Generate connection string for manual entry
generate_connection_string() {
    print_info "Generating connection details..."

    cat > connection_details.txt <<EOF
====================================
CECE SERVER CONNECTION DETAILS
====================================

Server IP: $DROPLET_IP
Username: $USERNAME
Port: 22
SSH Key: $SSH_KEY_PATH

Quick Connect Command:
ssh -i $SSH_KEY_PATH $USERNAME@$DROPLET_IP

Using SSH Config (after setup):
ssh cece-server

====================================
TERMIUS SETUP INSTRUCTIONS
====================================

Method 1: Import Configuration File
------------------------------------
1. Open Termius
2. Go to Settings > Import/Export
3. Choose "Import from File"
4. Select either:
   - termius_import.yaml (recommended)
   - termius_import.json

Method 2: Manual Configuration
-------------------------------
1. Open Termius
2. Click "+" to add new host
3. Enter the following:
   - Label: Cece Server
   - Address: $DROPLET_IP
   - Port: 22
   - Username: $USERNAME
4. For Authentication:
   - Choose "SSH Key"
   - Import key from: $SSH_KEY_PATH
5. (Optional) Add tags: digitalocean, cece
6. Save and connect!

Method 3: Quick Connect URL
----------------------------
In Termius, you can use:
ssh://$USERNAME@$DROPLET_IP:22

Then add your SSH key when prompted.

====================================
TROUBLESHOOTING
====================================

If you have connection issues:

1. Verify the server is running:
   ping $DROPLET_IP

2. Check SSH service:
   ssh -v $USERNAME@$DROPLET_IP

3. Verify your SSH key:
   ssh-add -l

4. Test with verbose mode:
   ssh -vvv -i $SSH_KEY_PATH $USERNAME@$DROPLET_IP

====================================
EOF

    print_info "Connection details saved to: connection_details.txt"
}

# Copy SSH key to clipboard (macOS)
copy_to_clipboard() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        print_info "Copying SSH private key path to clipboard..."
        echo "$SSH_KEY_PATH" | pbcopy
        print_info "Path copied! You can paste it in Termius when adding the SSH key"
        print_warn "Remember: Never share your private key with anyone!"
    fi
}

# Display Termius setup steps
show_termius_steps() {
    echo ""
    print_step "TERMIUS QUICK SETUP STEPS:"
    echo ""
    echo "1️⃣  Open Termius on your Mac"
    echo ""
    echo "2️⃣  Click the '+' button to add a new host"
    echo ""
    echo "3️⃣  Enter these details:"
    echo "    • Label: ${GREEN}Cece Server${NC}"
    echo "    • Address: ${GREEN}$DROPLET_IP${NC}"
    echo "    • Username: ${GREEN}$USERNAME${NC}"
    echo ""
    echo "4️⃣  For Authentication:"
    echo "    • Select 'SSH Key'"
    echo "    • Click 'Import from file'"
    echo "    • Navigate to: ${GREEN}$SSH_KEY_PATH${NC}"
    echo ""
    echo "5️⃣  Click 'Save' and then 'Connect'"
    echo ""
    print_info "That's it! You should now be connected to your server."
}

# Main execution
main() {
    print_info "Termius Configuration Helper"
    echo ""

    # Check if SSH key exists
    if [ ! -f "$SSH_KEY_PATH" ]; then
        print_warn "SSH key not found at: $SSH_KEY_PATH"
        print_info "Please run setup-droplet.sh first to generate the SSH key"
        exit 1
    fi

    generate_ssh_config
    generate_termius_import
    generate_connection_string
    copy_to_clipboard
    show_termius_steps

    echo ""
    print_info "✅ Configuration files generated successfully!"
    print_info "📁 Files created:"
    echo "    • termius_import.yaml (for importing)"
    echo "    • termius_import.json (alternative format)"
    echo "    • connection_details.txt (manual reference)"
    echo ""
    print_warn "Keep your SSH private key secure: $SSH_KEY_PATH"
}

# Run main function
main "$@"