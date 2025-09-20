#!/bin/bash

# Cece Legacy Monitor
# Automated system that monitors activity and sends notifications
# Perfect for getting badge updates while at brunch!

set -euo pipefail

# Source notification system
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/notification-system.sh" 2>/dev/null || true

# Configuration
MONITOR_INTERVAL=300  # 5 minutes
ACTIVITY_LOG="/var/log/cece-activity.log"
STATS_FILE="/var/log/cece-stats.json"

# Activity patterns to monitor
declare -A ACTIVITIES=(
    ["git_commits"]="git log --oneline -1 2>/dev/null"
    ["docker_containers"]="docker ps --format 'table {{.Names}}\t{{.Status}}' 2>/dev/null"
    ["system_load"]="uptime"
    ["disk_usage"]="df -h / | tail -1"
    ["memory_usage"]="free -h | grep Mem"
    ["active_users"]="who"
    ["running_services"]="systemctl list-units --state=running --no-pager | grep -c '.service'"
    ["nginx_requests"]="tail -1 /var/log/nginx/access.log 2>/dev/null || echo 'No nginx'"
)

# Motivational messages for notifications
MOTIVATIONAL_MESSAGES=(
    "🚀 Your legacy is growing stronger!"
    "✨ Amazing progress happening in the cloud!"
    "🌟 Building something incredible!"
    "💪 Systems running at peak performance!"
    "🎯 Another milestone achieved!"
    "🔥 On fire with productivity!"
    "⚡ Lightning-fast progress!"
    "🏆 Winning at automation!"
    "🎨 Creating digital art!"
    "🌅 Your sunset server shines bright!"
)

