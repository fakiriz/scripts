#!/bin/bash

# Script to delete Docker Hub repository with proper authentication
# Usage: ./delete-docker-repo.sh <username> <password> <repository>

set -e

DOCKER_USERNAME=$1
DOCKER_PASSWORD=$2
DOCKER_REPOSITORY=$3

if [ -z "$DOCKER_USERNAME" ] || [ -z "$DOCKER_PASSWORD" ] || [ -z "$DOCKER_REPOSITORY" ]; then
    echo "Usage: $0 <username> <password> <repository>"
    exit 1
fi

echo "Getting Docker Hub bearer token..."

# Get Docker Hub bearer token
TOKEN_RESPONSE=$(curl -s -X POST \
  -H "Content-Type: application/json" \
  -d "{\"username\": \"$DOCKER_USERNAME\", \"password\": \"$DOCKER_PASSWORD\"}" \
  "https://hub.docker.com/v2/users/login")

if [ $? -eq 0 ]; then
    TOKEN=$(echo $TOKEN_RESPONSE | jq -r '.token')
    if [ "$TOKEN" != "null" ] && [ "$TOKEN" != "" ]; then
        echo "Bearer token obtained successfully"
        
        # Delete repository using bearer token
        echo "Deleting repository $DOCKER_USERNAME/$DOCKER_REPOSITORY..."
        DELETE_RESPONSE=$(curl -s -w "%{http_code}" -X DELETE \
          -H "Authorization: Bearer $TOKEN" \
          "https://hub.docker.com/v2/repositories/$DOCKER_USERNAME/$DOCKER_REPOSITORY/")
        
        HTTP_CODE="${DELETE_RESPONSE: -3}"
        if [ "$HTTP_CODE" = "202" ]; then
            echo "✅ Docker repository $DOCKER_USERNAME/$DOCKER_REPOSITORY has been deleted from Docker Hub"
        else
            echo "❌ Failed to delete repository. HTTP code: $HTTP_CODE"
            echo "Response: ${DELETE_RESPONSE%???}"
            exit 1
        fi
    else
        echo "❌ Failed to get bearer token from response: $TOKEN_RESPONSE"
        exit 1
    fi
else
    echo "❌ Failed to get bearer token from Docker Hub"
    exit 1
fi
