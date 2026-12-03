# Fly.io Deployment - Fixed Instructions

The error you got means Fly.io couldn't detect the runtime. Here's the fix:

---

## Solution: Use the Dockerfile Directly

Since you already have a Dockerfile, tell Fly.io to use it explicitly:

```bash
# 1. Make sure you're in the project root
cd c:\Users\himan\Desktop\college\miet-seating

# 2. Initialize Fly app (this creates fly.toml)
flyctl launch --dockerfile Dockerfile --now --no-deploy

# When prompted:
# - App name: find-my-seat (or your choice)
# - Region: sin (Singapore) or iad (US East)
# - PostgreSQL? NO
# - Redis? NO
```

---

## If That Still Fails: Manual fly.toml Setup

If the above doesn't work, your `fly.toml` already exists and is configured. Just deploy directly:

```bash
# 1. Create a volume first
flyctl volumes create miet_data --size 1

# 2. Set environment variables
flyctl secrets set JWT_SECRET="<run this: node -e "console.log(require('crypto').randomBytes(48).toString('hex'))">"
flyctl secrets set ADMIN_USERNAME="admin"
flyctl secrets set ADMIN_INITIAL_PASSWORD="YourStrongPassword123"
flyctl secrets set PUBLIC_SEAT_LOOKUP_ENABLED="true"
flyctl secrets set DB_PATH="/data/miet_seating.db"

# 3. Deploy
flyctl deploy
```

---

## Alternative: Use Railway Instead (Easier)

Fly.io can be finicky. **Railway is much simpler** and also free:

### Railway Steps (5 minutes):

1. **Push to GitHub first:**
   ```bash
   # Install git if needed: https://git-scm.com
   cd c:\Users\himan\Desktop\college\miet-seating
   git init
   git add .
   git commit -m "Production ready"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/miet-seating.git
   git push -u origin main
   ```

2. **Deploy on Railway:**
   - Go to [railway.app](https://railway.app)
   - Click **New Project** → **Deploy from GitHub**
   - Select your `miet-seating` repo
   - Railway auto-detects Node.js ✅

3. **Configure Railway:**
   - **Settings** → **Root Directory**: `backend`
   - **Settings** → **Start Command**: `node server.js`
   - **Variables** → Add these:
     ```
     NODE_ENV=production
     JWT_SECRET=<run: node -e "console.log(require('crypto').randomBytes(48).toString('hex'))">
     ADMIN_USERNAME=admin
     ADMIN_INITIAL_PASSWORD=YourPassword123
     PUBLIC_SEAT_LOOKUP_ENABLED=true
     ```

4. **Add Storage:**
   - **Volumes** → **New Volume**
   - **Mount Path**: `/app/backend`
   - **Size**: 1GB
   - Save and redeploy

**Done!** Railway gives you a URL like `https://miet-seating-production.up.railway.app`

---

## Recommendation

**Use Railway** — it's simpler and just works. Fly.io is great but requires more Docker knowledge.

If you must use Fly.io, follow the "Manual fly.toml Setup" section above.

---

## Verify Deployment

After deploying (Railway or Fly.io), test:

1. Visit your URL → Should see student portal
2. Go to `/admin` → Login works
3. Upload CSV → Data saves
4. Restart app → Data persists ✅

---

## Get Help

- **Railway:** Much simpler — recommended
- **Fly.io:** Use `flyctl logs` to debug
- **Both failing:** Open a GitHub issue with error logs