# Get random motivational message
get_motivation() {
    local index=$((RANDOM % ${#MOTIVATIONAL_MESSAGES[@]}))
    echo "${MOTIVATIONAL_MESSAGES[$index]}"
}

# Monitor git activity
monitor_git() {
    local last_commit_file="/tmp/last_commit"
    local current_commit=$(git log --oneline -1 2>/dev/null | cut -d' ' -f1)

    if [ -f "$last_commit_file" ]; then
        local last_commit=$(cat "$last_commit_file")
        if [ "$current_commit" != "$last_commit" ]; then
            local commit_msg=$(git log --oneline -1 --pretty=format:"%s")
            notify "New Commit" "📝 $commit_msg" "default" "git"
            echo "$current_commit" > "$last_commit_file"
        fi
    else
        echo "$current_commit" > "$last_commit_file"
    fi
}

# Monitor Docker containers
monitor_docker() {
    if command -v docker &> /dev/null; then
        local container_count=$(docker ps -q 2>/dev/null | wc -l)
        local last_count_file="/tmp/docker_count"

        if [ -f "$last_count_file" ]; then
            local last_count=$(cat "$last_count_file")
            if [ "$container_count" -gt "$last_count" ]; then
                notify "Container Started" "🐳 New container launched! Total: $container_count" "default" "whale"
            elif [ "$container_count" -lt "$last_count" ]; then
                notify "Container Stopped" "📦 Container stopped. Active: $container_count" "low" "package"
            fi
        fi
        echo "$container_count" > "$last_count_file"
    fi
}

# Monitor system resources
monitor_resources() {
    local cpu_load=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
    local memory_usage=$(free | grep Mem | awk '{printf "%.1f", $3/$2 * 100}')
    local disk_usage=$(df -h / | tail -1 | awk '{print $5}' | sed 's/%//')

    # Alert on high resource usage
    if (( $(echo "$cpu_load > 2.0" | bc -l) )); then
        notify "High CPU Load" "⚠️ CPU load: $cpu_load" "high" "warning"
    fi

    if (( $(echo "$memory_usage > 80" | bc -l) )); then
        notify "High Memory Usage" "💾 Memory: ${memory_usage}% used" "high" "ram"
    fi

    if [ "$disk_usage" -gt 80 ]; then
        notify "Low Disk Space" "💿 Disk: ${disk_usage}% used" "high" "cd"
    fi
}

# Monitor for new files or projects
monitor_files() {
    local project_dir="$HOME/projects"
    local file_count_file="/tmp/project_files"

    if [ -d "$project_dir" ]; then
        local current_count=$(find "$project_dir" -type f 2>/dev/null | wc -l)

        if [ -f "$file_count_file" ]; then
            local last_count=$(cat "$file_count_file")
            if [ "$current_count" -gt "$last_count" ]; then
                local new_files=$((current_count - last_count))
                notify "New Files Created" "📁 $new_files new files in projects!" "default" "folder"
            fi
        fi
        echo "$current_count" > "$file_count_file"
    fi
}

# Send hourly summary
send_summary() {
    local hour=$(date +%H)
    local last_summary_file="/tmp/last_summary_hour"

    if [ -f "$last_summary_file" ]; then
        local last_hour=$(cat "$last_summary_file")
        if [ "$hour" != "$last_hour" ]; then
            send_hourly_summary
            echo "$hour" > "$last_summary_file"
        fi
    else
        echo "$hour" > "$last_summary_file"
    fi
}

send_hourly_summary() {
    local containers=$(docker ps -q 2>/dev/null | wc -l)
    local load=$(uptime | awk -F'load average:' '{print $2}')
    local memory=$(free -h | grep Mem | awk '{print $3 "/" $2}')
    local motivation=$(get_motivation)

    local summary="📊 Hourly Update
Containers: $containers active
Load: $load
Memory: $memory
$motivation"

    notify "Legacy Status" "$summary" "default" "chart_with_upwards_trend"
}

# Monitor builds and deployments
monitor_builds() {
    # Check for common build output files
    local build_markers=(
        "dist/"
        "build/"
        ".next/"
        "out/"
        "public/"
    )

    for marker in "${build_markers[@]}"; do
        if [ -d "$marker" ]; then
            local modified=$(find "$marker" -type f -mmin -5 2>/dev/null | wc -l)
            if [ "$modified" -gt 0 ]; then
                notify "Build Activity" "🔨 Build updated: $modified files changed" "default" "hammer"
                break
            fi
        fi
    done
}

# Monitor network connections
monitor_network() {
    local connections=$(netstat -an 2>/dev/null | grep ESTABLISHED | wc -l)
    local last_conn_file="/tmp/network_connections"

    if [ -f "$last_conn_file" ]; then
        local last_connections=$(cat "$last_conn_file")
        if [ "$connections" -gt $((last_connections + 5)) ]; then
            notify "Network Spike" "🌐 Active connections: $connections" "default" "globe_with_meridians"
        fi
    fi
    echo "$connections" > "$last_conn_file"
}

# Special weekend brunch mode
brunch_mode() {
    local day=$(date +%u)
    local hour=$(date +%H)

    # Weekend (6=Saturday, 7=Sunday) and brunch time (10am-2pm)
    if [ "$day" -ge 6 ] && [ "$hour" -ge 10 ] && [ "$hour" -le 14 ]; then
        local motivation=$(get_motivation)
        notify "Brunch Mode Active" "🥐☕ Enjoy your brunch!\n$motivation" "low" "croissant,coffee"
        return 0
    fi
    return 1
}

# Main monitoring loop
main_loop() {
    print_info "🌅 Cece Legacy Monitor Started"
    print_info "📱 Notifications will appear on your mobile device"

    # Send startup notification
    notify "Legacy Monitor" "🚀 System monitor started - building your legacy!" "default" "rocket"

    while true; do
        # Check if brunch mode
        if brunch_mode; then
            # Less frequent updates during brunch
            sleep 600  # 10 minutes
        fi

        # Run all monitors
        monitor_git
        monitor_docker
        monitor_resources
        monitor_files
        monitor_builds
        monitor_network

        # Send hourly summary
        send_summary

        # Log activity
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Monitor cycle complete" >> "$ACTIVITY_LOG"

        # Wait for next cycle
        sleep "$MONITOR_INTERVAL"
    done
}

# Daemon mode
run_as_daemon() {
    print_info "Starting Legacy Monitor as daemon..."

    # Create systemd service
    cat > /tmp/cece-monitor.service <<EOF
[Unit]
Description=Cece Legacy Monitor
After=network.target

[Service]
Type=simple
User=cece
WorkingDirectory=/home/cece
ExecStart=/home/cece/scripts/legacy-monitor.sh loop
Restart=always
RestartSec=10
StandardOutput=append:/var/log/cece-monitor.log
StandardError=append:/var/log/cece-monitor.log

[Install]
WantedBy=multi-user.target
EOF

    sudo mv /tmp/cece-monitor.service /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable cece-monitor
    sudo systemctl start cece-monitor

    print_info "✅ Legacy Monitor daemon installed and started"
    print_info "View logs: journalctl -u cece-monitor -f"
}

# Color output helpers
print_info() { echo -e "\033[38;5;214m[INFO]\033[0m $1"; }
print_success() { echo -e "\033[38;5;209m[SUCCESS]\033[0m $1"; }

# Command line interface
case "${1:-}" in
    setup)
        # Setup notification system first
        "$SCRIPT_DIR/notification-system.sh" setup
        print_success "✅ Notification system configured"
        ;;
    start|loop)
        main_loop
        ;;
    daemon)
        run_as_daemon
        ;;
    test)
        print_info "Sending test notification..."
        notify "Legacy Test" "$(get_motivation)" "default" "bell"
        print_success "Test notification sent!"
        ;;
    summary)
        send_hourly_summary
        ;;
    *)
        echo "🌅 Cece Legacy Monitor"
        echo ""
        echo "Usage: $0 [setup|start|daemon|test|summary]"
        echo ""
        echo "Commands:"
        echo "  setup   - Configure notification system"
        echo "  start   - Run monitor in foreground"
        echo "  daemon  - Install and run as system service"
        echo "  test    - Send test notification"
        echo "  summary - Send hourly summary now"
        echo ""
        echo "Your legacy awaits! 🚀"
        ;;
esac