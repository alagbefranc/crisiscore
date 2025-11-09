# Docker Cloud Development Workflow

## 🎯 Edit Locally → Changes Apply in Cloud Instantly!

This guide shows you how to run Docker containers in the cloud while editing code on your local Windows machine with **instant hot reload**.

---

## Method 1: Volume Mounts (BEST for Development) ⭐

### How It Works
```
┌─────────────────┐       ┌─────────────────┐
│  Your Windows   │       │   Cloud Server  │
│   Local Files   │──────▶│  Docker Volume  │
│                 │ Sync  │                 │
│  Edit & Save    │──────▶│  Hot Reload! ✨ │
└─────────────────┘       └─────────────────┘
```

### Setup on Cloud Server

#### 1. Clone Your Repo
```bash
ssh root@your-droplet-ip
cd /root
git clone https://github.com/yourusername/crisiscore.git
cd crisiscore/strix
```

#### 2. Start Docker with Volume Mounts
```bash
# Use the docker-compose.cloud.yml file
docker-compose -f docker-compose.cloud.yml up -d

# Check status
docker ps
```

#### 3. Sync Local Changes to Cloud

**Option A: VS Code Remote SSH (Easiest)**
```bash
# In VS Code on Windows:
1. Install "Remote - SSH" extension
2. Connect to your-droplet-ip
3. Open /root/crisiscore/strix
4. Edit files normally
5. Changes sync instantly and trigger hot reload! ✨
```

**Option B: rsync (Automatic sync)**
```bash
# From Windows (Git Bash or WSL)
# Install rsync on Windows: https://www.itefix.net/cwrsync

# One-time sync
rsync -avz --progress \
  --exclude 'node_modules' \
  --exclude '.git' \
  --exclude '__pycache__' \
  --exclude '.venv' \
  --exclude '.next' \
  /d/crris/strix/ root@your-droplet-ip:/root/crisiscore/strix/

# Auto-sync on file changes (run this in background)
while true; do
  rsync -avz --progress \
    --exclude 'node_modules' \
    --exclude '.git' \
    /d/crris/strix/ root@your-droplet-ip:/root/crisiscore/strix/
  sleep 2
done
```

**Option C: WinSCP with Auto Upload (Windows GUI)**
```bash
1. Download WinSCP: https://winscp.net/
2. Connect to your-droplet-ip
3. Navigate to /root/crisiscore/strix
4. In Options → Preferences → Transfer:
   - Check "Upload files when saved in editor"
5. Edit files in your local editor
6. Save → Auto uploads → Hot reload! ✨
```

### Your Workflow
```bash
# On Cloud: Docker containers are running with volume mounts
docker-compose -f docker-compose.cloud.yml up -d

# On Windows: Edit files in VS Code
code d:\crris\strix

# Changes sync to cloud:
Local File → rsync/Remote SSH → Cloud Volume → Docker Hot Reload ✨

# See live logs from cloud:
ssh root@your-droplet-ip
docker-compose -f docker-compose.cloud.yml logs -f
```

---

## Method 2: Git Push → Rebuild (For Production)

### How It Works
```
┌─────────────────┐       ┌─────────────────┐
│  Local Windows  │       │   Cloud Server  │
│                 │       │                 │
│  Edit Code      │       │                 │
│  ↓              │       │                 │
│  Git Push       │──────▶│  Git Pull       │
│                 │       │  ↓              │
│                 │       │  Docker Rebuild │
│                 │       │  ↓              │
│                 │       │  Deploy! 🚀     │
└─────────────────┘       └─────────────────┘
```

### Setup

#### 1. Local: Make Changes
```bash
# Edit files on Windows
code d:\crris\strix

# Commit changes
git add .
git commit -m "Updated scanner logic"
git push origin main
```

#### 2. Cloud: Deploy Script
```bash
# Create deploy script on cloud server
ssh root@your-droplet-ip

cat > /root/deploy.sh << 'EOF'
#!/bin/bash
cd /root/crisiscore/strix

echo "📥 Pulling latest code..."
git pull origin main

echo "🏗️  Rebuilding Docker images..."
docker-compose -f docker-compose.cloud.yml build

echo "🔄 Restarting containers..."
docker-compose -f docker-compose.cloud.yml up -d

echo "✅ Deployment complete!"
docker ps
EOF

chmod +x /root/deploy.sh
```

#### 3. Deploy Updates
```bash
# From Windows: Push changes
git push origin main

# From Cloud: Deploy
ssh root@your-droplet-ip
/root/deploy.sh
```

