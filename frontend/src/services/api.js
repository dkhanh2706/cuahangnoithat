import axios from "axios";

const api = axios.create({
  // Same origin: the Vite proxy forwards to the backend, so other devices on the network work too.
  baseURL:import.meta.env.VITE_API_URL || window.location.origin,

  headers: {
    "Content-Type": "application/json",
  },
});

api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem("access_token");

    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }

    return config;
  },

  (error) => {
    return Promise.reject(error);
  },
);

export default api;
