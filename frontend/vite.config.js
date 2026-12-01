import { defineConfig, loadEnv } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig(({ mode }) => ({
  plugins: [react()],
  server: {
    port: 5175,
    strictPort: true,
    // VITE_LAN=true in .env.local opens the site to other devices on the same network.
    host: loadEnv(mode, import.meta.dirname).VITE_LAN === "true",
    // The backend stays on this machine; only the web port is shared.
    proxy: { "/api": "http://127.0.0.1:8000", "/uploads": "http://127.0.0.1:8000" },
  },
}));
