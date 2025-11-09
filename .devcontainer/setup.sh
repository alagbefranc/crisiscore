#!/bin/bash

echo "🚀 Setting up CrisisCore environment..."

# Install Poetry
echo "📦 Installing Poetry..."
curl -sSL https://install.python-poetry.org | python3 -
export PATH="/home/codespace/.local/bin:$PATH"
echo 'export PATH="/home/codespace/.local/bin:$PATH"' >> ~/.bashrc

# Install MongoDB
echo "🗄️  Installing MongoDB..."
sudo apt-get update
sudo apt-get install -y gnupg curl
curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
  sudo gpg -o /usr/share/keyrings/mongodb-server-7.0.gpg --dearmor
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | \
  sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list
sudo apt-get update
sudo apt-get install -y mongodb-org

# Start MongoDB
echo "🔄 Starting MongoDB..."
sudo systemctl start mongod
sudo systemctl enable mongod

# Install Backend Dependencies
echo "🐍 Installing backend dependencies..."
cd /workspaces/$(basename $PWD)/backend
poetry install

# Install Frontend Dependencies
echo "⚛️  Installing frontend dependencies..."
cd /workspaces/$(basename $PWD)/frontend
npm install

# Create .env files if they don't exist
echo "📝 Creating environment files..."
cd /workspaces/$(basename $PWD)
if [ ! -f backend/.env ]; then
  cp backend/.env.example backend/.env 2>/dev/null || echo "MONGODB_URL=mongodb://localhost:27017/crisiscore" > backend/.env
fi
if [ ! -f frontend/.env.local ]; then
  cp frontend/.env.local.example frontend/.env.local 2>/dev/null || echo "NEXT_PUBLIC_API_URL=http://localhost:8000/api/v1" > frontend/.env.local
fi

echo "✅ Setup complete!"
echo ""
echo "🎯 Quick Start Commands:"
echo "  Terminal 1: cd backend && poetry run uvicorn app.main:app --reload"
echo "  Terminal 2: cd frontend && npm run dev"
echo ""
echo "📝 Access URLs:"
echo "  Frontend: http://localhost:3000"
echo "  Backend:  http://localhost:8000"
echo "  API Docs: http://localhost:8000/docs"
