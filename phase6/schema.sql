-- LandTrack Lite | Phase 6 | PostgreSQL schema
-- Academic prototype. Run in a NEW database named landtrack_lite.
-- This script drops only the 15 LandTrack Lite tables listed below.

DROP TABLE IF EXISTS tax_payment CASCADE;
DROP TABLE IF EXISTS tax_assessment CASCADE;
DROP TABLE IF EXISTS objection CASCADE;
DROP TABLE IF EXISTS mutation_stage CASCADE;
DROP TABLE IF EXISTS mutation_document CASCADE;
DROP TABLE IF EXISTS mutation CASCADE;
DROP TABLE IF EXISTS mutation_type CASCADE;
DROP TABLE IF EXISTS revenue_officer CASCADE;
DROP TABLE IF EXISTS ownership_share CASCADE;
DROP TABLE IF EXISTS plot CASCADE;
DROP TABLE IF EXISTS land_class CASCADE;
DROP TABLE IF EXISTS person CASCADE;
DROP TABLE IF EXISTS mauza CASCADE;
DROP TABLE IF EXISTS tehsil CASCADE;
DROP TABLE IF EXISTS district CASCADE;

CREATE TABLE district (
    district_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    district_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE tehsil (
    tehsil_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES district(district_id) ON DELETE RESTRICT,
    tehsil_name VARCHAR(80) NOT NULL,
    UNIQUE (district_id, tehsil_name)
);

CREATE TABLE mauza (
    mauza_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tehsil_id INTEGER NOT NULL REFERENCES tehsil(tehsil_id) ON DELETE RESTRICT,
    mauza_name VARCHAR(80) NOT NULL,
    hadbast_no VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE land_class (
    land_class_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_name VARCHAR(40) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE person (
    person_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cnic VARCHAR(15) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE
);

CREATE TABLE revenue_officer (
    officer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    officer_name VARCHAR(100) NOT NULL,
    designation VARCHAR(40) NOT NULL,
    mauza_id INTEGER NOT NULL REFERENCES mauza(mauza_id) ON DELETE RESTRICT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE plot (
    plot_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mauza_id INTEGER NOT NULL REFERENCES mauza(mauza_id) ON DELETE RESTRICT,
    land_class_id INTEGER NOT NULL REFERENCES land_class(land_class_id) ON DELETE RESTRICT,
    khasra_no VARCHAR(30) NOT NULL,
    area_kanal NUMERIC(10,2) NOT NULL CHECK (area_kanal > 0),
    UNIQUE (mauza_id, khasra_no)
);

CREATE TABLE ownership_share (
    ownership_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plot_id INTEGER NOT NULL REFERENCES plot(plot_id) ON DELETE CASCADE,
    person_id INTEGER NOT NULL REFERENCES person(person_id) ON DELETE RESTRICT,
    share_percent NUMERIC(5,2) NOT NULL CHECK (share_percent > 0 AND share_percent <= 100),
    UNIQUE (plot_id, person_id)
);

CREATE TABLE mutation_type (
    mutation_type_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_name VARCHAR(30) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE mutation (
    mutation_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plot_id INTEGER NOT NULL REFERENCES plot(plot_id) ON DELETE RESTRICT,
    mutation_type_id INTEGER NOT NULL REFERENCES mutation_type(mutation_type_id) ON DELETE RESTRICT,
    applicant_id INTEGER NOT NULL REFERENCES person(person_id) ON DELETE RESTRICT,
    from_person_id INTEGER REFERENCES person(person_id) ON DELETE RESTRICT,
    to_person_id INTEGER REFERENCES person(person_id) ON DELETE RESTRICT,
    officer_id INTEGER REFERENCES revenue_officer(officer_id) ON DELETE SET NULL,
    requested_share NUMERIC(5,2) CHECK (requested_share > 0 AND requested_share <= 100),
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending','In Progress','Approved','Rejected')),
    remarks TEXT,
    CHECK (from_person_id IS NULL OR to_person_id IS NULL OR from_person_id <> to_person_id)
);

CREATE TABLE mutation_document (
    document_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mutation_id INTEGER NOT NULL REFERENCES mutation(mutation_id) ON DELETE CASCADE,
    document_type VARCHAR(50) NOT NULL,
    reference_no VARCHAR(60),
    verification_status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (verification_status IN ('Pending','Verified','Rejected'))
);

CREATE TABLE mutation_stage (
    stage_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mutation_id INTEGER NOT NULL REFERENCES mutation(mutation_id) ON DELETE CASCADE,
    stage_name VARCHAR(50) NOT NULL,
    stage_status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (stage_status IN ('Pending','In Progress','Completed','Rejected')),
    officer_id INTEGER REFERENCES revenue_officer(officer_id) ON DELETE SET NULL,
    stage_date DATE DEFAULT CURRENT_DATE
);

CREATE TABLE objection (
    objection_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mutation_id INTEGER NOT NULL REFERENCES mutation(mutation_id) ON DELETE CASCADE,
    filed_by INTEGER NOT NULL REFERENCES person(person_id) ON DELETE RESTRICT,
    reason TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Open'
        CHECK (status IN ('Open','Resolved','Dismissed')),
    filed_on DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE tax_assessment (
    assessment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plot_id INTEGER NOT NULL REFERENCES plot(plot_id) ON DELETE CASCADE,
    tax_year INTEGER NOT NULL CHECK (tax_year >= 2000),
    assessed_amount NUMERIC(12,2) NOT NULL CHECK (assessed_amount >= 0),
    UNIQUE (plot_id, tax_year)
);

CREATE TABLE tax_payment (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assessment_id INTEGER NOT NULL REFERENCES tax_assessment(assessment_id) ON DELETE CASCADE,
    receipt_no VARCHAR(40) NOT NULL UNIQUE,
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0)
);

-- End of schema: exactly 15 tables.
