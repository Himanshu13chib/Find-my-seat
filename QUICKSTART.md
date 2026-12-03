# Quick Start — Deploy in 10 Minutes

Choose your platform and follow the steps:

---

## 🚀 Railway (Easiest — Recommended)

### 1. Push to GitHub

```bash
# In PowerShell, from project root
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/miet-seating.git
git push -u origin main
```

### 2. Deploy

1. Go to [railway.app](https://railway.app)
2. Click **New Project** → **Deploy from GitHub**
3. Select your `miet-seating` repo
4. Railway auto-detects Node.js and deploys

### 3. Add Environment Variables

In Railway dashboard → **Variables** tab:

```
NODE_ENV=production
JWT_SECRET=paste_the_output_from_step_4_below
ADMIN_USERNAME=admin
ADMIN_INITIAL_PASSWORD=YourStrongPassword123
PUBLIC_SEAT_LOOKUP_ENABLED=true
```

### 4. Generate JWT Secret

**In PowerShell:**
```powershell
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```
Copy the output and paste it as `JWT_SECRET` in Railway.

### 5. Configure Root Directory

Railway → **Settings** tab:
- **Root Directory**: `backend`
- **Start Command**: `node server.js`

### 6. Add Persistent Storage

Railway → **Volumes** tab:
- Click **New Volume**
- **Mount Path**: `/app/backend`
- **Size**: 1GB
- Save and redeploy

### 7. Done! 🎉

Railway gives you a URL like: `https://miet-seating-production.up.railway.app`

Test it:
- Student portal: `https://your-url.up.railway.app/`
- Admin portal: `https://your-url.up.railway.app/admin`

---

## ✈️ Fly.io (Best Free Tier)

### 1. Install Flyctl

**Windows PowerShell:**
```powershell
powershell -Command "iwr https://fly.io/install.ps1 -useb | iex"
```

**Restart your terminal**, then:
```bash
flyctl auth login
```

### 2. Launch App

```bash
cd c:\Users\himan\Desktop\college\miet-seating

# Make sure you're in the PROJECT ROOT (where Dockerfile is)
# NOT inside the backend folder

flyctl launch --no-deploy

# When prompted:
# - App name: find-my-seat (or your choice)
# - Region: Choose nearest (sin=Singapore, lhr=London, iad=US East)
# - PostgreSQL? NO
# - Redis? NO
# - Overwrite fly.toml? YES
```

**Important:** Run this from the project root where `Dockerfile` exists, not from inside `backend/` folder.

### 3. Create Persistent Volume

```bash
flyctl volumes create miet_data --size 1 --region <same_region_as_step_2>
```

### 4. Set Secrets

**First, generate JWT secret:**
```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

**Then set all secrets:**
```bash
flyctl secrets set JWT_SECRET="<paste_output_from_above>"
flyctl secrets set ADMIN_USERNAME="admin"
flyctl secrets set ADMIN_INITIAL_PASSWORD="YourStrongPassword123"
flyctl secrets set PUBLIC_SEAT_LOOKUP_ENABLED="true"
flyctl secrets set DB_PATH="/data/miet_seating.db"
```

### 5. Deploy

```bash
flyctl deploy
```

### 6. Done! 🎉

Your app is live at: `https://miet-seating.fly.dev`

Test it:
- Student portal: `https://miet-seating.fly.dev/`
- Admin portal: `https://miet-seating.fly.dev/admin`

---

## 🔍 Verify Your Deployment

### Check the app works:
1. Visit your URL → should see student portal
2. Go to `/admin` → login with your credentials
3. Upload a test CSV from the admin panel
4. Search for a roll number on the student portal

### Check logs (if something's wrong):

**Railway:**
- Dashboard → **Logs** tab

**Fly.io:**
```bash
flyctl logs
```

---

## 📱 Add Custom Domain (Optional)

### Railway:
1. Dashboard → **Settings** → **Domains**
2. Click **Add Domain**
3. Add DNS records at your domain registrar

### Fly.io:
```bash
flyctl certs add yourdomain.com
# Follow the instructions to add DNS records
```

---

## ⚠️ Troubleshooting

### "Cannot find module" error
- **Railway:** Check Root Directory is set to `backend`
- **Fly.io:** Rebuild: `flyctl deploy`

### Database resets on restart
- **Railway:** Volume not mounted — check Volumes tab
- **Fly.io:** Volume not created — run: `flyctl volumes list`

### "No admin account exists" error
Make sure you set all 3 environment variables:
- `ADMIN_USERNAME`
- `ADMIN_INITIAL_PASSWORD`
- `JWT_SECRET`

### Port conflict / won't start
Your code already uses `process.env.PORT` ✅ — both Railway and Fly set this automatically.

---

## 🎯 Next Steps

1. **Set up monitoring:** [uptimerobot.com](https://uptimerobot.com) (free, pings every 5 min)
2. **Enable backups:** 
   - Railway: Use Railway's snapshot feature
   - Fly.io: Set up `fly-backup` or manual exports
3. **Review security:** Read `SECURITY.md`

---

## 💰 Cost Breakdown

| Platform | Free Tier | What You Get | Limits |
|---|---|---|---|
| **Railway** | $5/month credit | Persistent storage, always-on | ~500 hours/month |
| **Fly.io** | 3 VMs, 3GB storage | Persistent volumes, always-on | 2340 shared CPU hours/month |

Both are **free enough** for a college project with moderate traffic.

---

## 📞 Get Help

- Railway docs: [docs.railway.app](https://docs.railway.app)
- Fly.io docs: [fly.io/docs](https://fly.io/docs)
- Project issues: GitHub Issues tab
