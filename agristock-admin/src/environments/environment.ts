// Swapped for environment.prod.ts in a production build.
// Pointing this at the deployed API URL is the ONLY change needed to go from local to live.
export const environment = {
  production: false,
  apiBaseUrl: 'http://localhost:5116/api'
};
