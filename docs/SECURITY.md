# Healthcare DB — Best Practices

1. **Encrypt data at rest** (MySQL TDE / disk-level LUKS) and **in transit** (TLS).
2. **Hash passwords** with bcrypt/argon2 — never store plaintext (see `patient_auth.password_hash`).
3. **Role-Based Access Control** via `roles` + `user_roles`.
4. **Least-privilege DB users**: separate accounts for app, reporting, backup.
5. **Soft delete** (`is_deleted` flag) preserves data for legal/audit retention.
6. **Audit logs** (`audit_logs`) record INSERT/UPDATE/DELETE/LOGIN with IP + JSON details.
7. **PII / PHI compliance**: HIPAA / GDPR / India DPDP — mask Aadhaar in non-admin views.
8. **Indexes** on common search columns (name, phone, district, date, status).
9. **Backups**: nightly logical (mysqldump) + weekly physical snapshots, off-site.
10. **Scalability**: read replicas, partition `audit_logs` by month, use connection pooling.
11. **Parameterized queries** only — never string-concatenate SQL (prevents injection).
12. **Rate-limit** auth endpoints; enable MFA for staff accounts.
