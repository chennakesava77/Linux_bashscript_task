# Automating Linux User and Group Management with Bash

## Introduction
Managing users in Linux can become cumbersome when onboarding multiple developers. This script automates user and group creation while ensuring secure password management.

## Project Overview
- **Script Name:** create_users.sh
- **Input File:** `users.txt` (username;groups)
- **Log File:** `/var/log/user_management.log`
- **Password Storage:** `/var/secure/user_passwords.csv`

## Key Features
1. Creates a **personal group** for each user.
2. Assigns users to multiple groups.
3. Generates **random passwords** using OpenSSL.
4. Handles **existing users/groups** gracefully.
5. Logs all actions with timestamps.
6. Stores passwords securely with restricted permissions.

## Implementation Details
1. **Root Privilege Check:** Ensures the script runs with the required permissions.
2. **Input Validation:** Checks for the presence of the input file.
3. **Group Creation:** Personal and additional groups are created if they don’t exist.
4. **User Creation:** Adds user to personal and additional groups.
5. **Password Generation:** Uses `openssl rand -base64 12` to generate strong passwords.
6. **Logging & Security:** All actions are logged, and password storage is restricted to root only.

## Usage
```bash
sudo bash create_users.sh users.txt
