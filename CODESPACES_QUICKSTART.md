# 🚀 GitHub Codespaces Quick Start

## What is GitHub Codespaces?
- 🆓 **FREE** cloud development environment
- 💻 Full VS Code in your browser
- 🐳 Docker pre-installed and working
- ⚡ 32 GB storage, 4 GB RAM, 2 CPU cores
- 🎁 120 core-hours free per month

---

## 📋 Setup Steps (5 minutes)

### 1️⃣ Push Your Code to GitHub

```bash
# If you haven't already:
cd d:\crris\strix
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/crisiscore.git
git push -u origin main
```

### 2️⃣ Create Codespace

1. Go to your GitHub repo: `https://github.com/YOUR_USERNAME/crisiscore`
2. Click the green **"Code"** button
3. Click **"Codespaces"** tab
4. Click **"Create codespace on main"**
5. Wait 2-3 minutes for setup (automatic!)

### 3️⃣ Start Services

Once Codespace opens, you'll see VS Code in your browser!

**Open 2 terminals** (Terminal → New Terminal):

#### Terminal 1: Backend
```bash
cd backend
poetry run uvicorn app.main:app --reload --host 0.0.0.0
```

#### Terminal 2: Frontend
```bash
cd frontend
npm run dev
```

### 4️⃣ Access Your App

Codespaces will automatically forward ports. Click the "Ports" tab at the bottom:
- **Frontend**: Port 3000 → Click "Open in Browser"
- **Backend API**: Port 8000 → Click "Open in Browser"
- **API Docs**: Port 8000 → Add `/docs` to URL

---

## 🎯 What Happens Automatically?

When you create the Codespace, our setup script automatically:
- ✅ Installs Docker
- ✅ Installs Python 3.12 + Poetry
- ✅ Installs Node.js 20 + npm
- ✅ Installs MongoDB
- ✅ Starts MongoDB
- ✅ Installs all Python dependencies
- ✅ Installs all Node.js dependencies
- ✅ Creates .env files

**You don't have to do anything!** Just wait for setup to complete.

---

## 🔧 Common Commands

### Check Services
```bash
# Check if MongoDB is running
sudo systemctl status mongod

# Check Docker
docker ps

# Check Poetry
poetry --version

# Check Node.js
node --version
```

### Restart Services
```bash
# Restart MongoDB
sudo systemctl restart mongod

# Restart Backend (in terminal)
Ctrl+C, then run: poetry run uvicorn app.main:app --reload --host 0.0.0.0

# Restart Frontend (in terminal)
Ctrl+C, then run: npm run dev
```

### View Logs
```bash
# Backend logs (in running terminal)
# Frontend logs (in running terminal)

# MongoDB logs
sudo tail -f /var/log/mongodb/mongod.log
```

---

## 🎨 Development Workflow

### Edit Code
1. Edit files in VS Code (in browser)
2. Save (Ctrl+S)
3. Hot reload triggers automatically! ✨
4. See changes instantly

### Git Workflow
```bash
# Make changes
git add .
git commit -m "Updated feature"
git push

# Your changes are saved to GitHub!
```

### Run Scanner
```bash
# Terminal 3: Test scanner
cd /workspaces/crisiscore/strix
poetry run crisiscore -n --target www.example.com --run-name test_scan
```

---

## 📊 Port Forwarding (Automatic)

When you run services, Codespaces automatically detects and forwards ports:

| Service | Port | Visibility | Access |
|---------|------|------------|--------|
| Frontend | 3000 | Public | Click "Open in Browser" |
| Backend | 8000 | Public | Click "Open in Browser" |
| MongoDB | 27017 | Private | localhost only |

You can change visibility in the Ports tab (right-click → Port Visibility)

---

## 🔐 Environment Variables

