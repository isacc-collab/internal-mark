const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = process.env.PORT || 3000;
const PUBLIC_DIR = path.join(__dirname, "public");

const MIME_TYPES = {
    ".html": "text/html",
    ".css": "text/css",
    ".js": "application/javascript",
    ".png": "image/png",
    ".jpg": "image/jpeg",
    ".svg": "image/svg+xml",
    ".json": "application/json",
    ".ico": "image/x-icon"
};

const server = http.createServer(async (req, res) => {
    const url = new URL(req.url, `http://${req.headers.host || "localhost"}`);
    const pathname = url.pathname;

    // Collect query params
    const query = {};
    for (const [k, v] of url.searchParams.entries()) {
        query[k] = v;
    }
    req.query = query;

    // API routes
    if (pathname.startsWith("/api/")) {
        let body = "";
        req.on("data", chunk => body += chunk);
        req.on("end", async () => {
            req.body = body;
            enhanceRes(res);

            try {
                if (pathname === "/api/login" || pathname === "/api/students/login") {
                    const handler = require("./api/login");
                    return await handler(req, res);
                } else if (pathname === "/api/captcha") {
                    const handler = require("./api/captcha");
                    return await handler(req, res);
                } else if (pathname === "/api/verify-session") {
                    const handler = require("./api/verify-session");
                    return await handler(req, res);
                } else if (pathname === "/api/current-student") {
                    const handler = require("./api/current-student");
                    return await handler(req, res);
                } else if (pathname === "/api/logout") {
                    const handler = require("./api/logout");
                    return await handler(req, res);
                } else if (pathname === "/api/staff/permissions") {
                    const handler = require("./api/staff/permissions");
                    return await handler(req, res);
                } else if (pathname === "/api/staff/save-marks") {
                    const handler = require("./api/staff/save-marks");
                    return await handler(req, res);
                } else if (pathname === "/api/admin/staff") {
                    const handler = require("./api/admin/staff");
                    return await handler(req, res);
                } else if (pathname === "/api/admin/students") {
                    const handler = require("./api/admin/students");
                    return await handler(req, res);
                } else if (pathname === "/api/admin/courses") {
                    const handler = require("./api/admin/courses");
                    return await handler(req, res);
                } else if (pathname === "/api/admin/security") {
                    const handler = require("./api/admin/security");
                    return await handler(req, res);
                } else if (pathname.startsWith("/api/marks/")) {
                    const reg = pathname.replace("/api/marks/", "");
                    req.query = { ...req.query, registerNumber: reg };
                    const handler = require("./api/marks/[registerNumber]");
                    return await handler(req, res);
                } else {
                    res.status(404).json({ error: `API route ${pathname} not found` });
                }
            } catch (err) {
                console.error("API error:", err);
                res.status(500).json({ error: err.message });
            }
        });
        return;
    }

    // Static files
    let cleanPath = pathname === "/" ? "index.html" : pathname.replace(/^\//, "");
    let filePath = path.join(PUBLIC_DIR, cleanPath);
    if (!fs.existsSync(filePath) && fs.existsSync(filePath + ".html")) {
        filePath = filePath + ".html";
    }

    if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
        res.writeHead(404, { "Content-Type": "text/plain" });
        return res.end("Not Found");
    }

    const ext = path.extname(filePath);
    const contentType = MIME_TYPES[ext] || "application/octet-stream";
    res.writeHead(200, { "Content-Type": contentType });
    fs.createReadStream(filePath).pipe(res);
});

function enhanceRes(res) {
    res.status = function(code) {
        this.statusCode = code;
        return this;
    };
    res.json = function(data) {
        if (!this.headersSent) {
            this.writeHead(this.statusCode || 200, { "Content-Type": "application/json" });
        }
        this.end(JSON.stringify(data));
        return this;
    };
}

server.listen(PORT, () => {
    console.log(`Local dev server running on http://localhost:${PORT}`);
});
