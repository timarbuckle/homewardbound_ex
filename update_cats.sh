#!/bin/bash
# Manual cat data update script
# Equivalent to running `python manage.py update_cats` in Django

cd "$(dirname "$0")"

echo "🐱 Starting cat data update..."
mix cats.update

if [ $? -eq 0 ]; then
    echo "✅ Cat data update completed successfully!"
else
    echo "❌ Cat data update failed!"
    exit 1
fi