#### 4. Automate with GitHub Actions (Advanced)
```yaml
# .github/workflows/deploy-cloud.yml
name: Deploy to Cloud

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to Server
        uses: appleboy/ssh-action@master
        with:
          host: ${{ secrets.DROPLET_IP }}
          username: root
          key: ${{ secrets.SSH_KEY }}
          script: |
            cd /root/crisiscore/strix
            git pull
            docker-compose -f docker-compose.cloud.yml build
            docker-compose -f docker-compose.cloud.yml up -d
```

---

## Method 3: Docker Registry (Advanced)

### How It Works
```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│  Local Windows  │       │  Docker Hub     │       │   Cloud Server  │
│                 │       │  (Registry)     │       │                 │
│  Build Image    │──────▶│  Push Image     │──────▶│  Pull & Run     │
│                 │       │                 │       │                 │
└─────────────────┘       └─────────────────┘       └─────────────────┘
```

### Setup

#### 1. Create Docker Hub Account
```bash
# Sign up: https://hub.docker.com/
# Create repository: yourusername/crisiscore-backend
```

#### 2. Build and Push Locally (Windows)
```bash
# Login to Docker Hub
docker login

# Build images
cd d:\crris\strix
docker build -t yourusername/crisiscore-backend:latest ./backend
docker build -t yourusername/crisiscore-frontend:latest ./frontend

# Push to registry
docker push yourusername/crisiscore-backend:latest
docker push yourusername/crisiscore-frontend:latest
```

#### 3. Pull and Run on Cloud
```bash
ssh root@your-droplet-ip

# Pull images
docker pull yourusername/crisiscore-backend:latest
docker pull yourusername/crisiscore-frontend:latest

# Run containers
docker run -d \
  --name crisiscore-backend \
  -p 8000:8000 \
  -e MONGODB_URL=mongodb://localhost:27017 \
  yourusername/crisiscore-backend:latest

docker run -d \
  --name crisiscore-frontend \
  -p 3000:3000 \
  -e NEXT_PUBLIC_API_URL=http://your-ip:8000/api/v1 \
  yourusername/crisiscore-frontend:latest
```

#### 4. Update Workflow
```bash
# On Windows: Make changes, rebuild, push
docker build -t yourusername/crisiscore-backend:latest ./backend
docker push yourusername/crisiscore-backend:latest

# On Cloud: Pull and restart
ssh root@your-droplet-ip
docker pull yourusername/crisiscore-backend:latest
docker restart crisiscore-backend
```

---

## Comparison: Development Methods

| Method | Speed | Setup | Best For | Hot Reload |
|--------|-------|-------|----------|------------|
| **Volume Mounts + Remote SSH** | ⚡⚡⚡ | Easy | Daily dev | ✅ Yes |
| **Volume Mounts + rsync** | ⚡⚡⚡ | Medium | Daily dev | ✅ Yes |
| **Git Push + Rebuild** | ⚡ | Easy | Production | ❌ No |
| **Docker Registry** | ⚡⚡ | Hard | Multi-cloud | ❌ No |

---

## Complete Example: Volume Mounts with Hot Reload

### Cloud Server Setup (One Time)
```bash
ssh root@your-droplet-ip

# Install Docker & Docker Compose
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
apt install docker-compose -y

# Clone repo
cd /root
git clone https://github.com/yourusername/crisiscore.git
cd crisiscore/strix

# Create .env files
cp backend/.env.example backend/.env
cp frontend/.env.local.example frontend/.env.local

# Start containers with volume mounts
docker-compose -f docker-compose.cloud.yml up -d

# Check logs
docker-compose -f docker-compose.cloud.yml logs -f
```

### Windows: VS Code Remote SSH
```bash
# 1. Install extension: "Remote - SSH"

# 2. Connect
Ctrl+Shift+P → "Remote-SSH: Connect to Host"
Enter: root@your-droplet-ip

# 3. Open folder
/root/crisiscore/strix

# 4. Edit files
- Changes save to cloud server
- Docker volumes detect changes
- Hot reload triggers automatically! ✨
```

### Test Hot Reload
```bash
# Edit backend/app/main.py:
@app.get("/")
async def root():
    return {"message": "Hello from Cloud! 🎉"}  # Change this

# Save file in VS Code
# Check logs: docker-compose logs -f backend
# You'll see: "Reloading..."
# Visit: http://your-droplet-ip:8000
# Changes are live! ✨
```

---

## Production Deployment (No Volume Mounts)

