import type { MetadataRoute } from "next";
export default function manifest(): MetadataRoute.Manifest { return { name: "LittleSteps Baby Tracker", short_name: "LittleSteps", description: "Baby care, together", start_url: "/", display: "standalone", background_color: "#fbf8f5", theme_color: "#fbf8f5", icons: [{ src: "/icon.svg", sizes: "any", type: "image/svg+xml", purpose: "maskable" }] }; }
