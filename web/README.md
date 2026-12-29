# CricketPro Web

This folder is reserved for the React + Vite + Express + Socket.IO web application.

## Application scope
- Player registration and player voting
- Team allocation and captain assignment
- Live umpire scoring and ball-by-ball log
- Camera-assisted manual DRS review
- Real-time score/state updates

## Run locally
Requires Node.js 20+ and npm.

```bash
npm install
npm run dev
```

Open http://localhost:5173. The API and Socket.IO server use port 4000.

## Deployment note
This application includes an Express API and Socket.IO backend. GitHub Pages alone cannot host those services. Deploy the Node server to a Node-capable host (for example Render, Railway, or Fly.io), then configure the frontend to use that backend over HTTPS/WSS. Camera access also requires HTTPS outside localhost.

## Production readiness
The current build is an MVP. Voter-entered identifiers are not secure identity verification; scoring needs full cricket-rule validation; DRS is human-reviewed camera footage, not automated ball tracking. Add authentication, persistent database storage, authorization, rate limiting, audit logging, and backups before public tournament use.
