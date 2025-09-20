#!/bin/bash

# User Setup Script for DigitalOcean Droplet
# This script creates and configures the 'cece' user with sudo privileges

set -euo pipefail

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

print_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Configuration
USERNAME="cece"
USER_HOME="/home/$USERNAME"

# Create user if doesn't exist
create_user() {
    if id "$USERNAME" &>/dev/null; then
        print_info "User '$USERNAME' already exists"
    else
        print_info "Creating user '$USERNAME'..."
        useradd -m -s /bin/bash "$USERNAME"
        print_info "User created successfully"
    fi
}

# Setup sudo access
setup_sudo() {
    print_info "Setting up sudo access for '$USERNAME'..."

    # Add user to sudo group
    usermod -aG sudo "$USERNAME"

    # Enable passwordless sudo
    echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/$USERNAME"
    chmod 440 "/etc/sudoers.d/$USERNAME"

    print_info "Sudo access configured"
}

# Setup SSH access
setup_ssh() {
    print_info "Setting up SSH access..."

    # Create .ssh directory
    mkdir -p "$USER_HOME/.ssh"
    chmod 700 "$USER_HOME/.ssh"

    # Copy root's authorized_keys to user
    if [ -f /root/.ssh/authorized_keys ]; then
        cp /root/.ssh/authorized_keys "$USER_HOME/.ssh/authorized_keys"
        chmod 600 "$USER_HOME/.ssh/authorized_keys"
        chown -R "$USERNAME:$USERNAME" "$USER_HOME/.ssh"
        print_info "SSH keys copied from root"
    else
        print_error "No SSH keys found in /root/.ssh/authorized_keys"
    fi
}

# Install essential packages
install_packages() {
    print_info "Updating package list..."
    apt-get update -qq

    print_info "Installing essential packages..."
    # Install core packages first
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
        curl \
        wget \
        git \
        vim \
        nano \
        htop \
        net-tools \
        software-properties-common \
        apt-transport-https \
        ca-certificates \
        gnupg \
        lsb-release \
        ufw \
        unzip \
        jq \
        tmux \
        python3-pip

    # Try to install optional packages (may not be available in all repos)
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq build-essential 2>/dev/null || true
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq fail2ban 2>/dev/null || true

    # Install Node.js via NodeSource repository
    curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - 2>/dev/null || true
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nodejs 2>/dev/null || true

    print_info "Packages installed successfully"
}

# Configure firewall
configure_firewall() {
    print_info "Configuring UFW firewall..."

    # Allow SSH
    ufw allow OpenSSH

    # Allow common ports (can be customized)
    ufw allow 80/tcp   # HTTP
    ufw allow 443/tcp  # HTTPS
    ufw allow 3000/tcp # Development server
    ufw allow 8080/tcp # Alternative HTTP

    # Enable firewall
    ufw --force enable

    print_info "Firewall configured and enabled"
}

# Setup fail2ban for SSH protection
setup_fail2ban() {
    print_info "Configuring fail2ban..."

    # Check if fail2ban is installed
    if command -v fail2ban-client &> /dev/null; then
        cat > /etc/fail2ban/jail.local <<EOF
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 5

[sshd]
enabled = true
port = ssh
logpath = /var/log/auth.log
EOF

        systemctl restart fail2ban 2>/dev/null || true
        systemctl enable fail2ban 2>/dev/null || true

        print_info "fail2ban configured for SSH protection"
    else
        print_info "fail2ban not available, skipping configuration"
    fi
}

# Configure system settings
configure_system() {
    print_info "Configuring system settings..."

    # Set timezone
    timedatectl set-timezone America/New_York

    # Configure swap (useful for low memory droplets)
    if [ ! -f /swapfile ]; then
        print_info "Creating 1GB swap file..."
        fallocate -l 1G /swapfile
        chmod 600 /swapfile
        mkswap /swapfile
        swapon /swapfile
        echo '/swapfile none swap sw 0 0' >> /etc/fstab

        # Optimize swap settings
        echo "vm.swappiness=10" >> /etc/sysctl.conf
        echo "vm.vfs_cache_pressure=50" >> /etc/sysctl.conf
        sysctl -p
    fi

    # Set up automatic security updates
    print_info "Enabling automatic security updates..."
    DEBIAN_FRONTEND=noninteractive apt-get install -y unattended-upgrades
    dpkg-reconfigure -plow unattended-upgrades

    print_info "System configuration complete"
}

# Setup development environment for cece user
setup_dev_environment() {
    print_info "Setting up development environment for '$USERNAME'..."

    # Create common directories
    sudo -u "$USERNAME" mkdir -p "$USER_HOME/projects"
    sudo -u "$USERNAME" mkdir -p "$USER_HOME/scripts"
    sudo -u "$USERNAME" mkdir -p "$USER_HOME/.config"

    # Setup bash profile
    cat > "$USER_HOME/.bashrc" <<'EOF'
# ~/.bashrc

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# History settings
HISTCONTROL=ignoreboth
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend

# Update window size after each command
shopt -s checkwinsize

# Colored prompt
PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '

# Aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias df='df -h'
alias free='free -h'
alias docker-compose='docker compose'

# Git aliases
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline -10'

# Node.js
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Python
export PATH="$HOME/.local/bin:$PATH"

# Custom scripts
export PATH="$HOME/scripts:$PATH"

# Set default editor
export EDITOR=nano

# Welcome message
echo "Welcome to Cece Server!"
echo "System: $(uname -srm)"
echo "Uptime: $(uptime -p)"
echo ""
EOF

    chown "$USERNAME:$USERNAME" "$USER_HOME/.bashrc"

    print_info "Development environment configured"
}

# Install Docker (optional but useful)
install_docker() {
    print_info "Installing Docker..."

    # Add Docker's official GPG key
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

    # Set up the stable repository
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Install Docker Engine
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-compose-plugin

    # Add user to docker group
    usermod -aG docker "$USERNAME"

    # Enable and start Docker
    systemctl enable docker
    systemctl start docker

    print_info "Docker installed successfully"
}

# Main execution
main() {
    print_info "Starting server setup..."

    create_user
    setup_sudo
    setup_ssh
    install_packages
    configure_firewall
    setup_fail2ban
    configure_system
    setup_dev_environment
    install_docker

    print_info "Server setup complete! 🎉"
    print_info "You can now SSH as user: $USERNAME"
}

# Run main function
main "$@"