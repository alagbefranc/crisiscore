# Cloud Development Workflow for CrisisCore

## Method 1: VS Code Remote SSH (RECOMMENDED) ⭐

### Initial Setup (One Time)

#### 1. Install VS Code Extension
```bash
# In VS Code:
1. Press Ctrl+Shift+P
2. Type "Extensions: Install Extensions"
3. Search for "Remote - SSH"
4. Install it
```

#### 2. Configure SSH Connection
```bash
# In VS Code:
1. Press Ctrl+Shift+P
2. Type "Remote-SSH: Open SSH Configuration File"
3. Choose your config file (usually ~/.ssh/config)

# Add this:
Host crisiscore-cloud
    HostName your-droplet-ip
    User root
    IdentityFile ~/.ssh/your-key  # If using SSH key
```

#### 3. Connect to Cloud Server
```bash
# In VS Code:
1. Press Ctrl+Shift+P
2. Type "Remote-SSH: Connect to Host"
3. Select "crisiscore-cloud"
4. Wait for connection...
5. Open folder: /root/crisiscore
```

### Daily Development

#### Edit Code Directly
```bash
# Now you can:
✅ Edit files like they're on your local machine
✅ Use terminal (Ctrl+`) - it runs on cloud server
✅ Debug in cloud environment
✅ See changes immediately with hot reload
✅ Git commit/push from cloud
```

#### Example Session
```bash
# Terminal 1: Backend (auto-reload enabled)
cd /root/crisiscore/strix/backend
poetry run uvicorn app.main:app --reload --host 0.0.0.0

# Terminal 2: Frontend (hot reload enabled)
cd /root/crisiscore/strix/frontend
npm run dev

# Terminal 3: Your working terminal
cd /root/crisiscore
# Edit files in VS Code editor
# Changes apply immediately! ✨
```

---

## Method 2: GitHub Codespaces (Cloud IDE)

### Setup
```bash
1. Go to your GitHub repo
2. Click "Code" → "Codespaces" → "Create codespace"
3. Wait for environment to load
4. You now have VS Code + Docker + Everything in the cloud!
```

### Develop
```bash
# Everything is already set up:
- Docker: ✅ Running
- Python: ✅ Installed
- Node.js: ✅ Installed
- Git: ✅ Configured

# Just run your services:
cd backend && poetry run uvicorn app.main:app --reload
cd frontend && npm run dev

# Edit in the browser VS Code
# Changes auto-save and reload ✨
```

### Sync with Main Repo
```bash
# Changes auto-commit to Codespaces branch
git add .
git commit -m "Updated scanner"
git push origin main  # Push to main when ready
```

---

## Method 3: Local Dev → Cloud Deploy

### For Production Deployments

#### Option A: Git Push + Auto Deploy
```bash
# 1. Make changes locally
# Edit files in VS Code on Windows

# 2. Commit and push
git add .
git commit -m "Fixed bug"
git push origin main

# 3. SSH to cloud and update
ssh crisiscore-cloud
cd /root/crisiscore
git pull
pm2 restart all
```

#### Option B: CI/CD Pipeline (Advanced)
```yaml
# .github/workflows/deploy.yml
name: Deploy to Cloud

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Deploy to Server
        uses: appleboy/ssh-action@master
        with:
          host: ${{ secrets.DROPLET_IP }}
          username: root
          key: ${{ secrets.SSH_KEY }}
          script: |
            cd /root/crisiscore
            git pull
            cd backend && poetry install
            cd ../frontend && npm install
            pm2 restart all
```

Now every `git push` auto-deploys! 🚀

---

## Method 4: Live Sync Tools

### Using `rsync` for Continuous Sync

#### One-Time Sync
```bash
# From Windows (use Git Bash or WSL)
rsync -avz --progress \
  --exclude 'node_modules' \
  --exclude '.git' \
  --exclude '__pycache__' \
  --exclude '.next' \
  /d/crris/strix/ root@your-droplet-ip:/root/crisiscore/
```

#### Watch for Changes (Auto Sync)
```bash
# Install: npm install -g nodemon
# Create sync script:
cat > sync.sh << 'EOF'
#!/bin/bash
while true; do
  rsync -avz --progress \
    --exclude 'node_modules' \
    --exclude '.git' \
    /d/crris/strix/ root@your-droplet-ip:/root/crisiscore/
  sleep 5
done
EOF

chmod +x sync.sh
./sync.sh
```

### Using WinSCP (GUI for Windows)
```bash
1. Download WinSCP: https://winscp.net/
2. Connect to your droplet
3. Enable "Automatic upload" in options
4. Edit files in your local editor
5. Changes upload automatically! ✨
```

---

## Development Best Practices

### 1. Use Environment-Specific Configs

#### Backend: Multiple .env files
```bash
# Local Windows
backend/.env.local

