import { defineConfig, loadEnv } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, "..", "");
  const backendPort = env.BACKEND_PORT || "8000";
  const frontendPort = env.FRONTEND_PORT || "5173";

  return {
    plugins: [react()],
    server: {
      port: Number(frontendPort),
      // Forward /api/* to the FastAPI backend
      proxy: {
        "/api": `http://localhost:${backendPort}`,
      },
    },
  };
});
