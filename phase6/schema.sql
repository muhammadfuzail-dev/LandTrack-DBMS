-- ==========================================
-- LandTrack-DBMS Physical Schema (Phase 6)
-- ==========================================

-- Drop tables if they exist (Clean start)
DROP TABLE IF EXISTS LandTaxPayment CASCADE;
DROP TABLE IF EXISTS LandTaxAssessment CASCADE;
DROP TABLE IF EXISTS Appeal CASCADE;
DROP TABLE IF EXISTS CourtCase CASCADE;
DROP TABLE IF EXISTS InheritanceClaim CASCADE;
DROP TABLE IF EXISTS Objection CASCADE;
DROP TABLE IF EXISTS LandInspection CASCADE;
DROP TABLE IF EXISTS OfficerAssignment CASCADE;
DROP TABLE IF EXISTS DocumentVerification CASCADE;
DROP TABLE IF EXISTS MutationDocument CASCADE;
DROP TABLE IF EXISTS RegistryDeed CASCADE;
DROP TABLE IF EXISTS MutationStage CASCADE;
DROP TABLE IF EXISTS Mutation CASCADE;
DROP TABLE IF EXISTS MutationType CASCADE;
DROP TABLE IF EXISTS RevenueOfficer CASCADE;
DROP TABLE IF EXISTS OwnershipAudit CASCADE;
DROP TABLE IF EXISTS OwnershipShare CASCADE;
DROP TABLE IF EXISTS LandRecordEntry CASCADE;
DROP TABLE IF EXISTS LandRecord CASCADE;
DROP TABLE IF EXISTS Plot CASCADE;
DROP TABLE IF EXISTS Mauza CASCADE;
DROP TABLE IF EXISTS Tehsil CASCADE;
DROP TABLE IF EXISTS District CASCADE;
DROP TABLE IF EXISTS LandClass CASCADE;
DROP TABLE IF EXISTS Person CASCADE;

