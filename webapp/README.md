# CricketPro Web App

React + Vite frontend with Express and Socket.IO backend.

## Run locally

```bash
cd webapp
npm install
npm run dev
```

Open http://localhost:5173. Node.js 20+ is recommended.

## Deploy

Deploy this folder as a Node web service. Build command: `npm install && npm run build`. Start command: `npm start`. The server serves the built frontend and API from the same origin. GitHub Pages alone cannot run the Express API or Socket.IO server.

## Limitations

This is an MVP. Voting uses a voter-entered identifier, not verified identity. Scoring requires validation against your match rules. Camera DRS is manual video review, not automated Hawk-Eye. Use persistent database storage, authentication, role permissions, rate limiting, audit logs and backups before public production use.
