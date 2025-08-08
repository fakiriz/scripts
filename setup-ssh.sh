#!/bin/bash

# Script to setup SSH key and known_hosts for GitHub Actions
# Usage: ./setup-ssh.sh <ssh_private_key> <ssh_host>

set -e

SSH_PRIVATE_KEY=$1
SSH_HOST=$2

if [ -z "$SSH_PRIVATE_KEY" ] || [ -z "$SSH_HOST" ]; then
    echo "Usage: $0 <ssh_private_key> <ssh_host>"
    exit 1
fi

echo "Setting up SSH key and known_hosts..."

# Create SSH directory
mkdir -p ~/.ssh

# Write SSH private key to file
echo "$SSH_PRIVATE_KEY" | tr -d '\r' > ~/.ssh/cert.pem

# Set proper permissions
chmod 600 ~/.ssh/cert.pem

# Start SSH agent
eval "$(ssh-agent -s)"

# Add SSH key to agent
ssh-add ~/.ssh/cert.pem

# Add host to known_hosts
ssh-keyscan -H "$SSH_HOST" >> ~/.ssh/known_hosts

echo "✅ SSH setup completed successfully"
echo "SSH key added to agent"
echo "Host $SSH_HOST added to known_hosts"
