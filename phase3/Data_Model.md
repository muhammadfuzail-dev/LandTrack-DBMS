
# LandTrack-DBMS — Phase 3: Structured Data Model

**Course:** Database Systems  
**Instructor:** Ahmad Hassan  
**Group:** LandTrack Team  
**Members:** Muhammad Fuzail (bcsf25m037), Hayan Ullah (bcsf25m056)  
**University:** PUCIT, University of the Punjab

---

## 1. Introduction

This document presents the structured data model for the Punjab Land Registry and Intiqal Management System. It defines all entities, their attributes, relationships, and business rules **before** drawing the ER diagram (Phase 4). This document serves as the blueprint for the final ERD and the PostgreSQL schema.

---

## 2. Entity-Attribute Table

### A. Location and Land Management

| Entity | Description | Attribute Name | Data Type | Key | Nullable | Unique |
|--------|-------------|----------------|-----------|-----|----------|--------|
| **District** | Top-level administrative unit | district_id | SERIAL | PK | No | Yes |
| | | district_name | VARCHAR(100) | - | No | No |
| | | district_code | VARCHAR(10) | - | No | Yes |
| | | created_at | TIMESTAMP | - | No | No |
| **Tehsil** | Sub-unit of a district | tehsil_id | SERIAL | PK | No | Yes |
| | | district_id | INT | FK | No | No |
| | | tehsil_name | VARCHAR(100) | - | No | No |
| | | tehsil_code | VARCHAR(10) | - | No | Yes |
| | | created_at | TIMESTAMP | - | No | No |
| **Mauza** | Village/estate within a tehsil | mauza_id | SERIAL | PK | No | Yes |
| | | tehsil_id | INT | FK | No | No |
| | | mauza_name | VARCHAR(100) | - | No | No |
| | | hadbast_number | VARCHAR(20) | - | No | Yes |
| | | created_at | TIMESTAMP | - | No | No |
| **LandClass** | Classification of land (agricultural, residential, etc.) | land_class_id | SERIAL | PK | No | Yes |
| | | class_name | VARCHAR(50) | - | No | Yes |
| | | description | TEXT | - | Yes | No |
| **Plot** | Land parcel | plot_id | SERIAL | PK | No | Yes |
| | | mauza_id | INT | FK | No | No |
| | | land_class_id | INT | FK | No | No |
| | | parent_plot_id | INT | FK | Yes | No |
| | | khasra_number | VARCHAR(30) | - | No | No (composite with mauza_id) |
| | | area | NUMERIC(12,4) | - | No | No |
| | | unit | VARCHAR(10) | - | No | No |
| | | created_at | TIMESTAMP | - | No | No |
| | | updated_at | TIMESTAMP | - | Yes | No |

### B. People and Ownership

| Entity | Description | Attribute Name | Data Type | Key | Nullable | Unique |
|--------|-------------|----------------|-----------|-----|----------|--------|
| **Person** | Individual citizen | person_id | SERIAL | PK | No | Yes |
| | | cnic | VARCHAR(15) | - | No | Yes |
| | | first_name | VARCHAR(50) | - | No | No |
| | | last_name | VARCHAR(50) | - | No | No |
| | | date_of_birth | DATE | - | Yes | No |
| | | email | VARCHAR(100) | - | Yes | Yes |
| | | created_at | TIMESTAMP | - | No | No |
| **OwnershipShare** | Fractional ownership of a plot by a person | share_id | SERIAL | PK | No | Yes |
| | | plot_id | INT | FK | No | No |
| | | person_id | INT | FK | No | No |
| | | share_percent | NUMERIC(5,2) | - | No | No (composite with plot_id, person_id) |
| **OwnershipAudit** | Historical log of ownership changes | audit_id | SERIAL | PK | No | Yes |
| | | plot_id | INT | FK | No | No |
| | | person_id | INT | FK | No | No |
| | | action_type | VARCHAR(20) | - | No | No |
| | | old_share_percent | NUMERIC(5,2) | - | Yes | No |
| | | new_share_percent | NUMERIC(5,2) | - | Yes | No |
| | | changed_at | TIMESTAMP | - | No | No |
| **LandRecord** | Official land record document | record_id | SERIAL | PK | No | Yes |
| | | plot_id | INT | FK | No | No |
| | | record_type | VARCHAR(50) | - | No | No |
| | | record_date | DATE | - | No | No |
| | | period_start | DATE | - | Yes | No |
| | | period_end | DATE | - | Yes | No |
| | | record_status | VARCHAR(20) | - | No | No |
| **LandRecordEntry** | Individual entry within a land record | entry_id | SERIAL | PK | No | Yes |
| | | record_id | INT | FK | No | No |
| | | person_id | INT | FK | Yes | No |
| | | entry_type | VARCHAR(50) | - | No | No |
| | | text | TEXT | - | No | No |
| | | recorded_at | TIMESTAMP | - | No | No |

