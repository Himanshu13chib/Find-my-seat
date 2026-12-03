# Deployment Guide — MIET Seating System

This guide covers **three deployment options**: free cloud platforms (Railway, Fly.io) and traditional VPS (Ubuntu server).

---

## 🚀 Option 1: Railway (Recommended — Easiest)

**Free tier:** $5/month credit (runs continuously), persistent storage, auto SSL

### Prerequisites
- GitHub account
- Railway account ([railway.app](https://railway.app))

### Step 1: Push to GitHub

```bash
cd c:\Users\himan\Desktop\college\miet-seating
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/miet-seating.git
git push -u origin main
```

### Step 2: Deploy on Railway

1. Go to [railway.app](https://railway.app) → **New Project** → **Deploy from GitHub**
2. Connect your GitHub account and select `miet-seating` repo
3. Railway auto-detects Node.js — it will deploy automatically

### Step 3: Add Persistent Storage for SQLite

1. In Railway dashboard, click your service
2. Go to **Volumes** tab → **New Volume**
3. Mount path: `/app/backend` (this is where your DB lives)
4. Size: 1GB (free tier allows up to 10GB)
5. Save and redeploy

### Step 4: Set Environment Variables

In Railway dashboard → **Variables** tab, add:

```
NODE_ENV=production
JWT_SECRET=<run this in PowerShell: node -e "console.log(require('crypto').randomBytes(48).toString('hex'))">
ADMIN_USERNAME=admin
ADMIN_INITIAL_PASSWORD=<strong password 12+ chars>
PUBLIC_SEAT_LOOKUP_ENABLED=true
```

### Step 5: Configure Start Command

Railway needs to know where your server is:

1. Click **Settings** tab
2. Under **Build & Deploy**:
   - **Root Directory**: `backend`
   - **Start Command**: `node server.js`
3. Redeploy

### Step 6: Add Custom Domain (Optional)

1. Get a free domain from [Freenom](https://freenom.com) or use your own
2. In Railway → **Settings** → **Domains** → **Custom Domain**
3. Add your domain and copy the DNS records to your domain registrar

**Done!** Railway gives you a URL like `miet-seating-production.up.railway.app`

---

## 🚀 Option 2: Fly.io (Best Free Tier)

**Free tier:** 3 VMs, 3GB persistent storage, perfect for SQLite

### Prerequisites
- GitHub account (optional)
- Fly.io account ([fly.io](https://fly.io))

### Step 1: Install Flyctl

**Windows:**
```powershell
powershell -Command "iwr https://fly.io/install.ps1 -useb | iex"
```

Restart your terminal, then:
```bash
flyctl auth login
```

### Step 2: Create fly.toml Config

Create this file at the **project root** (not inside backend):

```toml
# fly.toml
app = "miet-seating"
primary_region = "sin"  # Singapore, change to your nearest region

[build]
  [build.args]
    NODE_ENV = "production"

[env]
  PORT = "8080"
  NODE_ENV = "production"

[http_service]
  internal_port = 8080
  force_https = true
  auto_stop_machines = false
  auto_start_machines = true
  min_machines_running = 1

[[vm]]
  cpu_kind = "shared"
  cpus = 1
  memory_mb = 256

[[mounts]]
  source = "miet_data"
  destination = "/data"
```

### Step 3: Update server.js for Fly.io

Fly.io requires port 8080. Update `backend/server.js`:

```javascript
const PORT = process.env.PORT || 3000;
```

This already works — your code uses `process.env.PORT` ✅

### Step 4: Create Dockerfile

Create this at the **project root**:

```dockerfile
FROM node:20-alpine

WORKDIR /app

# Copy backend files
COPY backend/package*.json ./
RUN npm install --omit=dev

COPY backend/ ./

# Copy frontend files
COPY frontend/ ../frontend/

# SQLite database will be stored in mounted volume
ENV DB_PATH=/data/miet_seating.db

EXPOSE 8080

CMD ["node", "server.js"]
```

### Step 5: Create Persistent Volume

```bash
cd c:\Users\himan\Desktop\college\miet-seating
flyctl launch --no-deploy
flyctl volumes create miet_data --size 1 --region sin
```

### Step 6: Set Secrets

```bash
flyctl secrets set JWT_SECRET="<run: node -e "console.log(require('crypto').randomBytes(48).toString('hex'))">"
flyctl secrets set ADMIN_USERNAME="admin"
flyctl secrets set ADMIN_INITIAL_PASSWORD="<strong password>"
flyctl secrets set PUBLIC_SEAT_LOOKUP_ENABLED="true"
```

### Step 7: Update Database Path

Since Fly mounts the volume at `/data`, update `backend/database.js`:

```javascript
const DB_PATH = process.env.DB_PATH || path.join(__dirname, 'miet_seating.db');
```

Then set:
```bash
flyctl secrets set DB_PATH="/data/miet_seating.db"
```

### Step 8: Deploy

```bash
flyctl deploy
```

**Done!** Your app is live at `https://miet-seating.fly.dev`

### Add Custom Domain (Fly.io)

```bash
flyctl certs add yourdomain.com
# Follow the instructions to add DNS records
```

---

## 🖥️ Option 3: Traditional VPS (Ubuntu Server)

**For:** AWS, DigitalOcean, Linode, or college's own server

### Prerequisites
- Ubuntu 22.04+ server
- Root/sudo access
- Domain name (optional)

### Step 1 — Install Node.js

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
node --version  # should be v20+
```

### Step 2 — Copy Files to Server

```bash
# On your server
sudo mkdir -p /opt/miet-seating
sudo adduser --system --no-create-home --group miet

# From your local machine
scp -r c:\Users\himan\Desktop\college\miet-seating user@yourserver:/tmp/
# Then on server:
sudo mv /tmp/miet-seating/* /opt/miet-seating/
sudo chown -R miet:miet /opt/miet-seating
```

### Step 3 — Install Dependencies

```bash
cd /opt/miet-seating/backend
sudo -u miet npm install --omit=dev
```

### Step 4 — Configure Systemd Service

```bash
# Generate JWT secret
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"

# Edit the service file
sudo nano /opt/miet-seating/miet-seating.service
# Replace JWT_SECRET, ADMIN_USERNAME, ADMIN_INITIAL_PASSWORD

# Install service
sudo cp /opt/miet-seating/miet-seating.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable miet-seating
sudo systemctl start miet-seating
sudo systemctl status miet-seating
```

### Step 5 — Install Nginx + SSL

```bash
sudo apt install -y nginx certbot python3-certbot-nginx

# Edit nginx config (change yourdomain.com)
sudo nano /opt/miet-seating/nginx.conf

# Install
sudo cp /opt/miet-seating/nginx.conf /etc/nginx/sites-available/miet-seating
sudo ln -s /etc/nginx/sites-available/miet-seating /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# Get SSL certificate
sudo certbot --nginx -d yourdomain.com
```

### Step 6 — Set Up Backups

```bash
sudo chmod +x /opt/miet-seating/backup-db.sh
sudo mkdir -p /backups/miet-seating
sudo chown miet:miet /backups/miet-seating

# Add to crontab
sudo crontab -e
# Add: 0 2 * * * /opt/miet-seating/backup-db.sh >> /var/log/miet-backup.log 2>&1
```

---

## Comparison Table

| Feature | Railway | Fly.io | VPS |
|---|---|---|---|
| **Cost** | $5/mo credit (free) | 3GB storage (free) | $5-10/mo |
| **Setup time** | 5 minutes | 15 minutes | 30+ minutes |
| **SQLite persistence** | ✅ Volume | ✅ Volume | ✅ Native |
| **Auto SSL** | ✅ Free | ✅ Free | ⚙️ Manual (Certbot) |
| **Auto backups** | ❌ Manual | ❌ Manual | ⚙️ Cron script |
| **Scaling** | Auto | Auto | Manual |
| **Best for** | Quick start | Long-term free | Full control |

---

## Post-Deploy Checklist (All Options)

| Check | How to Test |
|---|---|
| ✅ HTTPS works | Visit your URL — should show lock icon |
| ✅ Login works | Go to `/admin` → login with your credentials |
| ✅ Upload seating file | Test uploading a CSV |
| ✅ Student lookup | Go to `/` → search a roll number |
| ✅ Rate limiting active | Try 11 failed logins → should block |
| ✅ Database persists | Restart app → data still there |

---

## Monitoring (Free)

**UptimeRobot:** Pings your site every 5 minutes, emails you if it's down
1. Sign up at [uptimerobot.com](https://uptimerobot.com)
2. Add HTTP monitor for your URL
3. Done

---

## Troubleshooting

### Railway: "Cannot find module"
- Check **Root Directory** is set to `backend` in Settings

### Fly.io: "Volume not mounted"
- Run: `flyctl volumes list` — should show `miet_data`
- Redeploy: `flyctl deploy`

### VPS: "Permission denied"
- Check file ownership: `ls -la /opt/miet-seating`
- Fix: `sudo chown -R miet:miet /opt/miet-seating`

### Database resets on restart
- **Railway/Fly:** Volume not mounted correctly
- **VPS:** Check DB path in logs

---

## Need Help?

- Railway docs: [docs.railway.app](https://docs.railway.app)
- Fly.io docs: [fly.io/docs](https://fly.io/docs)
- Check logs:
  - Railway: Dashboard → Logs tab
  - Fly.io: `flyctl logs`
  - VPS: `sudo journalctl -u miet-seating -f`
