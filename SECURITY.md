# Security Guide — MIET Seating System

This document describes the security measures implemented and what you need to maintain.

---

## ✅ Already Implemented

### 1. Authentication & Authorization
- **JWT tokens** with HttpOnly cookies (not accessible to JavaScript)
- **bcrypt** password hashing (cost factor 12)
- **Token versioning** — password changes invalidate all sessions
- **Session timeout** — 1 hour max
- **Same-origin enforcement** on state-changing requests
- **Rate limiting** on login (10 attempts / 15 min)

### 2. Database Security
- **Parameterized queries** everywhere (no SQL injection possible)
- **WAL mode** for concurrent reads without locks
- **Automatic checkpoints** every 1000 pages
- **Unique index** on (exam_id, roll_number) prevents duplicate entries
- **Foreign key cascades** clean up orphaned records

### 3. Input Validation
- Max body size: 1MB (JSON), 10MB (file uploads)
- File upload MIME type validation (not just extension)
- Roll number max: 64 chars
- Cell content max: 500 chars
- Pagination limits: page >= 1, limit <= 200
- Search string max: 100 chars
- Password min: 12 chars
- Exam name max: 150 chars

### 4. HTTP Security
- **Helmet.js** headers:
  - CSP (Content Security Policy) blocks inline scripts
  - HSTS (when NODE_ENV=production)
  - X-Frame-Options: DENY
  - X-Content-Type-Options: nosniff
- **Rate limiting** on all public endpoints
- **30-second timeout** on connections
- **Trust proxy** flag set for Nginx

### 5. File Upload Safety
- Only `.xlsx` and `.csv` allowed
- MIME type verified (not just extension)
- Max file size: 10MB
- Max records per upload: 10,000
- Max columns: 100
- Temporary files deleted after processing
- Uploaded files stored outside web root

---

## 🔴 Critical — You Must Do This

### 1. Change Default Credentials
Before starting the server for the first time:
```bash
# Generate a random JWT secret
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"

# Set environment variables (never commit these!)
export JWT_SECRET="<paste the random hex>"
export ADMIN_USERNAME="your_admin_name"
export ADMIN_INITIAL_PASSWORD="<strong password 12+ chars>"
```

### 2. Enable HTTPS (Required in Production)
Never expose the app over plain HTTP. Use Nginx + Let's Encrypt (see `DEPLOY.md`).

### 3. Keep Dependencies Updated
```bash
npm audit
npm audit fix
```

### 4. Monitor Logs Regularly
```bash
# Check for failed logins
journalctl -u miet-seating | grep "Invalid username"

# Check for rate limit hits (possible attacks)
journalctl -u miet-seating | grep "Too many"

# Check for errors
journalctl -u miet-seating -p err
```

---

## 🟡 Understand These Trade-offs

### Public Seat Lookup is Disabled by Default
The `/api/seating/lookup` endpoint returns student names and seat details to anyone who knows a roll number. This is **disabled by default** until your Exam Cell approves it.

To enable:
```bash
export PUBLIC_SEAT_LOOKUP_ENABLED=true
```

**Privacy note:** Anyone with a roll number can see that student's name and seat. Only enable this if your institution considers exam seating data public.

### SQLite is a Single File
Your entire database is one file: `backend/miet_seating.db`. This means:
- ✅ Easy backups (just copy the file)
- ✅ No server to maintain
- ⚠️ Single point of failure (disk corruption = data loss)
- ⚠️ Backups are your responsibility

**Solution:** Use the automated backup script (`backup-db.sh`) and copy backups off-server.

### Rate Limiting is IP-Based
If students access from behind a college NAT gateway, they all share one IP and hit rate limits together. The limits are generous (30 lookups per 15 min) to avoid this, but watch for complaints.

If this becomes a problem, increase the limits in `routes/seating.js` and `nginx.conf`.

---

## 🔵 Additional Hardening (Optional)

### 1. Use a Firewall
```bash
# UFW (Ubuntu)
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

### 2. Fail2Ban for Brute Force Protection
```bash
sudo apt install fail2ban

# Create a filter for MIET login failures
sudo nano /etc/fail2ban/filter.d/miet-seating.conf
```

Add:
```ini
[Definition]
failregex = ^.*Invalid username or password.*from <HOST>$
ignoreregex =
```

Then enable it:
```bash
sudo nano /etc/fail2ban/jail.local
```

Add:
```ini
[miet-seating]
enabled = true
port = http,https
filter = miet-seating
logpath = /var/log/syslog
maxretry = 5
bantime = 3600
```

### 3. Set Up Automated Updates
```bash
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

---

## 🚨 If You Get Hacked

### Signs of Compromise
- Unexpected admin password changes
- Seating data you didn't upload
- High CPU/RAM usage
- Failed login attempts from unusual IPs

### Response
1. **Stop the service immediately:**
   ```bash
   sudo systemctl stop miet-seating
   ```

2. **Check logs for the breach:**
   ```bash
   journalctl -u miet-seating -n 1000 > logs.txt
   sudo grep "Invalid username" logs.txt
   sudo grep "POST /api" /var/log/nginx/access.log
   ```

3. **Restore from backup:**
   ```bash
   sudo systemctl stop miet-seating
   cp /backups/miet-seating/miet_seating_<DATE>.db.gz .
   gunzip miet_seating_<DATE>.db.gz
   cp miet_seating_<DATE>.db /opt/miet-seating/backend/miet_seating.db
   ```

4. **Rotate all secrets:**
   - Generate new JWT_SECRET
   - Change admin password
   - Restart the service

5. **Patch the vulnerability** (how did they get in?)

---

## Security Contacts

If you find a vulnerability, report it to your system administrator immediately. Do NOT post it publicly until it's fixed.

---

## Regular Security Tasks

| Task | Frequency |
|---|---|
| Check logs for failed logins | Weekly |
| Update npm dependencies | Monthly |
| Test backup restoration | Quarterly |
| Review Nginx access logs | Monthly |
| Check disk space | Weekly |
| Update OS packages | Monthly |