# Cloud Dev
backend/.env.dev

# Cloud Production
backend/.env.prod
```

#### Load based on environment
```python
# backend/app/config.py
import os

ENV = os.getenv("APP_ENV", "local")
load_dotenv(f".env.{ENV}")
```

### 2. Hot Reload Configuration

#### Backend (FastAPI)
```bash
# Development
uvicorn app.main:app --reload --host 0.0.0.0

# Production
uvicorn app.main:app --workers 4 --host 0.0.0.0
```

#### Frontend (Next.js)
```bash
# Development (hot reload)
npm run dev

# Production
npm run build && npm start
```

### 3. Use PM2 for Process Management

#### Development Mode (with auto-restart)
```bash
pm2 start ecosystem.config.js --env development
```

#### Create ecosystem.config.js
```javascript
module.exports = {
  apps: [{
    name: 'backend',
    cwd: '/root/crisiscore/strix/backend',
    script: 'poetry',
    args: 'run uvicorn app.main:app --reload --host 0.0.0.0',
    watch: ['app'],  // Auto-restart on file changes
    ignore_watch: ['node_modules', 'logs', '__pycache__'],
    env: {
      APP_ENV: 'development'
    }
  }, {
    name: 'frontend',
    cwd: '/root/crisiscore/strix/frontend',
    script: 'npm',
    args: 'run dev',
    watch: ['app', 'components'],
    ignore_watch: ['node_modules', '.next'],
    env: {
      NODE_ENV: 'development'
    }
  }]
}
```

---

## Quick Reference

### Connect to Cloud
```bash
# VS Code Remote SSH
Ctrl+Shift+P → "Remote-SSH: Connect to Host"

# Or terminal
ssh root@your-droplet-ip
```

### See Logs
```bash
# PM2 logs
pm2 logs backend --lines 50

# Direct logs
cd /root/crisiscore/strix/backend
poetry run uvicorn app.main:app --reload
```

### Restart Services
```bash
# Restart all
pm2 restart all

# Restart specific
pm2 restart backend
pm2 restart frontend

# Reload (graceful)
pm2 reload all
```

### Check Status
```bash
pm2 status
pm2 monit  # Real-time monitoring
docker ps
htop  # System resources
```

### Update Code
```bash
# Git pull
cd /root/crisiscore
git pull

# Reinstall dependencies if needed
cd backend && poetry install
cd frontend && npm install

# Restart
pm2 restart all
```

---

## Troubleshooting

### Hot Reload Not Working

#### Backend
```bash
# Make sure --reload flag is used
poetry run uvicorn app.main:app --reload --host 0.0.0.0

# Check PM2 watch is enabled
pm2 show backend | grep watch
```

#### Frontend
```bash
# Make sure in dev mode
npm run dev  # Not npm start

# Check .next folder permissions
chmod -R 755 .next
```

### Changes Not Appearing

#### Check File Ownership
```bash
# Files should be owned by correct user
chown -R root:root /root/crisiscore

# Check permissions
ls -la
```

#### Clear Cache
```bash
# Backend (Python)
find . -type d -name __pycache__ -exec rm -rf {} +

# Frontend (Next.js)
rm -rf .next
npm run dev
```

### VS Code Remote Connection Issues

#### SSH Key Permissions
```bash
# On Windows (Git Bash)
chmod 600 ~/.ssh/your-key
```

#### Add to SSH Agent
```bash
eval $(ssh-agent)
ssh-add ~/.ssh/your-key
```

---

## Comparison: Development Methods

| Method | Speed | Ease | Best For |
|--------|-------|------|----------|
| **VS Code Remote SSH** | ⚡⚡⚡ | ⭐⭐⭐ | Daily dev |
| **GitHub Codespaces** | ⚡⚡⚡ | ⭐⭐⭐ | Testing |
| **Git Push/Pull** | ⚡ | ⭐⭐ | Production |
| **Live Sync (rsync)** | ⚡⚡ | ⭐ | Large changes |
| **CI/CD Pipeline** | ⚡ | ⭐⭐⭐ | Production |

---

## Recommended Setup

### For Active Development
1. **Use VS Code Remote SSH** ⭐
2. Enable hot reload on both services
3. Keep services running with PM2
4. Edit files directly in cloud
5. Git commit when done

### For Production Deployment
1. **Use Git + CI/CD**
2. Make changes locally
3. Test thoroughly
4. Push to main branch
5. Auto-deploy to cloud

### Best of Both Worlds
1. **Development**: VS Code Remote SSH on cloud dev server
2. **Production**: Separate server with CI/CD
3. Changes in dev → test → push → auto-deploy to prod
