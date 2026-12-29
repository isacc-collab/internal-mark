# Student Internal Marks Portal

Web application for students of **Shree Venkateshwara Hi-Tech Engineering College** to securely log in and check their internal examination marks (Internal 1 and Internal 2), subject-wise breakdown, totals, and printable mark sheets.

---

## 🚀 Vercel Deployment Guide

Vercel is designed for static sites and serverless APIs (Node.js, Python, Edge). Because Java / Spring Boot JVM processes and local MySQL cannot run directly as long-running daemons on Vercel, this repository includes a **hybrid Vercel-ready configuration**:

1. **Frontend**: Static pages (`index.html`, `k.html`, `script.js`, `style.css`) in `/public` deployed globally to Vercel's Edge CDN.
2. **Serverless API**: Serverless endpoints in `/api` replicating all Spring Boot REST routes (`/api/login`, `/api/current-student`, `/api/marks/:reg`, `/api/logout`).
3. **Flexible Backend Modes**:
   - **Mode 1 (Full Serverless + Cloud MySQL)**: Connect any cloud MySQL database (Aiven, PlanetScale, Railway MySQL, Clever Cloud) via environment variables.
   - **Mode 2 (Spring Boot on Render/Railway + Vercel Frontend)**: Host your Spring Boot backend on Render or Railway, and set `SPRING_BOOT_API_URL` on Vercel to proxy all API requests.
   - **Mode 3 (Instant Demo / Preview)**: Works immediately out of the box with built-in demo credentials even before configuring a database!

---

### Step 1: Deploy to Vercel

1. Push this repository to your GitHub account:
   ```bash
   git add .
   git commit -m "Configure for Vercel"
   git push origin main
   ```
2. Log in to [vercel.com](https://vercel.com/) and click **"Add New Project"**.
3. Import your **`college-internal-results`** repository.
4. Keep the default settings:
   - **Framework Preset**: Other
   - **Root Directory**: `./` (leave default)
   - **Build Command**: (leave empty)
   - **Output Directory**: `public` (automatically detected)
5. Click **"Deploy"**!

Your application will be live at `https://your-project.vercel.app`!

---

### Demo Accounts by Role (Works Out-of-the-Box)

#### 🎓 1. Student Portal (`k.html`)
| Register Number | Password | Name | Class | Permissions |
| :--- | :--- | :--- | :--- | :--- |
| `732525CR011` | `student123` | DINESH S | B.E. CSE (Cyber Security) - II Year | View internal results & print marks sheet |
| `732525CR024` | `student123` | ISACCRAINYSONJENOFER J | B.E. CSE (Cyber Security) - II Year | View internal results & print marks sheet |
| `12345` | `testpass` | Testing User | IT - 1st Year | View internal results & print marks sheet |

#### 👨‍🏫 2. Staff Portal (`staff.html`)
| Staff ID | Password | Name | Department | Assigned Subject Edit Permissions |
| :--- | :--- | :--- | :--- | :--- |
| `STAFF01` | `staff123` | Dr. K. Ramesh | B.E. CSE (Cyber Security) | Foundation of Cyber Security (`fcs`), Operating Systems (`os`) |
| `STAFF02` | `staff123` | Prof. M. Priya | B.E. Computer Science | Data Structures (`ds`), Digital Principles (`dpco`) |
| `STAFF03` | `staff123` | Dr. S. Anand | Science & Humanities | Mathematics (`mathematics`) |

#### 🛡️ 3. Administration Portal (`admin.html`)
| Username | Password | Role | Capabilities |
| :--- | :--- | :--- | :--- |
| `admin` | `admin123` | Chief Administrator | 1. Grant/revoke staff subject permissions<br>2. Enroll new students<br>3. Add courses to catalog<br>4. Monitor live JA4 fingerprints & bot alerts |

---

### 🔒 Security Pipeline Architecture

1. **Traffic & TLS**: All traffic is encrypted and analyzed via TLS handshake and client protocol extraction.
2. **JA4 Client Fingerprints**: Client devices are uniquely identified using client-side entropy + TLS characteristics.
3. **Bot or Not**: Automated scraping and high-velocity attempts are detected via heuristic evaluation.
4. **Bcrypt Password Verification**: All user passwords are secure against dictionary and rainbow table attacks.
5. **Same-Fingerprint Failure & CAPTCHA**: Failed login attempts trigger an interactive mathematical/visual CAPTCHA strictly enforced on subsequent attempts from the same device.
6. **Device-Bound Login Tokens**: Authenticated sessions are bound to the client's JA4 fingerprint with fast session resumption on verified devices.


### Step 2: Connect a Real Database (Optional)

#### Option A: Cloud MySQL on Vercel Serverless

1. Create a free MySQL database on [Aiven](https://aiven.io/), [Railway](https://railway.app/), or [Clever Cloud](https://www.clever-cloud.com/).
2. Run the SQL script from [`schema.sql`](./schema.sql) on your cloud database to create the `students` and `marks` tables.
3. In your Vercel Dashboard, go to **Settings > Environment Variables** and add:

| Variable | Description | Example |
| :--- | :--- | :--- |
| `DATABASE_URL` | Full MySQL connection URI | `mysql://user:pass@host:3306/student_marks_db` |
| *or* `MYSQL_HOST` | Database Hostname | `mysql.example.com` |
| `MYSQL_USER` | Database Username | `admin` |
| `MYSQL_PASSWORD` | Database Password | `your_secure_password` |
| `MYSQL_DATABASE` | Database Name | `student_marks_db` |
| `MYSQL_PORT` | Port (Default 3306) | `3306` |
| `MYSQL_SSL` | Enable SSL (`true`/`false`) | `true` |

4. Redeploy in Vercel. All logins and marks will now query your cloud MySQL database live!

---

#### Option B: Host Spring Boot on Render & Frontend on Vercel

If you prefer to run your original Java Spring Boot app:

1. Deploy the `student-marks` folder to [Render.com](https://render.com/) or [Railway.app](https://railway.app/) as a Web Service.
2. In your Vercel project settings, set:
   ```env
   SPRING_BOOT_API_URL=https://your-spring-boot-app.onrender.com
   ```
3. Vercel will automatically forward all `/api/*` calls directly to your Spring Boot backend!

---

## 💻 Local Development

### Running with Spring Boot (Java + Local MySQL)
```bash
cd student-marks
./mvnw spring-boot:run
```
Access at: `http://localhost:8080`

### Running with Vercel CLI (Local Serverless)
```bash
npm install
npx vercel dev
```
Access at: `http://localhost:3000`

---

## 📁 Project Structure

```
├── .gitignore                   # Ignore node_modules, .vercel, target, etc.
├── api/                         # Vercel Serverless Functions
│   ├── current-student.js       # GET /api/current-student
│   ├── db.js                    # Database / Backend integration helper
│   ├── login.js                 # POST /api/login
│   ├── logout.js                # POST /api/logout
│   └── marks/
│       └── [registerNumber].js  # GET /api/marks/:registerNumber
├── package.json                 # Node dependencies (mysql2)
├── public/                      # Static assets served by Vercel
│   ├── index.html               # Login page
│   ├── k.html                   # Marks display sheet
│   ├── script.js                # Frontend logic
│   ├── style.css                # Styling
│   └── svv-logo.png             # Official College logo
├── schema.sql                   # MySQL tables & initial seed data
├── student-marks/               # Original Java Spring Boot project
│   ├── pom.xml
│   └── src/
└── vercel.json                  # Vercel configuration & rewrites
```
