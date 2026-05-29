# ER Diagram (text)

```
 patients ─┬──< medical_records
           ├──< appointments >── doctors
           ├──< billing
           └──1 patient_auth ──< user_roles >── roles
 audit_logs (independent, references any table_name + record_id)
```

Cardinality
- patients (1) — (N) medical_records
- patients (1) — (N) appointments — (N) — (1) doctors
- patients (1) — (N) billing
- patients (1) — (1) patient_auth — (N) user_roles (N) — (1) roles
