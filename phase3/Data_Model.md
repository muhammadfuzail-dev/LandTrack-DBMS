# Phase 3 — Entities, Attributes and Relationships

The database contains 15 entities. `PK` means primary key; `FK` means foreign key. Unless marked nullable, attributes are `NOT NULL` where shown in the SQL DDL. The executable source of truth for exact constraints is `phase6/schema.sql`.

## 1. Entity and attribute list

| Entity | Attributes (type; key; nullability; uniqueness) |
|---|---|
| District | district_id INTEGER PK NOT NULL; district_name VARCHAR(80) NOT NULL UNIQUE |
| Tehsil | tehsil_id INTEGER PK NOT NULL; district_id INTEGER FK NOT NULL; tehsil_name VARCHAR(80) NOT NULL; UNIQUE(district_id, tehsil_name) |
| Mauza | mauza_id INTEGER PK NOT NULL; tehsil_id INTEGER FK NOT NULL; mauza_name VARCHAR(80) NOT NULL; hadbast_no VARCHAR(20) NOT NULL UNIQUE |
| LandClass | land_class_id INTEGER PK NOT NULL; class_name VARCHAR(40) NOT NULL UNIQUE; description TEXT NULL |
| Person | person_id INTEGER PK NOT NULL; cnic VARCHAR(15) NOT NULL UNIQUE; full_name VARCHAR(100) NOT NULL; phone VARCHAR(20) NULL; email VARCHAR(100) NULL UNIQUE |
| RevenueOfficer | officer_id INTEGER PK NOT NULL; officer_name VARCHAR(100) NOT NULL; designation VARCHAR(40) NOT NULL; mauza_id INTEGER FK NOT NULL; is_active BOOLEAN NOT NULL DEFAULT TRUE |
| Plot | plot_id INTEGER PK NOT NULL; mauza_id INTEGER FK NOT NULL; land_class_id INTEGER FK NOT NULL; khasra_no VARCHAR(30) NOT NULL; area_kanal NUMERIC(10,2) NOT NULL CHECK > 0; UNIQUE(mauza_id, khasra_no) |
| OwnershipShare | ownership_id INTEGER PK NOT NULL; plot_id INTEGER FK NOT NULL; person_id INTEGER FK NOT NULL; share_percent NUMERIC(5,2) NOT NULL CHECK > 0 AND <= 100; UNIQUE(plot_id, person_id) |
| MutationType | mutation_type_id INTEGER PK NOT NULL; type_name VARCHAR(30) NOT NULL UNIQUE; description TEXT NULL |
| Mutation | mutation_id INTEGER PK NOT NULL; plot_id INTEGER FK NOT NULL; mutation_type_id INTEGER FK NOT NULL; applicant_id INTEGER FK NOT NULL; from_person_id INTEGER FK NULL; to_person_id INTEGER FK NULL; officer_id INTEGER FK NULL; requested_share NUMERIC(5,2) NULL CHECK > 0 AND <= 100; application_date DATE NOT NULL DEFAULT CURRENT_DATE; status VARCHAR(20) NOT NULL DEFAULT 'Pending' with allowed values; remarks TEXT NULL |
| MutationDocument | document_id INTEGER PK NOT NULL; mutation_id INTEGER FK NOT NULL; document_type VARCHAR(50) NOT NULL; reference_no VARCHAR(60) NULL; verification_status VARCHAR(20) NOT NULL DEFAULT 'Pending' with allowed values |
| MutationStage | stage_id INTEGER PK NOT NULL; mutation_id INTEGER FK NOT NULL; stage_name VARCHAR(50) NOT NULL; stage_status VARCHAR(20) NOT NULL DEFAULT 'Pending' with allowed values; officer_id INTEGER FK NULL; stage_date DATE NULL DEFAULT CURRENT_DATE |
| Objection | objection_id INTEGER PK NOT NULL; mutation_id INTEGER FK NOT NULL; filed_by INTEGER FK NOT NULL; reason TEXT NOT NULL; status VARCHAR(20) NOT NULL DEFAULT 'Open' with allowed values; filed_on DATE NOT NULL DEFAULT CURRENT_DATE |
| TaxAssessment | assessment_id INTEGER PK NOT NULL; plot_id INTEGER FK NOT NULL; tax_year INTEGER NOT NULL CHECK >= 2000; assessed_amount NUMERIC(12,2) NOT NULL CHECK >= 0; UNIQUE(plot_id, tax_year) |
| TaxPayment | payment_id INTEGER PK NOT NULL; assessment_id INTEGER FK NOT NULL; receipt_no VARCHAR(40) NOT NULL UNIQUE; payment_date DATE NOT NULL DEFAULT CURRENT_DATE; amount NUMERIC(12,2) NOT NULL CHECK > 0 |