### C. Mutation Management

| Entity | Description | Attribute Name | Data Type | Key | Nullable | Unique |
|--------|-------------|----------------|-----------|-----|----------|--------|
| **MutationType** | Type of mutation (sale, inheritance, gift, partition) | mutation_type_id | SERIAL | PK | No | Yes |
| | | type_name | VARCHAR(50) | - | No | Yes |
| | | description | TEXT | - | Yes | No |
| **Mutation** | Application for ownership change | mutation_id | SERIAL | PK | No | Yes |
| | | mutation_type_id | INT | FK | No | No |
| | | plot_id | INT | FK | No | No |
| | | applicant_person_id | INT | FK | No | No |
| | | sub_tehsildar_officer_id | INT | FK | Yes | No |
| | | submitted_at | TIMESTAMP | - | No | No |
| | | completed_at | TIMESTAMP | - | Yes | No |
| | | mutation_status | VARCHAR(20) | - | No | No |
| | | remarks | TEXT | - | Yes | No |
| **MutationStage** | Individual stage in mutation workflow | stage_id | SERIAL | PK | No | Yes |
| | | mutation_id | INT | FK | No | No |
| | | stage_name | VARCHAR(50) | - | No | No |
| | | stage_status | VARCHAR(20) | - | No | No |
| | | assigned_officer_id | INT | FK | Yes | No |
| | | started_at | TIMESTAMP | - | Yes | No |
| | | completed_at | TIMESTAMP | - | Yes | No |
| | | remarks | TEXT | - | Yes | No |
| **RegistryDeed** | Legal deed for land transaction | deed_id | SERIAL | PK | No | Yes |
| | | mutation_id | INT | FK | No | Yes |
| | | deed_number | VARCHAR(50) | - | No | Yes |
| | | registration_date | DATE | - | No | No |
| | | deed_value | NUMERIC(12,2) | - | Yes | No |
| | | text | TEXT | - | Yes | No |
| **MutationDocument** | Supporting document for mutation | document_id | SERIAL | PK | No | Yes |
| | | mutation_id | INT | FK | No | No |
| | | document_type | VARCHAR(50) | - | No | No |
| | | document_reference | VARCHAR(200) | - | Yes | No |
| | | is_required | BOOLEAN | - | No | No |
| | | uploaded_at | TIMESTAMP | - | No | No |
| **DocumentVerification** | Verification of a mutation document | verification_id | SERIAL | PK | No | Yes |
| | | document_id | INT | FK | No | No |
| | | officer_id | INT | FK | No | No |
| | | verification_status | VARCHAR(20) | - | No | No |
| | | verified_at | TIMESTAMP | - | Yes | No |
| | | remarks | TEXT | - | Yes | No |

### D. Revenue and Officer Management

| Entity | Description | Attribute Name | Data Type | Key | Nullable | Unique |
|--------|-------------|----------------|-----------|-----|----------|--------|
| **RevenueOfficer** | Government officer handling land matters | officer_id | SERIAL | PK | No | Yes |
| | | person_id | INT | FK | No | Yes |
| | | officer_number | VARCHAR(30) | - | No | Yes |
| | | officer_type | VARCHAR(50) | - | No | No |
| | | supervisor_officer_id | INT | FK | Yes | No |
| | | is_active | BOOLEAN | - | No | No |
| **OfficerAssignment** | Assignment of officer to a Mauza | assignment_id | SERIAL | PK | No | Yes |
| | | officer_id | INT | FK | No | No |
| | | mauza_id | INT | FK | No | No |
| | | authority_scope | VARCHAR(100) | - | No | No |
| | | start_date | DATE | - | No | No |
| | | end_date | DATE | - | Yes | No |
| **LandInspection** | Physical inspection of a plot | inspection_id | SERIAL | PK | No | Yes |
| | | plot_id | INT | FK | No | No |
| | | officer_id | INT | FK | No | No |
| | | inspection_date | DATE | - | No | No |
| | | findings | TEXT | - | Yes | No |
| | | inspection_status | VARCHAR(20) | - | No | No |

