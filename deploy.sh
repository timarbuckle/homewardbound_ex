#!/bin/bash
# Deployment script for Homeward Bound Phoenix app

set -e

echo "🚀 Starting deployment..."

# Pull latest changes
echo "📥 Pulling latest changes..."
git pull origin main

# Install/update dependencies
echo "📦 Installing dependencies..."
mix deps.get --only prod
cd assets && npm install && cd ..

# Compile assets
echo "🎨 Compiling assets..."
mix assets.deploy

# Run migrations
echo "🗄️  Running database migrations..."
MIX_ENV=prod mix ecto.migrate

# Restart the application
echo "♻️  Restarting application..."
if systemctl is-active --quiet homewardbound; then
    sudo systemctl restart homewardbound
    echo "✅ Application restarted via systemd"
else
    echo "⚠️  systemd service not found. Please restart manually."
fi

echo "✨ Deployment complete!"
