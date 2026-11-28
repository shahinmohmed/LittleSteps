import type { NextConfig } from "next";
const nextConfig: NextConfig = {
  poweredByHeader: false,
  // Hide Next.js's development overlay button from the app UI while working locally.
  devIndicators: false,
};
export default nextConfig;
