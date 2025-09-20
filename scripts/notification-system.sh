#!/bin/bash

# Cece Legacy Notification System
# Sends progress notifications to mobile device via Pushover/IFTTT/ntfy

set -euo pipefail

# Configuration
NOTIFICATION_SERVICE="${NOTIFICATION_SERVICE:-ntfy}"  # Can be: ntfy, pushover, ifttt, webhook
NTFY_TOPIC="${NTFY_TOPIC:-cece-legacy}"
PUSHOVER_TOKEN="${PUSHOVER_TOKEN:-}"
PUSHOVER_USER="${PUSHOVER_USER:-}"
IFTTT_KEY="${IFTTT_KEY:-}"
WEBHOOK_URL="${WEBHOOK_URL:-}"

# Notification counters
NOTIFICATION_LOG="/var/log/cece-notifications.log"
COUNTER_FILE="/var/log/cece-notification-count"

# Initialize counter if doesn't exist
init_counter() {
    if [ ! -f "$COUNTER_FILE" ]; then
        echo "0" > "$COUNTER_FILE"
    fi
}

# Increment notification counter
increment_counter() {
    local count=$(cat "$COUNTER_FILE")
    ((count++))
    echo "$count" > "$COUNTER_FILE"
    echo "$count"
}

# Send notification via ntfy (free, no setup required)
send_ntfy() {
    local title="$1"
    local message="$2"
    local priority="${3:-default}"
    local tags="${4:-bell}"

    curl -H "Title: $title" \
         -H "Priority: $priority" \
         -H "Tags: $tags" \
         -d "$message" \
         "https://ntfy.sh/$NTFY_TOPIC" 2>/dev/null || true
}

# Send notification via Pushover
send_pushover() {
    local title="$1"
    local message="$2"
    local priority="${3:-0}"

    if [ -n "$PUSHOVER_TOKEN" ] && [ -n "$PUSHOVER_USER" ]; then
        curl -s -X POST "https://api.pushover.net/1/messages.json" \
            -F "token=$PUSHOVER_TOKEN" \
            -F "user=$PUSHOVER_USER" \
            -F "title=$title" \
            -F "message=$message" \
            -F "priority=$priority" \
            -F "sound=cosmic" 2>/dev/null || true
    fi
}

# Send notification via IFTTT
send_ifttt() {
    local title="$1"
    local message="$2"

    if [ -n "$IFTTT_KEY" ]; then
        curl -X POST "https://maker.ifttt.com/trigger/cece_notification/with/key/$IFTTT_KEY" \
            -H "Content-Type: application/json" \
            -d "{\"value1\":\"$title\",\"value2\":\"$message\"}" 2>/dev/null || true
    fi
}

# Send notification via custom webhook
send_webhook() {
    local title="$1"
    local message="$2"

    if [ -n "$WEBHOOK_URL" ]; then
        curl -X POST "$WEBHOOK_URL" \
            -H "Content-Type: application/json" \
            -d "{\"title\":\"$title\",\"message\":\"$message\",\"timestamp\":\"$(date -Iseconds)\"}" 2>/dev/null || true
    fi
}

# Main notification function
notify() {
    local title="$1"
    local message="$2"
    local priority="${3:-default}"
    local tags="${4:-bell}"

    # Add emoji and formatting
    local formatted_title="🌅 $title"
    local count=$(increment_counter)
    local formatted_message="[$count] $message\n⏰ $(date '+%I:%M %p')"

    # Log the notification
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $title: $message" >> "$NOTIFICATION_LOG"

    # Send to configured service
    case "$NOTIFICATION_SERVICE" in
        ntfy)
            send_ntfy "$formatted_title" "$formatted_message" "$priority" "$tags"
            ;;
        pushover)
            send_pushover "$formatted_title" "$formatted_message" "$priority"
            ;;
        ifttt)
            send_ifttt "$formatted_title" "$formatted_message"
            ;;
        webhook)
            send_webhook "$formatted_title" "$formatted_message"
            ;;
        *)
            echo "Unknown notification service: $NOTIFICATION_SERVICE"
            ;;
    esac
}

# Setup function to configure notifications
setup_notifications() {
    echo "🔔 Setting up Cece Legacy Notification System"
    echo ""
    echo "Choose your notification service:"
    echo "1) ntfy.sh (Recommended - Free, no setup)"
    echo "2) Pushover (Requires account and app)"
    echo "3) IFTTT (Requires account)"
    echo "4) Custom Webhook"
    echo ""
    read -p "Select (1-4): " choice

    case $choice in
        1)
            echo "Using ntfy.sh service"
            echo "NOTIFICATION_SERVICE=ntfy" >> ~/.cece-notifications
            echo ""
            echo "📱 To receive notifications on your phone:"
            echo "1. Install ntfy app from App Store/Play Store"
            echo "2. Subscribe to topic: $NTFY_TOPIC"
            echo "3. Or visit: https://ntfy.sh/$NTFY_TOPIC"
            echo ""
            echo "✅ Setup complete! Sending test notification..."
            notify "Cece Legacy" "Notification system configured successfully! 🎉"
            ;;
        2)
            read -p "Enter Pushover App Token: " token
            read -p "Enter Pushover User Key: " user
            echo "NOTIFICATION_SERVICE=pushover" >> ~/.cece-notifications
            echo "PUSHOVER_TOKEN=$token" >> ~/.cece-notifications
            echo "PUSHOVER_USER=$user" >> ~/.cece-notifications
            echo "✅ Pushover configured!"
            notify "Cece Legacy" "Pushover notifications enabled!"
            ;;
        3)
            read -p "Enter IFTTT Webhook Key: " key
            echo "NOTIFICATION_SERVICE=ifttt" >> ~/.cece-notifications
            echo "IFTTT_KEY=$key" >> ~/.cece-notifications
            echo "✅ IFTTT configured!"
            notify "Cece Legacy" "IFTTT notifications enabled!"
            ;;
        4)
            read -p "Enter Webhook URL: " url
            echo "NOTIFICATION_SERVICE=webhook" >> ~/.cece-notifications
            echo "WEBHOOK_URL=$url" >> ~/.cece-notifications
            echo "✅ Webhook configured!"
            notify "Cece Legacy" "Webhook notifications enabled!"
            ;;
    esac
}

# Example notification triggers for common events
notify_build_complete() {
    notify "Build Complete" "✅ Project built successfully" "default" "hammer,check"
}

notify_test_pass() {
    notify "Tests Passed" "🧪 All tests passing" "default" "white_check_mark"
}

notify_deploy_success() {
    notify "Deploy Success" "🚀 Application deployed to production" "high" "rocket"
}

notify_error() {
    local error_msg="$1"
    notify "Error Detected" "⚠️ $error_msg" "high" "warning"
}

notify_milestone() {
    local milestone="$1"
    notify "Milestone Reached" "🎯 $milestone" "default" "tada"
}

# If run directly with arguments
if [ $# -gt 0 ]; then
    case "$1" in
        setup)
            setup_notifications
            ;;
        test)
            notify "Test Notification" "This is a test from Cece Legacy System"
            echo "Test notification sent!"
            ;;
        build)
            notify_build_complete
            ;;
        deploy)
            notify_deploy_success
            ;;
        error)
            notify_error "${2:-Unknown error}"
            ;;
        milestone)
            notify_milestone "${2:-Milestone achieved}"
            ;;
        *)
            notify "$1" "${2:-Notification from Cece}"
            ;;
    esac
else
    echo "Usage: $0 [setup|test|build|deploy|error|milestone|<title> <message>]"
fi

# Initialize counter on script load
init_counter