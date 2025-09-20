#!/bin/bash

# Tmux Setup Script for Persistent Sessions
# Enables seamless switching between laptop and mobile devices

set -euo pipefail

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
print_step() { echo -e "${BLUE}[STEP]${NC} $1"; }

# Create tmux configuration
create_tmux_config() {
    print_info "Creating optimized tmux configuration..."

    cat > ~/.tmux.conf <<'EOF'
# Cece Tmux Configuration
# Optimized for laptop and mobile access

# Set prefix to Ctrl-a (easier on mobile)
unbind C-b
set-option -g prefix C-a
bind-key C-a send-prefix

# Enable mouse support (useful for mobile)
set -g mouse on

# Start windows and panes at 1, not 0
set -g base-index 1
setw -g pane-base-index 1

# Renumber windows when one is closed
set -g renumber-windows on

# Increase history limit
set -g history-limit 50000

# Enable 256 colors
set -g default-terminal "screen-256color"

# Sunset Theme Configuration
# Warm oranges, purples, and pinks for a sunset aesthetic

# Status bar - gradient from deep purple to warm orange
set -g status-style bg=colour54,fg=colour215
set -g status-left '#[fg=colour255,bg=colour202,bold] #S #[fg=colour202,bg=colour54]'
set -g status-right '#[fg=colour209,bg=colour54]#[fg=colour255,bg=colour209,bold] #H | %a %h-%d %H:%M '
set -g status-left-length 50
set -g status-right-length 50

# Window status - warm sunset colors
setw -g window-status-current-style fg=colour255,bg=colour167,bold
setw -g window-status-current-format ' #I:#W#F '
setw -g window-status-style fg=colour180,bg=colour54
setw -g window-status-format ' #I:#W#F '

# Pane borders - purple to orange gradient feel
set -g pane-border-style fg=colour97
set -g pane-active-border-style fg=colour209

# Message text - warm orange on purple
set -g message-style bg=colour54,fg=colour214

# Enable activity alerts
setw -g monitor-activity on
set -g visual-activity on

# Split panes using | and -
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"
unbind '"'
unbind %

# Easy pane navigation (vim-like)
bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R

# Alt+Arrow keys to switch panes (mobile friendly)
bind -n M-Left select-pane -L
bind -n M-Right select-pane -R
bind -n M-Up select-pane -U
bind -n M-Down select-pane -D

# Shift+Arrow to switch windows
bind -n S-Left previous-window
bind -n S-Right next-window

# Easy resize panes
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5

# Reload config
bind r source-file ~/.tmux.conf \; display-message "Config reloaded!"

# Copy mode vi bindings
setw -g mode-keys vi
bind -T copy-mode-vi v send -X begin-selection
bind -T copy-mode-vi y send -X copy-selection-and-cancel

# Keep current directory when creating new windows/panes
bind c new-window -c "#{pane_current_path}"

# Automatic rename off
set-option -g allow-rename off

# No delay for escape key
set -sg escape-time 0

# Display panes timeout
set -g display-panes-time 3000

# Default shell
set-option -g default-shell /bin/bash

# Window notifications
setw -g monitor-activity on
set -g visual-activity on

# Automatic restore (requires tmux-resurrect plugin)
set -g @continuum-restore 'on'
set -g @continuum-boot 'on'

# Session management shortcuts
bind S choose-session
bind N new-session
bind K kill-session

# Quick session switching (Ctrl-a + number)
bind -r 0 switch-client -n
bind -r 9 switch-client -p

# Status bar shows session name, hostname, and time
set -g status-interval 5
set -g status-justify left

# Mobile-friendly: larger pane numbers
set -g display-panes-time 3000
set -g display-panes-active-colour colour33
set -g display-panes-colour colour166

# UTF-8 support
set -q -g status-utf8 on
setw -q -g utf8 on
EOF

    print_info "Tmux configuration created at ~/.tmux.conf"
}

