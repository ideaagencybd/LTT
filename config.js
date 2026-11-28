// ============================================================================
// LTT BD SIMPLE — CONFIGURATION
// Paste your Supabase Project URL and anon public key below.
// ============================================================================

window.LTT_CONFIG = {
  // 1. Your Supabase Project URL (from Project Settings -> Data API)
  SUPABASE_URL: 'https://rnydvuvxavxxrzrixnam.supabase.co',

  // 2. Your Supabase anon public key (from Project Settings -> API Keys)
  SUPABASE_ANON_KEY: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJueWR2dXZ4YXZ4eHJ6cml4bmFtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTU4NTE0ODksImV4cCI6MjExMTQyNzQ4OX0.VDSJwGK2XdVjL-AdDIwffzicqaLSTYwvdQ3lQA-dlDI',

  // 3. Simple Admin Panel PIN (change this to any PIN you like)
  ADMIN_PIN: '2645',

  // 4. Default Street Map Tiles (OpenStreetMap — fast, clear street names worldwide)
  STREET_TILE_URL: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  STREET_ATTRIBUTION: '&copy; OpenStreetMap contributors',

  // 5. Optional Satellite Tiles (Esri free imagery)
  SATELLITE_TILE_URL: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',

  // 6. GPS update interval in seconds (20s = very responsive for small elderly groups)
  GPS_INTERVAL_SECONDS: 20
};
