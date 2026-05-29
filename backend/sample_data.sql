USE hospital;

-- Roles
INSERT INTO roles (role_name) VALUES ('admin'),('doctor'),('nurse'),('receptionist'),('patient');

-- Doctors
INSERT INTO doctors (doctor_name, specialization, phone, email, department, experience_years, availability_status) VALUES
('Dr. Ananya Sen','Cardiology','9876500001','ananya@hms.com','Cardiology',12,'Available'),
('Dr. Rahul Verma','Orthopedics','9876500002','rahul@hms.com','Orthopedics',8,'Busy'),
('Dr. Meera Iyer','Pediatrics','9876500003','meera@hms.com','Pediatrics',6,'Available');

-- Patients
INSERT INTO patients
(full_name,gender,date_of_birth,blood_group,phone_number,email,emergency_contact,address_line,block_name,road,post_office,district,state,country,zip_code,aadhaar_id,marital_status,occupation)
VALUES
('Arjun Mehta','Male','1992-04-15','O+','9123450001','arjun@example.com','9123450099','12 Lotus Apt','B','MG Road','Koramangala','Bangalore','Karnataka','India','560034','123412341234','Married','Engineer'),
('Priya Sharma','Female','1998-09-22','A+','9123450002','priya@example.com','9123450098','45 Rose Villa','A','Park Street','Salt Lake','Kolkata','West Bengal','India','700064','234523452345','Single','Designer'),
('Karan Patel','Male','1985-01-10','B+','9123450003','karan@example.com','9123450097','7 Tulip Heights','C','Ring Road','Navrangpura','Ahmedabad','Gujarat','India','380009','345634563456','Married','Businessman');

-- Medical Records
INSERT INTO medical_records (patient_id,height_cm,weight_kg,allergies,existing_diseases,current_medications,blood_pressure,sugar_level,diagnosis,doctor_notes,treatment_plan,admission_date)
VALUES
(1,175.5,72.0,'Penicillin','Hypertension','Amlodipine 5mg','130/85','110','Mild Hypertension','Monitor BP weekly','Lifestyle change + medication','2026-05-20'),
(2,162.0,55.5,'None','Asthma','Inhaler','118/76','95','Allergic Asthma','Use inhaler as needed','Avoid dust exposure','2026-05-22'),
(3,180.0,88.0,'Dust','Diabetes Type 2','Metformin 500mg','140/90','165','Diabetes + BP','Diet control crucial','Insulin if not controlled','2026-05-25');

-- Appointments
INSERT INTO appointments (patient_id,doctor_id,appointment_date,appointment_time,department,status,remarks) VALUES
(1,1,'2026-06-01','10:30:00','Cardiology','Pending','Routine checkup'),
(2,3,'2026-06-02','11:00:00','Pediatrics','Completed','Asthma follow-up'),
(3,2,'2026-06-03','15:00:00','Orthopedics','Pending','Knee pain consultation');

-- Diagnostics
INSERT INTO diagnostics (patient_id,doctor_id,diagnosis_date,diagnosis_summary,symptoms,treatment_plan,notes,status) VALUES
(1,1,'2026-05-29','Hypertension diagnosis','Headache and elevated blood pressure','Monitor BP, continue medication','Initial evaluation','Open'),
(2,3,'2026-05-29','Asthma follow-up','Wheezing and shortness of breath','Continue inhaler therapy','Stable after review','Under Treatment'),
(3,2,'2026-05-29','Diabetes assessment','Fatigue and elevated sugar','Start insulin monitoring','Need nutrition review','Open');

-- Billing
INSERT INTO billing (patient_id,consultation_fee,medicine_cost,diagnostic_charges,room_charges,payment_status,payment_method) VALUES
(1,500,1200,800,0,'Paid','UPI'),
(2,400,300,0,0,'Paid','Card'),
(3,600,2500,1500,3000,'Pending','Insurance');

-- Patient auth (passwords are bcrypt-hashed placeholders)
INSERT INTO patient_auth (patient_id,username,password_hash) VALUES
(1,'arjun92','$2b$10$abcdefghijklmnopqrstuv'),
(2,'priya98','$2b$10$abcdefghijklmnopqrstuv');

INSERT INTO user_roles (auth_id, role_id) VALUES (1,5),(2,5);