### Backend .env
```bash
# Location: /workspaces/crisiscore/backend/.env
MONGODB_URL=mongodb://localhost:27017/crisiscore
JWT_SECRET=your-secret-key-change-this
OPENAI_API_KEY=your-openai-key-here
ANTHROPIC_API_KEY=your-anthropic-key-here
```

### Frontend .env.local
```bash
# Location: /workspaces/crisiscore/frontend/.env.local
NEXT_PUBLIC_API_URL=http://localhost:8000/api/v1
```

Edit these files in VS Code after Codespace starts.

---

## 🐛 Troubleshooting

### MongoDB Won't Start
```bash
sudo systemctl restart mongod
sudo systemctl status mongod
```

### Poetry Not Found
```bash
export PATH="/home/codespace/.local/bin:$PATH"
source ~/.bashrc
```

### Port Already in Use
```bash
# Kill process on port 8000
sudo lsof -ti:8000 | xargs kill -9

# Kill process on port 3000
sudo lsof -ti:3000 | xargs kill -9
```

### Dependencies Not Installed
```bash
# Backend
cd backend
poetry install

# Frontend
cd frontend
npm install
```

### Codespace Stopped
```bash
# Go to: https://github.com/codespaces
# Click "Open" on your codespace
# It resumes where you left off!
```

---

## 💰 Free Tier Limits

**What You Get FREE:**
- 120 core-hours/month
- 15 GB storage
- 2-core machine

**What This Means:**
- 60 hours/month on 2-core machine
- ~2 hours/day of development
- Perfect for part-time development!

**If You Need More:**
- Upgrade to Pro: $4/month for 180 core-hours
- Or use prebuilds to reduce startup time

---

## 🎯 Tips & Tricks

### 1. Stop When Not Using
```bash
# Stop your Codespace when done to save hours
# It auto-saves your work!
# Resume anytime by clicking "Open" on GitHub
```

### 2. Use Prebuilds (Advanced)
```bash
# In repo settings → Codespaces → Set up prebuild
# This pre-installs dependencies
# Codespace starts in 10 seconds instead of 3 minutes!
```

### 3. Access from Local VS Code
```bash
# Install "GitHub Codespaces" extension in desktop VS Code
# Connect to your Codespace
# Get full desktop VS Code experience!
```

### 4. Multiple Terminals
```bash
# Terminal → New Terminal (Ctrl+Shift+`)
# Run backend, frontend, and scanner simultaneously
```

### 5. Share Your Codespace
```bash
# Right-click port → Port Visibility → Public
# Share the URL with team members
# They can view your running app!
```

---

## 🚀 Next Steps

Once your Codespace is running:

1. **Test the scanner:**
   ```bash
   cd /workspaces/crisiscore/strix
   poetry run crisiscore -n --target www.example.com --run-name test
   ```

2. **Create your first scan from UI:**
   - Open Frontend (port 3000)
   - Register/Login
   - Go to "Create New Scan"
   - Enter target: www.example.com
   - Click "Start Scan"
   - Watch live progress!

3. **Check API docs:**
   - Open Backend (port 8000)
   - Add `/docs` to URL
   - See all API endpoints

4. **Edit and develop:**
   - Edit any file in VS Code
   - Changes apply instantly with hot reload
   - Commit and push when ready

---

## 📚 Additional Resources

- **GitHub Codespaces Docs**: https://docs.github.com/en/codespaces
- **VS Code in Browser**: Full-featured editor
- **Docker in Codespaces**: https://docs.github.com/en/codespaces/developing-in-codespaces/using-github-codespaces-with-docker
- **Port Forwarding**: https://docs.github.com/en/codespaces/developing-in-codespaces/forwarding-ports-in-your-codespace

---

## 🎉 You're All Set!

Your CrisisCore scanner is now running in the cloud with:
- ✅ No Windows Docker issues
- ✅ No local resource usage
- ✅ Accessible from anywhere
- ✅ Professional development environment
- ✅ FREE for 120 hours/month

**Happy scanning!** 🔒🛡️