### E. Dispute and Financial Management

| Entity | Description | Attribute Name | Data Type | Key | Nullable | Unique |
|--------|-------------|----------------|-----------|-----|----------|--------|
| **Objection** | Objection filed against a mutation | objection_id | SERIAL | PK | No | Yes |
| | | mutation_id | INT | FK | No | No |
| | | filed_by_person_id | INT | FK | No | No |
| | | filed_at | TIMESTAMP | - | No | No |
| | | reason | TEXT | - | No | No |
| | | objection_status | VARCHAR(20) | - | No | No |
| | | resolved_at | TIMESTAMP | - | Yes | No |
| **InheritanceClaim** | Claim filed for inheritance | claim_id | SERIAL | PK | No | Yes |
| | | mutation_id | INT | FK | No | No |
| | | claimant_person_id | INT | FK | No | No |
| | | inheritance_shares | NUMERIC(5,2) | - | No | No |
| | | claim_status | VARCHAR(20) | - | No | No |
| **CourtCase** | Court case linked to objection/mutation | case_id | SERIAL | PK | No | Yes |
| | | objection_id | INT | FK | Yes | No |
| | | mutation_id | INT | FK | Yes | No |
| | | case_number | VARCHAR(50) | - | No | Yes |
| | | court_name | VARCHAR(100) | - | No | No |
| | | case_status | VARCHAR(20) | - | No | No |
| **Appeal** | Appeal against a court case decision | appeal_id | SERIAL | PK | No | Yes |
| | | court_case_id | INT | FK | No | No |
| | | filed_by_person_id | INT | FK | No | No |
| | | filed_at | TIMESTAMP | - | No | No |
| | | appeal_reason | TEXT | - | No | No |
| | | appeal_status | VARCHAR(20) | - | No | No |
| | | decision_date | DATE | - | Yes | No |
| **LandTaxAssessment** | Annual tax assessment for a plot | assessment_id | SERIAL | PK | No | Yes |
| | | plot_id | INT | FK | No | No |
| | | assessment_year | INT | - | No | No (composite with plot_id) |
| | | total_amount | NUMERIC(12,2) | - | No | No |
| | | outstanding_balance | NUMERIC(12,2) | - | No | No |
| | | assessment_status | VARCHAR(20) | - | No | No |
| **LandTaxPayment** | Payment against a tax assessment | payment_id | SERIAL | PK | No | Yes |
| | | assessment_id | INT | FK | No | No |
| | | receipt_number | VARCHAR(50) | - | No | Yes |
| | | payment_amount | NUMERIC(12,2) | - | No | No |
| | | payment_date | DATE | - | No | No |
| | | payment_method | VARCHAR(30) | - | No | No |

---

## 3. Relationships in Plain English