-- A. Location & Land
CREATE TABLE District (
    district_id SERIAL PRIMARY KEY,
    district_name VARCHAR(100) NOT NULL,
    district_code VARCHAR(10) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Tehsil (
    tehsil_id SERIAL PRIMARY KEY,
    district_id INT NOT NULL REFERENCES District(district_id) ON DELETE RESTRICT,
    tehsil_name VARCHAR(100) NOT NULL,
    tehsil_code VARCHAR(10) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Mauza (
    mauza_id SERIAL PRIMARY KEY,
    tehsil_id INT NOT NULL REFERENCES Tehsil(tehsil_id) ON DELETE RESTRICT,
    mauza_name VARCHAR(100) NOT NULL,
    hadbast_number VARCHAR(20) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE LandClass (
    land_class_id SERIAL PRIMARY KEY,
    class_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE Plot (
    plot_id SERIAL PRIMARY KEY,
    mauza_id INT NOT NULL REFERENCES Mauza(mauza_id) ON DELETE RESTRICT,
    land_class_id INT NOT NULL REFERENCES LandClass(land_class_id) ON DELETE RESTRICT,
    parent_plot_id INT REFERENCES Plot(plot_id) ON DELETE SET NULL,
    khasra_number VARCHAR(30) NOT NULL,
    area NUMERIC(12,4) NOT NULL CHECK (area > 0),
    unit VARCHAR(10) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_parent_not_self CHECK (parent_plot_id != plot_id)
);

-- B. People & Ownership
CREATE TABLE Person (
    person_id SERIAL PRIMARY KEY,
    cnic VARCHAR(15) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE,
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE OwnershipShare (
    share_id SERIAL PRIMARY KEY,
    plot_id INT NOT NULL REFERENCES Plot(plot_id) ON DELETE CASCADE,
    person_id INT NOT NULL REFERENCES Person(person_id) ON DELETE RESTRICT,
    share_percent NUMERIC(5,2) NOT NULL CHECK (share_percent > 0 AND share_percent <= 100),
    UNIQUE(plot_id, person_id)
);

CREATE TABLE OwnershipAudit (
    audit_id SERIAL PRIMARY KEY,
    plot_id INT NOT NULL REFERENCES Plot(plot_id) ON DELETE CASCADE,
    person_id INT NOT NULL REFERENCES Person(person_id) ON DELETE RESTRICT,
    action_type VARCHAR(20) NOT NULL,
    old_share_percent NUMERIC(5,2),
    new_share_percent NUMERIC(5,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE LandRecord (
    record_id SERIAL PRIMARY KEY,
    plot_id INT NOT NULL REFERENCES Plot(plot_id) ON DELETE CASCADE,
    record_type VARCHAR(50) NOT NULL,
    record_date DATE NOT NULL,
    period_start DATE,
    period_end DATE,
    record_status VARCHAR(20) NOT NULL
);

CREATE TABLE LandRecordEntry (
    entry_id SERIAL PRIMARY KEY,
    record_id INT NOT NULL REFERENCES LandRecord(record_id) ON DELETE CASCADE,
    person_id INT REFERENCES Person(person_id) ON DELETE SET NULL,
    entry_type VARCHAR(50) NOT NULL,
    text TEXT NOT NULL,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- C. Mutation Management
CREATE TABLE MutationType (
    mutation_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE RevenueOfficer (
    officer_id SERIAL PRIMARY KEY,
    person_id INT UNIQUE NOT NULL REFERENCES Person(person_id) ON DELETE RESTRICT,
    officer_number VARCHAR(30) UNIQUE NOT NULL,
    officer_type VARCHAR(50) NOT NULL,
    supervisor_officer_id INT REFERENCES RevenueOfficer(officer_id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE Mutation (
    mutation_id SERIAL PRIMARY KEY,
    mutation_type_id INT NOT NULL REFERENCES MutationType(mutation_type_id) ON DELETE RESTRICT,
    plot_id INT NOT NULL REFERENCES Plot(plot_id) ON DELETE RESTRICT,
    applicant_person_id INT NOT NULL REFERENCES Person(person_id) ON DELETE RESTRICT,
    sub_tehsildar_officer_id INT REFERENCES RevenueOfficer(officer_id) ON DELETE SET NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    mutation_status VARCHAR(20) DEFAULT 'Pending' CHECK (mutation_status IN ('Pending', 'In Progress', 'Approved', 'Rejected')),
    remarks TEXT
);

CREATE TABLE MutationStage (
    stage_id SERIAL PRIMARY KEY,
    mutation_id INT NOT NULL REFERENCES Mutation(mutation_id) ON DELETE CASCADE,
    stage_name VARCHAR(50) NOT NULL,
    stage_status VARCHAR(20) NOT NULL CHECK (stage_status IN ('Pending', 'In Progress', 'Completed', 'Failed')),
    assigned_officer_id INT REFERENCES RevenueOfficer(officer_id) ON DELETE SET NULL,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    remarks TEXT
);

CREATE TABLE RegistryDeed (
    deed_id SERIAL PRIMARY KEY,
    mutation_id INT UNIQUE NOT NULL REFERENCES Mutation(mutation_id) ON DELETE CASCADE,
    deed_number VARCHAR(50) UNIQUE NOT NULL,
    registration_date DATE NOT NULL,
    deed_value NUMERIC(12,2),
    text TEXT
);

CREATE TABLE MutationDocument (
    document_id SERIAL PRIMARY KEY,
    mutation_id INT NOT NULL REFERENCES Mutation(mutation_id) ON DELETE CASCADE,
    document_type VARCHAR(50) NOT NULL,
    document_reference VARCHAR(200),
    is_required BOOLEAN DEFAULT TRUE,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE DocumentVerification (
    verification_id SERIAL PRIMARY KEY,
    document_id INT NOT NULL REFERENCES MutationDocument(document_id) ON DELETE CASCADE,
    officer_id INT NOT NULL REFERENCES RevenueOfficer(officer_id) ON DELETE RESTRICT,
    verification_status VARCHAR(20) NOT NULL CHECK (verification_status IN ('Pending', 'Verified', 'Rejected')),
    verified_at TIMESTAMP,
    remarks TEXT
);

-- D. Officers & Inspections
CREATE TABLE OfficerAssignment (
    assignment_id SERIAL PRIMARY KEY,
    officer_id INT NOT NULL REFERENCES RevenueOfficer(officer_id) ON DELETE CASCADE,
    mauza_id INT NOT NULL REFERENCES Mauza(mauza_id) ON DELETE RESTRICT,
    authority_scope VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE
);

CREATE TABLE LandInspection (
    inspection_id SERIAL PRIMARY KEY,
    plot_id INT NOT NULL REFERENCES Plot(plot_id) ON DELETE CASCADE,
    officer_id INT NOT NULL REFERENCES RevenueOfficer(officer_id) ON DELETE RESTRICT,
    inspection_date DATE NOT NULL,
    findings TEXT,
    inspection_status VARCHAR(20) NOT NULL
);

-- E. Disputes & Finance
CREATE TABLE Objection (
    objection_id SERIAL PRIMARY KEY,
    mutation_id INT NOT NULL REFERENCES Mutation(mutation_id) ON DELETE CASCADE,
    filed_by_person_id INT NOT NULL REFERENCES Person(person_id) ON DELETE RESTRICT,
    filed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reason TEXT NOT NULL,
    objection_status VARCHAR(20) DEFAULT 'Open' CHECK (objection_status IN ('Open', 'Resolved', 'Dismissed')),
    resolved_at TIMESTAMP
);

CREATE TABLE InheritanceClaim (
    claim_id SERIAL PRIMARY KEY,
    mutation_id INT NOT NULL REFERENCES Mutation(mutation_id) ON DELETE CASCADE,
    claimant_person_id INT NOT NULL REFERENCES Person(person_id) ON DELETE RESTRICT,
    inheritance_shares NUMERIC(5,2) NOT NULL,
    claim_status VARCHAR(20) NOT NULL
);

CREATE TABLE CourtCase (
    case_id SERIAL PRIMARY KEY,
    objection_id INT REFERENCES Objection(objection_id) ON DELETE SET NULL,
    mutation_id INT NOT NULL REFERENCES Mutation(mutation_id) ON DELETE CASCADE,
    case_number VARCHAR(50) UNIQUE NOT NULL,
    court_name VARCHAR(100) NOT NULL,
    case_status VARCHAR(20) NOT NULL
);

CREATE TABLE Appeal (
    appeal_id SERIAL PRIMARY KEY,
    court_case_id INT NOT NULL REFERENCES CourtCase(case_id) ON DELETE CASCADE,
    filed_by_person_id INT NOT NULL REFERENCES Person(person_id) ON DELETE RESTRICT,
    filed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    appeal_reason TEXT NOT NULL,
    appeal_status VARCHAR(20) NOT NULL,
    decision_date DATE
);

CREATE TABLE LandTaxAssessment (
    assessment_id SERIAL PRIMARY KEY,
    plot_id INT NOT NULL REFERENCES Plot(plot_id) ON DELETE CASCADE,
    assessment_year INT NOT NULL,
    total_amount NUMERIC(12,2) NOT NULL CHECK (total_amount >= 0),
    outstanding_balance NUMERIC(12,2) NOT NULL CHECK (outstanding_balance >= 0),
    assessment_status VARCHAR(20) NOT NULL,
    UNIQUE(plot_id, assessment_year)
);

CREATE TABLE LandTaxPayment (
    payment_id SERIAL PRIMARY KEY,
    assessment_id INT NOT NULL REFERENCES LandTaxAssessment(assessment_id) ON DELETE CASCADE,
    receipt_number VARCHAR(50) UNIQUE NOT NULL,
    payment_amount NUMERIC(12,2) NOT NULL CHECK (payment_amount > 0),
    payment_date DATE NOT NULL,
    payment_method VARCHAR(30) NOT NULL
);
