/** @type {import('next').NextConfig} */
const nextConfig = {
  experimental: {
    typedRoutes: true,
    serverActions: {
      allowedOrigins: [
        'silver-space-spork-4jvr4qxwx9q7hqpv7-3000.app.github.dev',
        'localhost:3000'
      ]
    }
  }
}

export default nextConfig