# Create tmux session management script
create_session_script() {
    print_info "Creating session management script..."

    cat > ~/scripts/tmux-cece.sh <<'EOF'
#!/bin/bash

# Tmux Session Manager for Cece
# Ensures persistent sessions across devices

SESSION_NAME="cece"

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_info() { echo -e "${GREEN}→${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }

# Check if tmux is installed
if ! command -v tmux &> /dev/null; then
    print_error "Tmux is not installed. Installing..."
    sudo apt-get update && sudo apt-get install -y tmux
fi

# Function to create default session layout
create_default_layout() {
    # Create main window with 3 panes
    tmux new-window -t $SESSION_NAME:1 -n 'main'

    # Split horizontally
    tmux split-window -h -t $SESSION_NAME:1

    # Split the right pane vertically
    tmux split-window -v -t $SESSION_NAME:1.1

    # Create additional windows
    tmux new-window -t $SESSION_NAME:2 -n 'code'
    tmux new-window -t $SESSION_NAME:3 -n 'logs'
    tmux new-window -t $SESSION_NAME:4 -n 'docker'

    # Set up default commands
    tmux send-keys -t $SESSION_NAME:1.0 'htop' C-m
    tmux send-keys -t $SESSION_NAME:3 'tail -f /var/log/syslog' C-m
    tmux send-keys -t $SESSION_NAME:4 'docker ps' C-m

    # Select first window and first pane
    tmux select-window -t $SESSION_NAME:1
    tmux select-pane -t $SESSION_NAME:1.0
}

# Check if session exists
if tmux has-session -t $SESSION_NAME 2>/dev/null; then
    print_info "Session '$SESSION_NAME' exists"

    # Check if we're already in tmux
    if [ -n "$TMUX" ]; then
        print_warn "Already in tmux. Switching to session '$SESSION_NAME'"
        tmux switch-client -t $SESSION_NAME
    else
        print_info "Attaching to session '$SESSION_NAME'"
        tmux attach-session -t $SESSION_NAME
    fi
else
    print_info "Creating new session '$SESSION_NAME'"

    # Create new session
    tmux new-session -d -s $SESSION_NAME -n 'main'

    # Set up default layout
    create_default_layout

    # Attach to session
    if [ -n "$TMUX" ]; then
        tmux switch-client -t $SESSION_NAME
    else
        tmux attach-session -t $SESSION_NAME
    fi
fi
EOF

    chmod +x ~/scripts/tmux-cece.sh
    print_info "Session management script created at ~/scripts/tmux-cece.sh"
}

# Create auto-start script for SSH login
create_autostart() {
    print_info "Setting up auto-start for tmux sessions..."

    cat >> ~/.bashrc <<'EOF'

# Auto-attach to tmux session on SSH login
# Only run if this is an SSH session and not already in tmux
if [ -n "$SSH_CLIENT" ] && [ -z "$TMUX" ]; then
    # Check if the cece session exists
    if tmux has-session -t cece 2>/dev/null; then
        echo "🔗 Attaching to existing tmux session 'cece'..."
        exec tmux attach-session -t cece
    else
        echo "🚀 Creating new tmux session 'cece'..."
        exec ~/scripts/tmux-cece.sh
    fi
fi

# Tmux aliases for quick access
alias t='tmux'
alias ta='tmux attach -t'
alias tl='tmux list-sessions'
alias tk='tmux kill-session -t'
alias tn='tmux new-session -s'
alias tc='~/scripts/tmux-cece.sh'

# Function to quickly create or attach to project sessions
tmux-project() {
    local project_name="${1:-cece}"
    if tmux has-session -t "$project_name" 2>/dev/null; then
        tmux attach-session -t "$project_name"
    else
        tmux new-session -s "$project_name"
    fi
}

# Show tmux sessions on login
if command -v tmux &> /dev/null; then
    sessions=$(tmux list-sessions 2>/dev/null)
    if [ -n "$sessions" ]; then
        echo "📺 Active tmux sessions:"
        echo "$sessions" | sed 's/^/   /'
        echo ""
    fi
fi
EOF

    print_info "Auto-start configuration added to ~/.bashrc"
}

# Create mobile-friendly shortcuts
create_mobile_shortcuts() {
    print_info "Creating mobile-friendly command shortcuts..."

    cat > ~/scripts/tm <<'EOF'
#!/bin/bash
# Quick tmux attachment script for mobile
exec ~/scripts/tmux-cece.sh
EOF

    chmod +x ~/scripts/tm

    # Create even shorter aliases
    echo "alias m='~/scripts/tm'" >> ~/.bash_aliases
    echo "alias x='exit'" >> ~/.bash_aliases

    print_info "Mobile shortcuts created (use 'm' to connect to tmux)"
}

# Create tmux cheatsheet
create_cheatsheet() {
    print_info "Creating tmux cheatsheet..."

    cat > ~/tmux-cheatsheet.md <<'EOF'
# Tmux Cheatsheet for Cece Server

## Quick Start
- Connect to tmux: `tmux-cece.sh` or just `tc` or `m`
- Detach from tmux: `Ctrl-a d`
- List sessions: `tmux ls` or `tl`

## Key Bindings (Prefix: Ctrl-a)

### Session Management
- `Ctrl-a d` - Detach from session (keeps it running)
- `Ctrl-a S` - Choose session
- `Ctrl-a N` - New session
- `Ctrl-a K` - Kill session
- `Ctrl-a $` - Rename session

### Window Management
- `Ctrl-a c` - Create new window
- `Ctrl-a n` - Next window
- `Ctrl-a p` - Previous window
- `Ctrl-a 0-9` - Switch to window number
- `Ctrl-a ,` - Rename window
- `Ctrl-a &` - Kill window
- `Shift+Left/Right` - Switch windows

### Pane Management
- `Ctrl-a |` - Split vertically
- `Ctrl-a -` - Split horizontally
- `Ctrl-a h/j/k/l` - Navigate panes (vim-style)
- `Alt+Arrow` - Navigate panes (mobile-friendly)
- `Ctrl-a H/J/K/L` - Resize panes
- `Ctrl-a x` - Kill pane
- `Ctrl-a z` - Zoom/unzoom pane
- `Ctrl-a Space` - Toggle layouts

### Copy Mode
- `Ctrl-a [` - Enter copy mode
- `v` - Start selection (in copy mode)
- `y` - Copy selection
- `Ctrl-a ]` - Paste

### Other
- `Ctrl-a r` - Reload config
- `Ctrl-a ?` - Show all key bindings

## Mobile Tips

### Using with Termius
1. Connect to server
2. Type `m` and press Enter (auto-attaches to tmux)
3. Use Alt+Arrow keys for pane navigation
4. Swipe from edge for Termius menu

### Touch-Friendly Commands
- Single letter aliases: `m` (tmux), `x` (exit)
- Arrow navigation works with on-screen keyboards
- Mouse/touch scrolling enabled

### Best Practices for Mobile
1. Use fewer panes (2-3 max)
2. Increase font size in Termius
3. Use window switching instead of many panes
4. Set up common layouts in advance

## Persistent Sessions

Your tmux session 'cece' persists across disconnections:
- Disconnect: Close Termius or lose connection
- Reconnect: SSH back and type `m`
- Everything continues where you left off!

## Quick Commands

```bash
# Connect to main session
m

# List all sessions
tl

# Create new session for a project
tn project-name

# Kill a session
tk session-name

# Quick attach to cece session
tc
```

## Troubleshooting

### Session Issues
```bash
# Force kill all tmux sessions
tmux kill-server

# List tmux processes
ps aux | grep tmux

# Attach to any available session
tmux attach
```

### Connection Issues
```bash
# Detach other clients
tmux detach-client -a

# Force detach all
tmux detach-client -a -t cece
```
EOF

    print_info "Cheatsheet created at ~/tmux-cheatsheet.md"
}

# Install tmux plugins (optional but recommended)
install_tmux_plugins() {
    print_info "Installing tmux plugin manager..."

    # Install TPM (Tmux Plugin Manager)
    if [ ! -d ~/.tmux/plugins/tpm ]; then
        git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

        # Add plugins to tmux.conf
        cat >> ~/.tmux.conf <<'EOF'

# Tmux Plugin Manager
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @plugin 'tmux-plugins/tmux-yank'

# Plugin settings
set -g @resurrect-capture-pane-contents 'on'
set -g @continuum-save-interval '15'

# Initialize TPM (keep at bottom)
run '~/.tmux/plugins/tpm/tpm'
EOF

        print_info "TPM installed. Press 'Ctrl-a I' in tmux to install plugins"
    else
        print_info "TPM already installed"
    fi
}

# Main execution
main() {
    print_step "Setting up tmux for mobile-friendly persistent sessions..."

    # Create scripts directory if it doesn't exist
    mkdir -p ~/scripts

    create_tmux_config
    create_session_script
    create_autostart
    create_mobile_shortcuts
    create_cheatsheet
    install_tmux_plugins

    # Source the new configuration
    if [ -f ~/.bashrc ]; then
        source ~/.bashrc
    fi

    print_info "✅ Tmux setup complete!"
    echo ""
    echo "🚀 Quick Start:"
    echo "   1. SSH into your server"
    echo "   2. Type 'm' to connect to tmux"
    echo "   3. Sessions persist across disconnects"
    echo ""
    echo "📱 Mobile Usage:"
    echo "   - Use 'm' for quick connect"
    echo "   - Alt+Arrows to navigate panes"
    echo "   - Shift+Arrows to switch windows"
    echo "   - Ctrl-a d to detach (keeps running)"
    echo ""
    echo "📖 View cheatsheet: cat ~/tmux-cheatsheet.md"
}

# Run if executed directly
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main "$@"
fi
EOF

    chmod +x ~/scripts/tmux-setup.sh
    print_info "Tmux setup script created"
}

# Update the setup-user.sh script to include tmux setup
update_user_script() {
    print_info "Updating user setup script to include tmux configuration..."

    cat >> /Users/greg/Documents/GitHub/cece/scripts/setup-user.sh <<'EOF'

# Install and configure tmux
setup_tmux() {
    print_info "Installing and configuring tmux..."

    # Install tmux
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq tmux

    # Copy tmux setup script
    if [ -f /tmp/tmux-setup.sh ]; then
        sudo -u "$USERNAME" bash /tmp/tmux-setup.sh
    fi

    print_info "Tmux configured for persistent sessions"
}

# Add to main execution (before the final success message)
setup_tmux
EOF

    print_info "User setup script updated with tmux configuration"
}

# Main execution
main() {
    print_info "Adding tmux configuration to setup scripts..."

    create_tmux_setup_script
    update_user_script

    print_info "Tmux setup integration complete!"
}

main "$@"