| # | Relationship | Description | Cardinality | Participation |
|---|--------------|-------------|-------------|---------------|
| 1 | District → Tehsil | One District contains many Tehsils; a Tehsil belongs to exactly one District. | 1:N | Total on Tehsil side |
| 2 | Tehsil → Mauza | One Tehsil contains many Mauzas; a Mauza belongs to exactly one Tehsil. | 1:N | Total on Mauza side |
| 3 | Mauza → Plot | One Mauza contains many Plots; a Plot belongs to exactly one Mauza. | 1:N | Total on Plot side |
| 4 | LandClass → Plot | One LandClass categorizes many Plots; a Plot has exactly one LandClass. | 1:N | Total on Plot side |
| 5 | Plot → Plot (self) | One Plot may have many sub-plots; a sub-plot belongs to at most one parent Plot. | 1:N (recursive) | Partial on parent side |
| 6 | Person → OwnershipShare | One Person may have many OwnershipShares; an OwnershipShare belongs to exactly one Person. | 1:N | Total on Share side |
| 7 | Plot → OwnershipShare | One Plot has many OwnershipShares; an OwnershipShare belongs to exactly one Plot. | 1:N | Total on Share side |
| 8 | Plot → LandRecord | One Plot can have many LandRecords; a LandRecord belongs to exactly one Plot. | 1:N | Total on Record side |
| 9 | LandRecord → LandRecordEntry | One LandRecord has many Entries; an Entry belongs to exactly one LandRecord. | 1:N | Total on Entry side |
| 10 | Person → LandRecordEntry | One Person may be linked to many Entries; an Entry may be linked to at most one Person. | 1:N | Partial on Entry side |
| 11 | MutationType → Mutation | One MutationType classifies many Mutations; a Mutation has exactly one MutationType. | 1:N | Total on Mutation side |
| 12 | Plot → Mutation | One Plot can have many Mutations; a Mutation belongs to exactly one Plot. | 1:N | Total on Mutation side |
| 13 | Person → Mutation (applicant) | One Person can file many Mutations; a Mutation has exactly one applicant. | 1:N | Total on Mutation side |
| 14 | RevenueOfficer → Mutation (sub-tehsildar) | One Officer can handle many Mutations; a Mutation may be assigned to at most one Officer. | 1:N | Partial on Mutation side |
| 15 | Mutation → MutationStage | One Mutation has many Stages; a Stage belongs to exactly one Mutation. | 1:N | Total on Stage side |
| 16 | RevenueOfficer → MutationStage | One Officer may be assigned many Stages; a Stage may be assigned to at most one Officer. | 1:N | Partial on Stage side |
| 17 | Mutation → RegistryDeed | One Mutation results in at most one Deed; a Deed belongs to exactly one Mutation. | 1:1 | Total on Deed side |
| 18 | Mutation → MutationDocument | One Mutation has many Documents; a Document belongs to exactly one Mutation. | 1:N | Total on Document side |
| 19 | MutationDocument → DocumentVerification | One Document may have many Verifications; a Verification belongs to exactly one Document. | 1:N | Total on Verification side |
| 20 | RevenueOfficer → DocumentVerification | One Officer may verify many Documents; a Verification is done by exactly one Officer. | 1:N | Total on Verification side |
| 21 | Person → RevenueOfficer | One Person can be at most one Officer; an Officer is exactly one Person. | 1:1 | Total on Officer side |
| 22 | RevenueOfficer → RevenueOfficer (self) | One Officer may supervise many Officers; an Officer has at most one supervisor. | 1:N (recursive) | Partial on supervisor side |
| 23 | RevenueOfficer + Mauza → OfficerAssignment | Many Officers can be assigned to many Mauzas; resolved via OfficerAssignment. | M:N | - |
| 24 | Plot + RevenueOfficer → LandInspection | One Plot may have many Inspections; one Officer may conduct many Inspections. | M:N (via Inspection) | - |
| 25 | Mutation → Objection | One Mutation may have many Objections; an Objection belongs to exactly one Mutation. | 1:N | Total on Objection side |
| 26 | Person → Objection | One Person may file many Objections; an Objection is filed by exactly one Person. | 1:N | Total on Objection side |
| 27 | Mutation → InheritanceClaim | One Mutation may have many Claims; a Claim belongs to exactly one Mutation. | 1:N | Total on Claim side |
| 28 | Person → InheritanceClaim | One Person may file many Claims; a Claim is filed by exactly one Person. | 1:N | Total on Claim side |
| 29 | Objection → CourtCase | One Objection may lead to at most one CourtCase; a CourtCase relates to exactly one Objection. | 1:1 | Partial on CourtCase side |
| 30 | Mutation → CourtCase | One Mutation may be linked to many CourtCases; a CourtCase relates to exactly one Mutation. | 1:N | Total on CourtCase side |
| 31 | CourtCase → Appeal | One CourtCase may have many Appeals; an Appeal belongs to exactly one CourtCase. | 1:N | Total on Appeal side |
| 32 | Person → Appeal | One Person may file many Appeals; an Appeal is filed by exactly one Person. | 1:N | Total on Appeal side |
| 33 | Plot → LandTaxAssessment | One Plot may have many Assessments; an Assessment belongs to exactly one Plot. | 1:N | Total on Assessment side |
| 34 | LandTaxAssessment → LandTaxPayment | One Assessment may have many Payments; a Payment belongs to exactly one Assessment. | 1:N | Total on Payment side |

---

## 4. Special Attributes

### 4.1 Weak Entities

A weak entity cannot exist without its parent entity; it has a partial key.

| Weak Entity | Owner Entity | Partial Key | Why Weak? |
|-------------|--------------|-------------|-----------|
| **MutationStage** | Mutation | stage_name | A stage cannot exist without a mutation |
| **DocumentVerification** | MutationDocument | verification_status + verified_at | Cannot exist without a document |
| **LandRecordEntry** | LandRecord | entry_type + text | Cannot exist without a record |
| **OwnershipAudit** | Plot + Person | action_type + changed_at | Audit log only exists for a plot/person |
| **LandTaxPayment** | LandTaxAssessment | receipt_number | Payment only exists against an assessment |

### 4.2 Composite Attributes

