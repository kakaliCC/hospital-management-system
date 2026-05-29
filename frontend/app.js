const API = 'http://localhost:4000/api';

document.querySelectorAll('[data-tab]').forEach(button => {
  button.onclick = () => {
    document.querySelectorAll('nav button,.tab').forEach(item => item.classList.remove('active'));
    const navButton = document.querySelector(`nav button[data-tab="${button.dataset.tab}"]`);
    if (navButton) navButton.classList.add('active');
    document.getElementById(button.dataset.tab)?.classList.add('active');
  };
});

async function load(path, tbody, cols) {
  try {
    const response = await fetch(API + path);
    if (!response.ok) throw new Error('Request failed');
    const data = await response.json();
    tbody.innerHTML = data.map(row =>
      '<tr>' + cols.map(col => `<td>${row[col] ?? ''}</td>`).join('') + '</tr>'
    ).join('');
  } catch (e) {
    tbody.innerHTML = `<tr><td colspan="${cols.length}">API/database not ready. Start the backend on :4000 and connect MySQL.</td></tr>`;
  }
}

async function populateDiagnosticsPatients() {
  const select = document.getElementById('diagnostics-patient-id');
  if (!select) return;

  try {
    const response = await fetch(API + '/patients');
    if (!response.ok) throw new Error('Request failed');
    const patients = await response.json();
    select.innerHTML = '<option value="">Select patient</option>' + patients.map(patient =>
      `<option value="${patient.patient_id}">${patient.patient_id} - ${patient.full_name}</option>`
    ).join('');
  } catch (e) {
    select.innerHTML = '<option value="">Patients unavailable</option>';
  }
}

async function populateDiagnosticsDoctors() {
  const select = document.getElementById('diagnostics-doctor-id');
  if (!select) return;

  try {
    const response = await fetch(API + '/doctors');
    if (!response.ok) throw new Error('Request failed');
    const doctors = await response.json();
    select.innerHTML = '<option value="">Select doctor</option>' + doctors.map(doctor =>
      `<option value="${doctor.doctor_id}">${doctor.doctor_id} - ${doctor.doctor_name}</option>`
    ).join('');
  } catch (e) {
    select.innerHTML = '<option value="">Doctors unavailable</option>';
  }
}

const tb = id => document.querySelector('#' + id + ' tbody');

async function refresh() {
  await populateDiagnosticsPatients();
  await populateDiagnosticsDoctors();
  load('/patients', tb('patients-table'), ['patient_id','full_name','gender','date_of_birth','phone_number','district']);
  load('/doctors', tb('doctors-table'), ['doctor_id','doctor_name','specialization','department','availability_status']);
  load('/appointments', tb('appointments-table'), ['appointment_id','patient_name','doctor_name','appointment_date','appointment_time','status']);
  load('/diagnostics', tb('diagnostics-table'), ['diagnosis_id','patient_name','doctor_name','diagnosis_date','diagnosis_summary','status']);
  load('/billing', tb('billing-table'), ['bill_id','patient_id','total_amount','payment_status','payment_method','billing_date']);
}
refresh();

document.getElementById('patient-form').onsubmit = async event => {
  event.preventDefault();
  const body = Object.fromEntries(new FormData(event.target));
  await fetch(API + '/patients', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  event.target.reset();
  refresh();
};

document.getElementById('diagnostics-form').onsubmit = async event => {
  event.preventDefault();
  const body = Object.fromEntries(new FormData(event.target));
  await fetch(API + '/diagnostics', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  event.target.reset();
  refresh();
};
