import express from "express";
import cors from "cors";

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Health check for container/deploy verification
app.get("/health", (_req, res) => {
  res.status(200).json({ status: "ok" });
});

// Placeholder root route
app.get("/api", (_req, res) => {
  res.json({ message: "Khair Way API is running" });
});

export default app;
