# API-Ready Schema

Base URL: `http://localhost:4000/api`

| Method | Path                | Description           |
|--------|---------------------|-----------------------|
| GET    | /patients           | List active patients  |
| POST   | /patients           | Create patient        |
| DELETE | /patients/:id       | Soft-delete patient   |
| GET    | /doctors            | List doctors          |
| GET    | /appointments       | List appointments (joined with patient + doctor) |
| GET    | /billing            | List bills            |

All responses are JSON. Add JWT auth in production.
