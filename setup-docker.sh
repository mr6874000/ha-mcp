#!/bin/bash

# Exit on error
set -e

echo "=========================================="
echo "   Home Assistant MCP Docker Setup"
echo "=========================================="
echo ""

# Function to prompt for input if not provided
prompt_input() {
    local prompt_msg="$1"
    local var_name="$2"
    local input_val

    read -p "$prompt_msg: " input_val
    while [[ -z "$input_val" ]]; do
        read -p "Value cannot be empty. $prompt_msg: " input_val
    done
    eval "$var_name=\$input_val"
}

# Prompt for Home Assistant URL
prompt_input "Enter your Home Assistant URL (e.g., http://192.168.1.100:8123)" HA_URL

# Prompt for Long-Lived Access Token
prompt_input "Enter your Home Assistant Long-Lived Access Token" HA_TOKEN

IMAGE_NAME="ha-mcp-local"

echo ""
echo "Building Docker image '$IMAGE_NAME'..."
docker build -t "$IMAGE_NAME" .

echo ""
echo "Generating docker-compose.yml..."

# Backup existing docker-compose.yml if it exists and isn't our example
if [ -f "docker-compose.yml" ]; then
    if [ ! -f "docker-compose.yml.bak" ]; then
        echo "Backing up existing docker-compose.yml to docker-compose.yml.bak"
        cp docker-compose.yml docker-compose.yml.bak
    fi
fi

cat <<EOF > docker-compose.yml
services:
  ha-mcp:
    image: $IMAGE_NAME
    container_name: ha-mcp-server
    environment:
      - HOMEASSISTANT_URL=$HA_URL
      - HOMEASSISTANT_TOKEN=$HA_TOKEN
    ports:
      - "8086:8086"
    restart: unless-stopped
    # Use HTTP mode for standalone Docker containers
    command: ha-mcp-web
EOF

echo ""
echo "Done!"
echo "------------------------------------------"
echo "Image built: $IMAGE_NAME"
echo "File generated: docker-compose.yml"
echo ""
echo "To start your Home Assistant MCP server, run:"
echo "  docker compose up -d"
echo ""
echo "Once started, your MCP endpoint will be:"
echo "  http://localhost:8086/mcp"
echo "------------------------------------------"
