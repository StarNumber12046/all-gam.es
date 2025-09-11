import express from "express";
import { chromium } from "playwright";
import path from "path";
import cors from "cors";
import { url } from "inspector";
class BrowserController {
    browser = null;
    page = null;
    app = express();
    isCapturing = false;
    constructor() {
        this.setupRoutes();
    }
    setupRoutes() {
        this.app.use(express.json());
        this.app.use(express.static("public")); // Serve static files if needed
        this.app.use(cors());
        // Get current screenshot
        this.app.get("/screenshot", async (req, res) => {
            try {
                if (!this.page) {
                    return res.status(500).json({ error: "Browser not initialized" });
                }
                const screenshot = await this.page.screenshot();
                res.send(screenshot);
            }
            catch (error) {
                console.error("Screenshot error:", error);
                res.status(500).json({ error: "Failed to capture screenshot" });
            }
        });
        this.app.get("/size", async (_, res) => {
            const { width, height } = (await this.page?.evaluate(() => {
                return {
                    width: window.innerWidth,
                    height: window.innerHeight,
                };
            })) ?? { width: 0, height: 0 };
            res.json({ width, height });
        });
        // Handle input events
        this.app.post("/input", async (req, res) => {
            try {
                if (!this.page) {
                    return res.status(500).json({ error: "Browser not initialized" });
                }
                let inputEvent = req.body;
                console.log(inputEvent);
                // if inputEvent is null populate it from the query string
                if (inputEvent === null || !inputEvent) {
                    const query = req.query;
                    inputEvent = {
                        event: query.event,
                        key: query.key,
                        type: query.type,
                        x: parseFloat(query.x),
                        y: parseFloat(query.y),
                    };
                    switch (inputEvent.key) {
                        case "Up":
                            inputEvent.key = "ArrowUp";
                            break;
                        case "Down":
                            inputEvent.key = "ArrowDown";
                            break;
                        case "Left":
                            inputEvent.key = "ArrowLeft";
                            break;
                        case "Right":
                            inputEvent.key = "ArrowRight";
                            break;
                        case "Ctrl":
                            inputEvent.key = "Control";
                            break;
                    }
                }
                console.log(inputEvent);
                switch (inputEvent.event) {
                    case "keydown":
                        if (inputEvent.key)
                            await this.page.keyboard.down(inputEvent.key);
                        break;
                    case "keyup":
                        if (inputEvent.key)
                            await this.page.keyboard.up(inputEvent.key);
                        break;
                    case "mousedown":
                        await this.page.mouse.down();
                        break;
                    case "mouseup":
                        await this.page.mouse.up();
                        break;
                    case "rightdown":
                        await this.page.mouse.down({ button: "right" });
                        break;
                    case "rightup":
                        await this.page.mouse.up({ button: "right" });
                        break;
                    case "mousemove":
                        if (typeof inputEvent.x === "number" &&
                            typeof inputEvent.y === "number" &&
                            !Number.isNaN(inputEvent.x) &&
                            !Number.isNaN(inputEvent.y)) {
                            await this.page.mouse.move(inputEvent.x, inputEvent.y);
                        }
                        break;
                    case "click":
                        if (typeof inputEvent.x === "number" &&
                            typeof inputEvent.y === "number" &&
                            !Number.isNaN(inputEvent.x) &&
                            !Number.isNaN(inputEvent.y)) {
                            await this.page.mouse.click(inputEvent.x, inputEvent.y);
                        }
                        break;
                }
                res.json({ success: true });
            }
            catch (error) {
                console.error("Input error:", error);
                res.status(500).json({ error: "Failed to process input" });
            }
        });
        // Get page info
        this.app.get("/status", async (req, res) => {
            try {
                if (!this.page) {
                    return res.status(500).json({ error: "Browser not initialized" });
                }
                const title = await this.page.title();
                const url = this.page.url();
                res.json({
                    title,
                    url,
                    ready: true,
                    timestamp: Date.now(),
                });
            }
            catch (error) {
                console.error("Status error:", error);
                res.status(500).json({ error: "Failed to get status" });
            }
        });
        // Navigate to URL
        this.app.post("/navigate", async (req, res) => {
            const allowedDomains = [
                "poki.it",
                "classic.minecraft.net",
                "www.geo-fs.com",
                "poki.com",
                "gurted.com",
                "diekmann.github.io",
                "graebor.itch.io",
            ];
            // Check if the URL is allowed
            try {
                if (!this.page) {
                    return res.status(500).json({ error: "Browser not initialized" });
                }
                let url = (req.body || { url: "" }).url;
                if (!url || url === "") {
                    url = req.query.to;
                    if (!url || url === "") {
                        return res.status(400).json({ error: "URL required" });
                    }
                }
                if (!url) {
                    return res.status(400).json({ error: "URL required" });
                }
                const urlDomain = new URL(url).hostname;
                if (!allowedDomains.includes(urlDomain)) {
                    return res.status(400).json({ error: "URL not allowed" });
                }
                await this.page.goto(url);
                res.json({ success: true, url });
            }
            catch (error) {
                console.error("Navigation error:", error);
                res.status(500).json({ error: "Failed to navigate" });
            }
        });
        // Health check
        this.app.get("/health", (req, res) => {
            res.json({
                status: "ok",
                browser: this.browser ? "connected" : "disconnected",
                page: this.page ? "ready" : "not ready",
            });
        });
    }
    async initialize() {
        try {
            console.log("Launching browser...");
            this.browser = await chromium.launch({
                headless: true,
                args: ["--no-sandbox", "--disable-setuid-sandbox"], // For Docker/Linux compatibility
            });
            // get size of the screen
            this.page = await this.browser.newPage();
            // Navigate to the local HTML file
            const filePath = path.resolve("Offline_Download_Version.html");
            //await this.page.goto(`file://${filePath}`);
            await this.page.goto("https://diekmann.github.io/wasm-fizzbuzz/doom/");
            console.log("Browser initialized successfully");
        }
        catch (error) {
            console.error("Failed to initialize browser:", error);
            throw error;
        }
    }
    async startServer(port = 3000) {
        return new Promise((resolve, reject) => {
            const server = this.app.listen(port, "0.0.0.0", () => {
                console.log(`Server running at http://0.0.0.0:${port}`);
                console.log("Available endpoints:");
                console.log("  GET  /screenshot - Get current screenshot");
                console.log("  POST /input - Send input events");
                console.log("  GET  /status - Get page status");
                console.log("  POST /navigate - Navigate to URL");
                console.log("  GET  /health - Health check");
                resolve();
            });
            server.on("error", reject);
        });
    }
    async cleanup() {
        if (this.browser) {
            await this.browser.close();
            this.browser = null;
            this.page = null;
            console.log("Browser closed");
        }
    }
}
// Main execution
async function main() {
    const controller = new BrowserController();
    try {
        await controller.initialize();
        await controller.startServer(3000);
        // Graceful shutdown
        process.on("SIGINT", async () => {
            console.log("\nShutting down gracefully...");
            await controller.cleanup();
            process.exit(0);
        });
        process.on("SIGTERM", async () => {
            console.log("\nShutting down gracefully...");
            await controller.cleanup();
            process.exit(0);
        });
    }
    catch (error) {
        console.error("Failed to start server:", error);
        await controller.cleanup();
        process.exit(1);
    }
}
// Run the server
main().catch(console.error);
//# sourceMappingURL=main.js.map