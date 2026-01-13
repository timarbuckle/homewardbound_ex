#!/bin/bash
# Setup script for Homeward Bound Phoenix app
# Run this after cloning the repository

set -e

echo "🐱 Homeward Bound Phoenix Setup"
echo "================================"
echo ""

# Check Elixir version
echo "📋 Checking Elixir version..."
if ! command -v elixir &> /dev/null; then
    echo "❌ Elixir not found. Please install Elixir 1.18.3 with Erlang/OTP 27"
    exit 1
fi

ELIXIR_VERSION=$(elixir --version | grep "Elixir" | awk '{print $2}')
echo "✅ Found Elixir $ELIXIR_VERSION"

# Check PostgreSQL
echo ""
echo "📋 Checking PostgreSQL..."
if ! command -v psql &> /dev/null; then
    echo "⚠️  PostgreSQL not found in PATH. Make sure it's installed."
else
    echo "✅ PostgreSQL found"
fi

# Check Node.js
echo ""
echo "📋 Checking Node.js..."
if ! command -v node &> /dev/null; then
    echo "❌ Node.js not found. Please install Node.js 18 or higher"
    exit 1
fi

NODE_VERSION=$(node --version)
echo "✅ Found Node.js $NODE_VERSION"

# Install hex and rebar
echo ""
echo "📦 Installing hex and rebar..."
mix local.hex --force
mix local.rebar --force

# Install dependencies
echo ""
echo "📦 Installing Elixir dependencies..."
mix deps.get

# Install Node dependencies
echo ""
echo "📦 Installing Node.js dependencies..."
cd assets
npm install
cd ..

# Setup environment file
echo ""
if [ ! -f .env ]; then
    echo "📝 Creating .env file from template..."
    cp .env.example .env
    echo "⚠️  Please edit .env and configure your database credentials"
else
    echo "✅ .env file already exists"
fi

# Generate secret key
echo ""
echo "🔐 Generating secret key..."
SECRET_KEY=$(mix phx.gen.secret)
echo "Your SECRET_KEY_BASE: $SECRET_KEY"
echo "Add this to your .env file or use for production deployment"

# Database setup
echo ""
read -p "📊 Do you want to create and migrate the database now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Creating database..."
    mix ecto.create
    
    echo "Running migrations..."
    mix ecto.migrate
    
    echo "✅ Database setup complete"
fi

# Compile assets
echo ""
read -p "🎨 Do you want to compile assets now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Compiling assets..."
    mix assets.build
    echo "✅ Assets compiled"
fi

echo ""
echo "✨ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Edit .env and configure your database connection"
echo "2. Update lib/homewardbound/cat_scraper.ex with your shelter's URL"
echo "3. Customize HTML parsing in cat_scraper.ex for your shelter's structure"
echo "4. Run 'mix phx.server' to start the development server"
echo "5. Visit http://localhost:4000"
echo ""
echo "To update cat data manually, run: ./update_cats.sh"
echo "or: mix cats.update"
echo ""
echo "Happy coding! 🚀"
