-- Create tables for healthcare_migration database on Azure PostgreSQL
-- Updated to match the actual CSV structure

-- Patients table (matches: id,name,date_of_birth,gender)
CREATE TABLE patients (
    id INTEGER PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(10) NOT NULL
);

-- Doctors table (matches: id,name,specialty)
CREATE TABLE doctors (
    id INTEGER PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    specialty VARCHAR(100) NOT NULL
);

-- Appointments table (matches: id,patient_id,doctor_id,appointment_date,reason)
CREATE TABLE appointments (
    id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    doctor_id INTEGER NOT NULL,
    appointment_date DATE NOT NULL,
    reason TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- Prescriptions table (matches: id,appointment_id,medication,dosage,instructions)
CREATE TABLE prescriptions (
    id INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL,
    medication VARCHAR(255) NOT NULL,
    dosage VARCHAR(100) NOT NULL,
    instructions TEXT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);
