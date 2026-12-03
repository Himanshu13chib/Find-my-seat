# Push Your Project to GitHub

Follow these steps to upload your project to GitHub so you can deploy it.

---

## Step 1: Install Git (if not installed)

**Download:** [git-scm.com/download/win](https://git-scm.com/download/win)

After installation, restart PowerShell and verify:
```bash
git --version
```

---

## Step 2: Create a GitHub Repository

1. Go to [github.com](https://github.com) and sign in
2. Click the **+** icon (top right) → **New repository**
3. Settings:
   - **Name:** `miet-seating`
   - **Description:** MIET Jammu Seating Arrangement System
   - **Public** or **Private** (your choice)
   - **DO NOT** check "Add a README" (you already have one)
4. Click **Create repository**
5. **Keep the page open** — you'll need the URL in Step 3

---

## Step 3: Initialize Git and Push

**Open PowerShell** in your project folder:

```powershell
# Navigate to project
cd c:\Users\himan\Desktop\college\miet-seating

# Initialize git (if not already done)
git init

# Configure git (first time only)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Add all files
git add .

# Commit
git commit -m "Production-ready MIET Seating System"

# Set main branch
git branch -M main

# Add remote (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/miet-seating.git

# Push to GitHub
git push -u origin main
```

**If prompted for credentials:**
- Username: Your GitHub username
- Password: Use a **Personal Access Token** (not your password)
  - Generate at: [github.com/settings/tokens](https://github.com/settings/tokens)
  - Select: `repo` scope
  - Copy the token and paste it as the password

---

## Step 4: Verify Upload

Go to your GitHub repo URL:
```
https://github.com/YOUR_USERNAME/miet-seating
```

You should see all your files including:
- ✅ `README.md`
- ✅ `QUICKSTART.md`
- ✅ `DEPLOY.md`
- ✅ `backend/` folder
- ✅ `frontend/` folder

**Files that should NOT be there** (`.gitignore` prevents them):
- ❌ `node_modules/`
- ❌ `*.db` files
- ❌ `.env` files

---

## Step 5: Deploy from GitHub

Now that your code is on GitHub, you can deploy:

### Railway (Easiest):
1. Go to [railway.app](https://railway.app)
2. Click **New Project** → **Deploy from GitHub**
3. Select `miet-seating`
4. Follow `QUICKSTART.md` for environment variables

### Fly.io (Best Free):
1. Install flyctl: `powershell -Command "iwr https://fly.io/install.ps1 -useb | iex"`
2. Restart terminal
3. Follow `QUICKSTART.md` Fly.io section

---

## Troubleshooting

### "Git is not recognized"
- Install Git from [git-scm.com](https://git-scm.com)
- Restart PowerShell after installation

### "Permission denied (publickey)"
Use HTTPS URL (starts with `https://`), not SSH (`git@github.com`)

### "Remote already exists"
```bash
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/miet-seating.git
```

### "Nothing to commit"
Check `.gitignore` — make sure you're not ignoring everything
```bash
git status
```

### Need to update code after first push
```bash
git add .
git commit -m "Your update message"
git push
```

---

## What's Next?

Your code is on GitHub! Now:
1. ✅ Deploy to Railway or Fly.io (see `QUICKSTART.md`)
2. 📊 Add a nice README with screenshots
3. 🔒 Review security (see `SECURITY.md`)
4. 📱 Set up monitoring (UptimeRobot)

---

## GitHub Tips

### Add a Nice README Badge

Add this to the top of `README.md`:

```markdown
![Deploy Status](https://img.shields.io/badge/deploy-railway-blue)
![Node.js](https://img.shields.io/badge/node-%3E%3D20-green)
![License](https://img.shields.io/badge/license-MIT-blue)
```

### Take Screenshots

1. Deploy your app
2. Take screenshots of:
   - Student portal
   - Admin dashboard
   - Seat slip printout
3. Add them to README:

```markdown
## Screenshots

![Student Portal](screenshots/student-portal.png)
![Admin Dashboard](screenshots/admin-dashboard.png)
```

### Add a License

Create `LICENSE` file with MIT license:
```
MIT License

Copyright (c) 2026 [Your Name]

Permission is hereby granted, free of charge...
```

---

**You're ready! Push to GitHub, then deploy.** 🚀
