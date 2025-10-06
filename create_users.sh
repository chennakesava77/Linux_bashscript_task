#!/bin/bash

# --------------------------------------------
# Script: create_users.sh
# Purpose: Automates user and group creation in Linux
# Usage: sudo bash create_users.sh <input_file>
# --------------------------------------------

# Check for root privileges
if [[ $EUID -ne 0 ]]; then
  echo "This script must be run as root."
  exit 1
fi

# Check if input file is provided
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <user_file>"
  exit 1
fi

USER_FILE="$1"
LOG_FILE="/var/log/user_management.log"
PASS_FILE="/var/secure/user_passwords.csv"

# Create secure directory for password file
mkdir -p /var/secure
touch "$PASS_FILE"
chmod 600 "$PASS_FILE"

# Logging function
log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') : $1" | tee -a "$LOG_FILE"
}

# Read the input file line by line
while IFS=";" read -r username groups_raw; do
  # Trim whitespace
  username=$(echo "$username" | xargs)
  groups_raw=$(echo "$groups_raw" | xargs)

  # Skip empty lines
  [[ -z "$username" ]] && continue

  # Create personal group
  if ! getent group "$username" >/dev/null; then
    groupadd "$username"
    log "Created personal group: $username"
  else
    log "Group $username already exists"
  fi

  # Create additional groups if they do not exist
  IFS=',' read -ra groups <<< "$groups_raw"
  for grp in "${groups[@]}"; do
    grp=$(echo "$grp" | xargs)
    if [[ -n "$grp" ]] && ! getent group "$grp" >/dev/null; then
      groupadd "$grp"
      log "Created group: $grp"
    fi
  done

  # Generate random password
  password=$(openssl rand -base64 12)

  # Check if user already exists
  if id "$username" &>/dev/null; then
    log "User $username already exists"
  else
    # Create user with personal group and additional groups
    useradd -m -g "$username" -G "$(IFS=','; echo "${groups[*]}")" "$username"
    echo "$username:$password" | chpasswd
    log "User $username created with groups: $username, ${groups[*]}"
    echo "$username,$password" >> "$PASS_FILE"
  fi

done < "$USER_FILE"

log "User creation process completed."
