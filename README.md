# 🌅 Cece - Your Digital Legacy Server

A fully automated DigitalOcean droplet setup with mobile-first design, persistent tmux sessions, sunset terminal theme, and real-time progress notifications.

## ✨ Features

- **One-Command Setup**: Automated DigitalOcean droplet provisioning
- **Mobile-First Design**: Optimized for Termius on iOS/Android
- **Persistent Sessions**: Tmux configuration for seamless device switching
- **Sunset Theme**: Beautiful warm color scheme across all terminal tools
- **Real-Time Notifications**: Get badge updates on your phone while at brunch
- **Legacy Monitoring**: Automated progress tracking and motivational updates
- **Security Hardened**: UFW firewall, fail2ban, automatic updates

## 🚀 Quick Start

### Prerequisites

1. **DigitalOcean Account**: [Sign up here](https://www.digitalocean.com)
2. **API Token**: Create one at [DigitalOcean API Tokens](https://cloud.digitalocean.com/account/api/tokens)
3. **Termius App**: Download for [iOS](https://apps.apple.com/app/termius-ssh-client/id549039908) or [Android](https://play.google.com/store/apps/details?id=com.server.auditor.ssh.client)

### Installation

1. **Clone the repository**:
```bash
git clone https://github.com/yourusername/cece.git
cd cece
```

2. **Set your DigitalOcean API token**:
```bash
export DO_API_TOKEN="your-token-here"
```

3. **Run the setup script**:
```bash
chmod +x scripts/setup-droplet.sh
./scripts/setup-droplet.sh
```

This will:
- Install doctl CLI if needed
- Generate SSH keys
- Create a $6/month droplet (1GB RAM, 25GB SSD)
- Configure the 'cece' user with sudo access
- Install Docker, tmux, and development tools
- Apply the sunset terminal theme
- Set up the notification system

## 📱 Mobile Setup (Termius)

### Automatic Import

After setup completes, import the generated configuration:

1. Open Termius
2. Go to Settings → Import/Export
3. Select `termius_import.yaml` from the repo
4. Connect with one tap!

### Manual Setup

1. Open Termius and tap '+'
2. Enter:
   - **Label**: Cece Server
   - **Hostname**: (shown after setup)
   - **Username**: cece
   - **Port**: 22
3. For Authentication:
   - Choose 'SSH Key'
   - Import: `~/.ssh/id_ed25519_cece`
4. Save and connect!

## 🎮 Using Tmux (Mobile-Friendly)

### Quick Connect
```bash
m  # Instantly attach to persistent session
```

### Key Commands
- **Detach**: `Ctrl-a d` (session keeps running)
- **Navigate Panes**: `Alt + Arrow Keys`
- **Switch Windows**: `Shift + Left/Right`
- **Split Vertical**: `Ctrl-a |`
- **Split Horizontal**: `Ctrl-a -`
- **Zoom Pane**: `Ctrl-a z`

### Why Tmux?
- Sessions persist across disconnections
- Switch between laptop and mobile seamlessly
- Multiple windows for different tasks
- Touch-friendly with mouse support enabled

## 🔔 Notifications System

Get real-time updates on your phone about server activity!

### Setup Notifications

```bash
./scripts/notification-system.sh setup
```

Choose from:
- **ntfy.sh** (Recommended - free, no account needed)
- **Pushover** (Premium features)
- **IFTTT** (Integrations)
- **Custom Webhook**

### For ntfy.sh (Recommended)

1. Install [ntfy app](https://ntfy.sh/docs/subscribe/phone/)
2. Subscribe to topic: `cece-legacy`
3. Get badge notifications automatically!

### Start Legacy Monitor

```bash
# Run as daemon (recommended)
./scripts/legacy-monitor.sh daemon

# Or run in foreground
./scripts/legacy-monitor.sh start
```

You'll receive notifications for:
- New git commits
- Docker container changes
- Build completions
- Resource alerts
- Hourly summaries with motivational messages
- Special "Brunch Mode" on weekends!

## 🌅 Sunset Theme

The terminal features a warm sunset color palette:
- Deep purples and oranges in tmux status bar
- Gradient colors in bash prompt
- Themed vim, nano, and htop configurations
- Optimized for readability on mobile screens

## 📁 Project Structure

```
cece/
├── scripts/
│   ├── setup-droplet.sh        # Main automation script
│   ├── setup-user.sh            # User configuration
│   ├── cloud-init.yaml          # Droplet initialization
│   ├── termius-helper.sh        # Termius config generator
│   ├── tmux-setup.sh            # Tmux + sunset theme
│   ├── sunset-terminal.sh       # Terminal theming
│   ├── notification-system.sh   # Mobile notifications
│   └── legacy-monitor.sh        # Activity monitoring
├── termius_import.yaml          # Generated after setup
├── connection_details.txt       # Connection reference
└── README.md                    # This file
```

## 🛠️ Included Tools

### Development
- Git, Node.js, npm, Python3
- Docker & Docker Compose
- Build essentials

### Utilities
- tmux (persistent sessions)
- htop (system monitor)
- nano & vim (editors)
- curl, wget, jq

### Security
- UFW firewall
- fail2ban
- Automatic security updates
- SSH key-only authentication

## 💡 Tips & Tricks

### Mobile Usage
- Use `m` to quickly attach to tmux
- Enable haptic feedback in Termius
- Increase font size for outdoor use
- Use landscape mode for more screen space

### Productivity
- Let legacy-monitor run 24/7
- Check badge count during meetings
- Weekend brunch mode sends motivational quotes
- Hourly summaries keep you informed

### Customization
- Edit `~/.tmux.conf` for tmux settings
- Modify `~/.sunset-theme` for colors
- Adjust notification frequency in `legacy-monitor.sh`

## 🔧 Troubleshooting

### Can't connect via SSH?
```bash
# Check droplet status
doctl compute droplet list

# Test connection verbosely
ssh -vvv -i ~/.ssh/id_ed25519_cece cece@<ip>
```

### Tmux issues?
```bash
# List sessions
tmux ls

# Force kill all sessions
tmux kill-server

# Reconnect
m
```

### Not receiving notifications?
```bash
# Test notification system
./scripts/notification-system.sh test

# Check monitor status
systemctl status cece-monitor
```

## 🚦 Commands Reference

### Server Management
```bash
# Create droplet
./scripts/setup-droplet.sh

# Configure Termius
./scripts/termius-helper.sh <droplet-ip>

# Setup notifications
./scripts/notification-system.sh setup
```

### Daily Usage
```bash
# Connect to tmux
m

# Detach (keeps running)
Ctrl-a d

# View cheatsheet
cat ~/tmux-cheatsheet.md
```

### Monitoring
```bash
# Start monitor daemon
./scripts/legacy-monitor.sh daemon

# Send test notification
./scripts/legacy-monitor.sh test

# View logs
journalctl -u cece-monitor -f
```

## 📊 Server Specs

**DigitalOcean $6/month Droplet:**
- 1 vCPU
- 1GB RAM
- 25GB SSD
- 1TB Transfer
- Ubuntu 24.04 LTS

## 🎯 Perfect For

- Side projects that need a home
- Learning DevOps and cloud deployment
- Building your digital legacy
- Impressing friends at brunch with badge notifications
- Having a persistent development environment

## 📝 License

MIT - Build your legacy freely!

## 🌟 Your Legacy Awaits

Every notification is a step toward building something amazing. Whether you're at brunch, commuting, or relaxing, your server is working hard, sending you updates, and growing your digital legacy.

**Start building today!** 🚀

---

*"Your legacy is being written in the cloud, one notification at a time."* 🌅