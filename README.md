# Hospital Management System

## Structure
- `backend/schema.sql` — full MySQL schema (3NF, indexes, FKs, soft-delete, audit, RBAC)
- `backend/sample_data.sql` — dummy data
- `backend/server.js` + `package.json` — Express REST API
- `frontend/` — vanilla HTML/CSS/JS dashboard
- `docs/` — ER diagram, API reference, security guide

## Setup
```bash
# 1. Database
mysql -u root -p < backend/schema.sql
mysql -u root -p < backend/sample_data.sql

# 2. Backend
cd backend && npm install && npm start

# 3. Frontend
# open frontend/index.html in a browser
```
