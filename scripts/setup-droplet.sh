#!/bin/bash

# DigitalOcean Droplet Setup Script
# This script automates the creation and configuration of a DigitalOcean droplet
# with the $6/month plan (1GB RAM, 1 vCPU, 25GB SSD)

set -euo pipefail

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
print_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Configuration
DROPLET_NAME="${DROPLET_NAME:-cece-server}"
DROPLET_SIZE="s-1vcpu-1gb"  # $6/month plan
DROPLET_REGION="${DROPLET_REGION:-nyc1}"
DROPLET_IMAGE="ubuntu-24-04-x64"
SSH_KEY_NAME="${SSH_KEY_NAME:-cece-ssh-key}"
DO_API_TOKEN="${DO_API_TOKEN:-}"

# Check if doctl is installed
check_doctl() {
    if ! command -v doctl &> /dev/null; then
        print_error "doctl CLI is not installed."
        print_info "Installing doctl via Homebrew..."

        if command -v brew &> /dev/null; then
            brew install doctl
        else
            print_error "Homebrew is not installed. Please install doctl manually:"
            print_info "Visit: https://docs.digitalocean.com/reference/doctl/how-to/install/"
            exit 1
        fi
    else
        print_info "doctl is installed: $(doctl version)"
    fi
}

# Authenticate with DigitalOcean
authenticate() {
    if [ -z "$DO_API_TOKEN" ]; then
        print_warn "DO_API_TOKEN environment variable not set."
        print_info "Please enter your DigitalOcean API token:"
        print_info "(You can create one at: https://cloud.digitalocean.com/account/api/tokens)"
        read -rs DO_API_TOKEN
        export DO_API_TOKEN
    fi

    print_info "Authenticating with DigitalOcean..."
    if doctl auth init -t "$DO_API_TOKEN" 2>/dev/null; then
        print_info "Authentication successful!"
    else
        print_error "Authentication failed. Please check your API token."
        exit 1
    fi
}

# Generate SSH key if it doesn't exist
generate_ssh_key() {
    local ssh_key_path="$HOME/.ssh/id_ed25519_cece"

    if [ ! -f "$ssh_key_path" ]; then
        print_info "Generating new SSH key pair..."
        ssh-keygen -t ed25519 -f "$ssh_key_path" -C "cece@droplet" -N ""
        print_info "SSH key generated at: $ssh_key_path"
    else
        print_info "SSH key already exists at: $ssh_key_path"
    fi

    # Upload SSH key to DigitalOcean
    print_info "Uploading SSH key to DigitalOcean..."
    local public_key=$(cat "${ssh_key_path}.pub")

    # Check if key already exists
    if doctl compute ssh-key list --format Name --no-header | grep -q "^${SSH_KEY_NAME}$"; then
        print_info "SSH key '$SSH_KEY_NAME' already exists in DigitalOcean"
        SSH_KEY_ID=$(doctl compute ssh-key list --format ID,Name --no-header | grep "${SSH_KEY_NAME}$" | awk '{print $1}')
    else
        SSH_KEY_ID=$(doctl compute ssh-key create "$SSH_KEY_NAME" --public-key "$public_key" --format ID --no-header)
        print_info "SSH key uploaded successfully (ID: $SSH_KEY_ID)"
    fi
}

# Create the droplet
create_droplet() {
    print_info "Creating DigitalOcean droplet..."
    print_info "  Name: $DROPLET_NAME"
    print_info "  Size: $DROPLET_SIZE (\$6/month)"
    print_info "  Region: $DROPLET_REGION"
    print_info "  Image: $DROPLET_IMAGE"

    # Check if droplet already exists
    if doctl compute droplet list --format Name --no-header | grep -q "^${DROPLET_NAME}$"; then
        print_warn "Droplet '$DROPLET_NAME' already exists!"
        print_info "Do you want to continue with the existing droplet? (y/n)"
        read -r response
        if [ "$response" != "y" ]; then
            exit 0
        fi
        DROPLET_IP=$(doctl compute droplet list --format Name,PublicIPv4 --no-header | grep "^${DROPLET_NAME}" | awk '{print $2}')
    else
        # Create new droplet with user data script
        DROPLET_IP=$(doctl compute droplet create "$DROPLET_NAME" \
            --size "$DROPLET_SIZE" \
            --image "$DROPLET_IMAGE" \
            --region "$DROPLET_REGION" \
            --ssh-keys "$SSH_KEY_ID" \
            --user-data-file "$(dirname "$0")/cloud-init.yaml" \
            --wait \
            --format PublicIPv4 \
            --no-header)

        print_info "Droplet created successfully!"
    fi

    print_info "Droplet IP: $DROPLET_IP"
    echo "$DROPLET_IP" > droplet_ip.txt
}

# Wait for SSH to be ready
wait_for_ssh() {
    print_info "Waiting for SSH to be ready..."
    local max_attempts=30
    local attempt=1

    while [ $attempt -le $max_attempts ]; do
        if ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -i "$HOME/.ssh/id_ed25519_cece" root@"$DROPLET_IP" "echo SSH is ready" 2>/dev/null; then
            print_info "SSH connection established!"
            return 0
        fi

        echo -n "."
        sleep 5
        ((attempt++))
    done

    print_error "Failed to establish SSH connection after $max_attempts attempts"
    return 1
}

# Configure the droplet
configure_droplet() {
    print_info "Configuring droplet with initial setup..."

    # Copy setup script to droplet
    scp -o StrictHostKeyChecking=no -i "$HOME/.ssh/id_ed25519_cece" \
        "$(dirname "$0")/setup-user.sh" root@"$DROPLET_IP":/tmp/

    # Execute setup script
    ssh -o StrictHostKeyChecking=no -i "$HOME/.ssh/id_ed25519_cece" root@"$DROPLET_IP" \
        "bash /tmp/setup-user.sh"

    print_info "Droplet configuration complete!"
}

# Generate Termius configuration
generate_termius_config() {
    print_info "Generating Termius configuration..."

    cat > termius_config.json <<EOF
{
  "host": {
    "label": "Cece Server",
    "address": "$DROPLET_IP",
    "port": 22,
    "username": "cece",
    "authentication": {
      "type": "ssh-key",
      "key_path": "$HOME/.ssh/id_ed25519_cece"
    },
    "tags": ["digitalocean", "cece"]
  }
}
EOF

    print_info "Termius configuration saved to: termius_config.json"
    print_info "You can import this configuration in Termius"
}

# Main execution
main() {
    print_info "Starting DigitalOcean droplet setup..."

    check_doctl
    authenticate
    generate_ssh_key
    create_droplet
    wait_for_ssh
    configure_droplet
    generate_termius_config

    print_info "Setup complete! 🎉"
    print_info ""
    print_info "Connection details:"
    print_info "  IP Address: $DROPLET_IP"
    print_info "  Username: cece"
    print_info "  SSH Key: $HOME/.ssh/id_ed25519_cece"
    print_info ""
    print_info "To connect via SSH:"
    print_info "  ssh -i $HOME/.ssh/id_ed25519_cece cece@$DROPLET_IP"
    print_info ""
    print_info "For Termius: Import the configuration from termius_config.json"
}

# Run main function
main "$@"