## 2. Relationships, cardinality and participation

| Relationship | Cardinality | Participation explanation |
|---|---|---|
| District — Tehsil | 1:N | Every Tehsil belongs to exactly one District; a District may have zero or many Tehsils. |
| Tehsil — Mauza | 1:N | Every Mauza belongs to exactly one Tehsil; a Tehsil may have zero or many Mauzas. |
| Mauza — Plot | 1:N | Every Plot belongs to one Mauza; a Mauza may contain zero or many Plots. |
| LandClass — Plot | 1:N | Every Plot has one LandClass; a LandClass may describe zero or many Plots. |
| Person — Plot through OwnershipShare | M:N | An OwnershipShare must reference one Person and one Plot; either may have multiple shares. |
| Mauza — RevenueOfficer | 1:N | Every RevenueOfficer is assigned to one Mauza in this simplified model; a Mauza may have multiple officers. |
| Plot — Mutation | 1:N | Every Mutation concerns one Plot; a Plot may have multiple mutation applications over time. |
| MutationType — Mutation | 1:N | Every Mutation has one type; a type may be used by many Mutations. |
| Person — Mutation as applicant | 1:N | Every Mutation has one applicant; a Person may submit many Mutations. |
| RevenueOfficer — Mutation | 1:N | A Mutation may have zero or one assigned officer; an officer may handle many Mutations. |
| Mutation — MutationDocument | 1:N | Every document belongs to one Mutation; a Mutation may have zero or many documents. |
| Mutation — MutationStage | 1:N | Every stage belongs to one Mutation; a Mutation may have zero or many stages. |
| Mutation — Objection | 1:N | Every objection belongs to one Mutation; a Mutation may have zero or many objections. |
| Person — Objection | 1:N | Every objection is filed by one Person; a Person may file many objections. |
| Plot — TaxAssessment | 1:N | Every assessment belongs to one Plot; a Plot may have assessments for multiple years. |
| TaxAssessment — TaxPayment | 1:N | Every payment belongs to one assessment; an assessment may have zero or many payments. |

## 3. Special attribute types
- **Weak entities:** No formal weak entity is used. Child records such as MutationDocument and MutationStage have their own surrogate primary keys, so they are not identified solely by a parent's key. Their existence is still dependent on a parent Mutation through a mandatory foreign key.
- **Composite attributes:** No composite attribute is stored as a single field. Names and addresses are kept at the simple level needed by this prototype.
- **Multivalued attributes:** A plot can have multiple owners. This is represented by separate OwnershipShare rows rather than a list of owners inside Plot.
- **Derived attributes:** A tax balance is derived as assessed_amount minus the sum of payments. It is calculated in `plot_tax_summary`, not stored as a second editable value.
- **Specialization/generalization:** No subtype hierarchy is used. Person records are shared by applicants, owners and people filing objections; RevenueOfficer is a separate entity because it has officer-specific attributes and responsibilities.

## 4. Business rules and enforcement

| # | Business rule | Enforcement |
|---|---|---|
| 1 | District names must be unique. | UNIQUE constraint |
| 2 | A Tehsil must reference an existing District. | NOT NULL + FOREIGN KEY |
| 3 | A plot's area must be greater than zero. | CHECK constraint |
| 4 | A Khasra number must be unique within its Mauza. | Composite UNIQUE constraint |
| 5 | A person can have only one ownership-share row per plot. | UNIQUE(plot_id, person_id) |
| 6 | Each ownership share must be greater than 0 and no more than 100 percent. | CHECK constraint |
| 7 | A mutation's source and destination persons cannot be the same. | CHECK constraint |
| 8 | Mutation status must be one of the defined statuses. | CHECK constraint |
| 9 | A document verification status must be from the allowed list. | CHECK constraint |
| 10 | A tax payment amount must be greater than zero. | CHECK constraint |
| 11 | A plot can have only one tax assessment per year. | UNIQUE(plot_id, tax_year) |
| 12 | A payment must reference an existing tax assessment. | NOT NULL + FOREIGN KEY |

**Known limitation:** The current Phase 6 schema checks each ownership share individually but does not yet enforce that all active shares for a plot total exactly 100%. That aggregate rule requires a carefully designed trigger or controlled transaction in Phase 8.