### docker-compose.prod.yml
```yaml
version: '3.8'

services:
  backend:
    build: ./backend
    container_name: crisiscore-backend
    # No volume mounts - code is baked into image
    ports:
      - "8000:8000"
    environment:
      - MONGODB_URL=mongodb://mongodb:27017/crisiscore
      - ENVIRONMENT=production
    # No --reload flag in production
    command: poetry run uvicorn app.main:app --host 0.0.0.0 --workers 4
    depends_on:
      - mongodb
    restart: always

  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile.prod
    container_name: crisiscore-frontend
    # No volume mounts - built app baked into image
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - NEXT_PUBLIC_API_URL=https://api.yourdomain.com/api/v1
    restart: always

  mongodb:
    image: mongo:7.0
    container_name: crisiscore-mongodb
    volumes:
      - mongodb_data:/data/db
    restart: always

volumes:
  mongodb_data:
```

### Production Dockerfile
```dockerfile
# frontend/Dockerfile.prod
FROM node:20-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:20-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules

EXPOSE 3000
CMD ["npm", "start"]
```

---

## Useful Commands

### Docker Compose
```bash
# Start all services
docker-compose -f docker-compose.cloud.yml up -d

# View logs
docker-compose -f docker-compose.cloud.yml logs -f

# Restart specific service
docker-compose -f docker-compose.cloud.yml restart backend

# Rebuild after code changes
docker-compose -f docker-compose.cloud.yml build
docker-compose -f docker-compose.cloud.yml up -d

# Stop all services
docker-compose -f docker-compose.cloud.yml down

# Stop and remove volumes (clean slate)
docker-compose -f docker-compose.cloud.yml down -v
```

### Individual Containers
```bash
# View running containers
docker ps

# View logs
docker logs -f crisiscore-backend

# Restart container
docker restart crisiscore-backend

# Execute command in container
docker exec -it crisiscore-backend bash

# View container resource usage
docker stats
```

### Debugging
```bash
# Check if code changes are syncing
ssh root@your-droplet-ip
cd /root/crisiscore/strix
ls -la backend/app/  # Should see your latest files

# Check if hot reload is working
docker-compose logs backend | grep -i reload

# Test API
curl http://localhost:8000/
curl http://localhost:8000/api/v1/health
```

---

## Troubleshooting

### Volume Mount Not Working
```bash
# Check mount paths
docker inspect crisiscore-backend | grep -A 10 Mounts

# Verify files are syncing
ssh root@your-droplet-ip
cd /root/crisiscore/strix/backend
ls -la app/  # Should match your local files
```

### Hot Reload Not Triggering
```bash
# Backend: Make sure --reload flag is used
docker-compose logs backend | grep reload

# Frontend: Make sure dev mode is used
docker-compose logs frontend | grep -i "ready\|compiled"

# Restart the service
docker-compose restart backend frontend
```

### Permission Issues
```bash
# Fix file permissions on cloud server
ssh root@your-droplet-ip
cd /root/crisiscore/strix
chown -R root:root .
chmod -R 755 .
```

### rsync Not Syncing
```bash
# Test rsync manually
rsync -avz --progress \
  /d/crris/strix/backend/app/main.py \
  root@your-droplet-ip:/root/crisiscore/strix/backend/app/main.py

# Check SSH connection
ssh root@your-droplet-ip "ls -la /root/crisiscore/strix"
```

---

## Recommended Workflow

### For Active Development
1. ✅ Use **docker-compose.cloud.yml** with volume mounts
2. ✅ Use **VS Code Remote SSH** to edit files
3. ✅ Keep containers running with hot reload enabled
4. ✅ Changes apply instantly!

### For Testing/Staging
1. Use **Git push → rebuild** workflow
2. Test in isolated environment
3. Verify before deploying to production

### For Production
1. Use **docker-compose.prod.yml** (no volume mounts)
2. Code is baked into images
3. Deploy with CI/CD pipeline
4. Zero-downtime deployments

---

## Summary

**✅ YES! You can edit code locally on Windows and see changes instantly in cloud Docker!**

**Best Method:**
- Run Docker in cloud with **volume mounts**
- Edit files using **VS Code Remote SSH**
- Changes sync and **hot reload automatically** ✨

**Production Method:**
- Edit locally → Git push → CI/CD → Rebuild images → Deploy

**You get the best of both worlds:**
- 🐳 Docker's consistency and isolation
- ☁️ Cloud's resources and reliability  
- 💻 Local's familiar development environment
- ⚡ Hot reload's instant feedback
