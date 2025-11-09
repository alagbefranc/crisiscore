# CrisisCore Cloud Deployment Guide

## Option 1: DigitalOcean Droplet (Recommended)

### Step 1: Create Droplet
1. Go to: https://cloud.digitalocean.com/droplets/new
2. Choose image: **"Docker on Ubuntu 22.04"**
3. Choose plan: **Basic ($12/month)** - 2GB RAM, 2 vCPUs
4. Choose region: Closest to you
5. Add SSH key (or use password)
6. Click "Create Droplet"

### Step 2: Connect via SSH
```bash
ssh root@your-droplet-ip
```

### Step 3: Clone Your Repo
```bash
cd /root
git clone https://github.com/yourusername/crisiscore.git
cd crisiscore
```

### Step 4: Install Dependencies
```bash
# Install Python
apt update
apt install python3.12 python3-pip python3.12-venv -y

# Install Poetry
curl -sSL https://install.python-poetry.org | python3 -

# Install MongoDB
wget -qO - https://www.mongodb.org/static/pgp/server-7.0.asc | apt-key add -
echo "deb [ arch=amd64,arm64 ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-7.0.list
apt update
apt install mongodb-org -y
systemctl start mongod
systemctl enable mongod

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install nodejs -y
```

### Step 5: Setup Environment
```bash
# Backend
cd /root/crisiscore/strix/backend
poetry install
cp .env.example .env
# Edit .env with your API keys

# Frontend
cd /root/crisiscore/strix/frontend
npm install
cp .env.local.example .env.local
```

### Step 6: Run with PM2 (Process Manager)
```bash
# Install PM2
npm install -g pm2

# Start Backend
cd /root/crisiscore/strix/backend
pm2 start "poetry run uvicorn app.main:app --host 0.0.0.0 --port 8000" --name crisiscore-backend

# Start Frontend
cd /root/crisiscore/strix/frontend
pm2 start "npm run start" --name crisiscore-frontend

# Save PM2 config
pm2 save
pm2 startup
```

### Step 7: Setup Nginx (Reverse Proxy)
```bash
# Install Nginx
apt install nginx -y

# Create Nginx config
cat > /etc/nginx/sites-available/crisiscore << 'EOF'
server {
    listen 80;
    server_name your-domain.com;

    # Frontend
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }

    # Backend API
    location /api/ {
        proxy_pass http://localhost:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF

# Enable site
ln -s /etc/nginx/sites-available/crisiscore /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
```

### Step 8: Setup Firewall
```bash
# Allow HTTP/HTTPS
ufw allow 80
ufw allow 443
ufw allow 22  # SSH
ufw enable
```

### Step 9: Add Domain (Optional)
1. Point your domain to droplet IP
2. Install SSL certificate:
```bash
apt install certbot python3-certbot-nginx -y
certbot --nginx -d your-domain.com
```

---

## Option 2: GitHub Codespaces (Easiest)

### Step 1: Create Codespace
1. Go to your GitHub repo
2. Click "Code" → "Codespaces" → "Create codespace"
3. Wait for container to build

### Step 2: Run Services
```bash
# Terminal 1: Backend
cd backend
poetry install
poetry run uvicorn app.main:app --reload

# Terminal 2: Frontend
cd frontend
npm install
npm run dev
```

### Step 3: Access
- Codespaces will auto-forward ports
- Click "Ports" tab to open frontend/backend URLs

---

## Option 3: AWS EC2 Free Tier

### Step 1: Launch Instance
1. Go to AWS Console → EC2
2. Click "Launch Instance"
3. Choose **Ubuntu Server 22.04 LTS**
4. Choose **t2.micro** (Free tier)
5. Configure security group:
   - SSH (22) - Your IP
   - HTTP (80) - Anywhere
   - HTTPS (443) - Anywhere
6. Create key pair
7. Launch

### Step 2: Install Docker
```bash
# SSH into instance
ssh -i your-key.pem ubuntu@your-ec2-ip

# Install Docker
sudo apt update
sudo apt install docker.io docker-compose -y
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker ubuntu

# Log out and back in
exit
ssh -i your-key.pem ubuntu@your-ec2-ip
```

### Step 3: Follow same steps as DigitalOcean

---

## Cost Comparison

| Service | Monthly Cost | Specs | Free Tier |
|---------|-------------|-------|-----------|
| **GitHub Codespaces** | $0-18 | 2 CPU, 4GB RAM | 120 core-hours |
| **Google Cloud Shell** | FREE | 1 CPU, 8GB RAM | 50 hours/week |
| **DigitalOcean** | $12 | 2 CPU, 2GB RAM | No |
| **AWS EC2 t2.micro** | $0-8.5 | 1 CPU, 1GB RAM | 12 months free |
| **Render** | $7-25 | Varies | Yes (limited) |

---

## Monitoring & Maintenance

### Check Service Status
```bash
pm2 status
pm2 logs crisiscore-backend
pm2 logs crisiscore-frontend
```

### Update Code
```bash
cd /root/crisiscore
git pull
pm2 restart all
```

### Backup MongoDB
```bash
mongodump --out /root/backups/$(date +%Y%m%d)
```

### Monitor Resources
```bash
htop  # Install: apt install htop
docker stats
df -h  # Disk space
```

---

## Security Best Practices

1. **Change default passwords**
2. **Enable firewall** (ufw)
3. **Use SSH keys** (disable password auth)
4. **Keep system updated**: `apt update && apt upgrade`
5. **Setup automatic backups**
6. **Use environment variables** for secrets
7. **Enable SSL** with Let's Encrypt
8. **Monitor logs** regularly

---

## Troubleshooting

### Docker not starting
```bash
sudo systemctl status docker
sudo systemctl restart docker
```

### Port already in use
```bash
sudo lsof -i :8000
sudo kill -9 <PID>
```

### MongoDB not connecting
```bash
sudo systemctl status mongod
sudo systemctl restart mongod
```

### Out of disk space
```bash
docker system prune -a  # Clean Docker
pm2 flush  # Clear logs
```