| Composite Attribute | Components | Where It Exists |
|---------------------|------------|-----------------|
| **Person Name** | first_name + last_name | Person table |
| **Address** | district + tehsil + mauza (via FK chain) | Plot table (via mauza_id) |
| **Mutation Period** | submitted_at + completed_at | Mutation table |

### 4.3 Multivalued Attributes

| Multivalued Attribute | Current Resolution | Notes |
|-----------------------|--------------------|-------|
| **Person Phone Numbers** | Not stored (out of scope) | Would need a `PersonPhone` table if required |
| **Plot Documents** | Resolved via `MutationDocument` | Documents are linked to mutations, not directly to plots |
| **Person Email Addresses** | Stored as single `email` (one per person) | A `PersonEmail` table would be needed for multiple emails |

### 4.4 Derived Attributes

| Derived Attribute | Formula | Where Derived From |
|-------------------|---------|-------------------|
| **Plot Total Owned Area** | `Plot.area × SUM(OwnershipShare.share_percent) / 100` | Plot + OwnershipShare |
| **Mutation Processing Days** | `completed_at - submitted_at` | Mutation timestamps |
| **Outstanding Balance** | `total_amount - SUM(LandTaxPayment.payment_amount)` | LandTaxAssessment + LandTaxPayment |
| **Sub-plot Total Area** | `SUM(child.plot.area)` | Self-referencing Plot |
| **Officer Case Load** | `COUNT(MutationStage where assigned_officer_id = officer_id)` | MutationStage |

---

## 5. Business Rules with Enforcement Mechanism

| # | Business Rule | Enforcement Mechanism |
|---|---------------|----------------------|
| 1 | Active ownership shares of a plot must total 100% | **Trigger** on `OwnershipShare` (BEFORE INSERT/UPDATE) — sum check |
| 2 | A person cannot transfer more land ownership than they currently hold | **Trigger** on `OwnershipShare` + **Stored Function** `transfer_ownership()` |
| 3 | Ownership changes must be recorded through an approved mutation | **Transaction** in `approve_mutation()` function — rejects if no approved mutation |
| 4 | A plot cannot be its own parent | **CHECK constraint** `parent_plot_id != plot_id` |
| 5 | Subdivided plot areas must not exceed the parent plot's area | **Trigger** on `Plot` (BEFORE INSERT/UPDATE) — sum child areas ≤ parent area |
| 6 | Plot subdivision relationships must not contain cycles | **Recursive CTE** in trigger to detect cycles |
| 7 | Mutation stages must follow the defined workflow | **Trigger** on `MutationStage` — validates sequence |
| 8 | An unresolved objection must prevent mutation completion | **Trigger** on `Mutation` — checks `Objection.objection_status` |
| 9 | Required supporting documents must be verified before approval | **Trigger** on `Mutation` — checks `DocumentVerification` status |
| 10 | Officers can process cases only within their assigned authority | **Row-level security** + **Trigger** on `OfficerAssignment` |
| 11 | Ownership history must be preserved through audit records | **Trigger** on `OwnershipShare` (AFTER UPDATE/DELETE) → insert into `OwnershipAudit` |
| 12 | Payments must not exceed the outstanding assessment balance | **CHECK constraint** + **Trigger** on `LandTaxPayment` |

---

## 6. Design Notes

- **Self-referencing relationships** are used for `Plot.parent_plot_id` (subdivisions) and `RevenueOfficer.supervisor_officer_id` (officer hierarchy).
- **Weak entities** are identified with partial keys; they will be modeled as separate tables with FK to owner entity.
- **Multivalued attributes** are intentionally not implemented (e.g., phone numbers); this is documented as a scope decision.
- **Derived attributes** are not stored; they are computed via views or stored functions.
- **M:N relationships** (Officer-Mauza, Plot-Officer for inspections) are resolved via junction/associative tables (`OfficerAssignment`, `LandInspection`).
- **Specialization/Generalization**: Not used because `Person` and `RevenueOfficer` are modeled as a 1:1 relationship. However, if the system were to grow (e.g., separate `Citizen`, `Officer`, `Judge` entities), a superclass `Person` with specialized subclasses would be appropriate.

---

## 7. Conclusion

This structured data model defines the complete relational design for LandTrack-DBMS. It covers all 25 entities, 34 relationships, and 12 business rules with enforcement mechanisms. It will be used directly for Phase 4 (ERD) and the PostgreSQL schema.

**Next Steps:** Phase 4 — Draw the ERD based on this model.
