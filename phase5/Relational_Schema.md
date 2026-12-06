# LandTrack-DBMS — Phase 5: Relational Schema and Normalization

**Course:** Database Systems  
**Instructor:** Ahmad Hassan  
**Group:** LandTrack Team  
**Members:** Muhammad Fuzail (bcsf25m037), Hayan Ullah (bcsf25m056)  
**University:** PUCIT, University of the Punjab

---

## 1. ERD-to-Relational Mapping Steps

To convert the Phase 4 ERD into a relational schema, we followed these standard mapping rules:

1. **Strong Entities:** Each strong entity (e.g., `District`, `Person`, `Plot`) was mapped to a table. The primary key (PK) of the entity became the PK of the table.
2. **Weak Entities:** Each weak entity (e.g., `MutationStage`, `LandTaxPayment`) was mapped to a table. The PK of the owner entity was added as a Foreign Key (FK), and this FK was combined with the weak entity's partial key to form a composite Primary Key.
3. **1:1 Relationships:** The PK of one entity was placed as an FK in the other. (e.g., `Person` to `RevenueOfficer`). We added a `UNIQUE` constraint to enforce the 1:1 nature.
4. **1:N Relationships:** The PK of the "One" side was placed as an FK in the "Many" side table (e.g., `District` to `Tehsil`).
5. **M:N Relationships:** An associative (junction) table was created (e.g., `OfficerAssignment`, `LandInspection`). The PKs of both participating entities became FKs in the new table, and together they formed a composite PK.
6. **Self-Referencing Relationships:** For `Plot` (subdivisions) and `RevenueOfficer` (supervision), the PK of the table was added as an FK within the same table (e.g., `parent_plot_id`).
7. **Multivalued Attributes:** None currently exist in the scope, but if they did, a separate table would be created.

---

## 2. Complete Relational Schema (with Referential Actions)

Here is the complete relational schema showing PKs, FKs, and the referential actions chosen (CASCADE, RESTRICT, SET NULL).

**Justification for Referential Actions:**
- **CASCADE:** Used when child records have no meaning without the parent (e.g., if a `Mutation` is deleted, its `MutationStage`s must be deleted).
- **RESTRICT:** Used to protect critical historical data (e.g., you cannot delete a `Person` if they own a `Plot`).
- **SET NULL:** Used for optional relationships (e.g., if an `Officer` is removed, their `sub_tehsildar_officer_id` in `Mutation` becomes NULL, but the mutation stays).

### A. Location & Land
*   **District** (`district_id` PK, district_name, district_code UNIQUE, created_at)
*   **Tehsil** (`tehsil_id` PK, `district_id` FK [RESTRICT], tehsil_name, tehsil_code UNIQUE, created_at)
*   **Mauza** (`mauza_id` PK, `tehsil_id` FK [RESTRICT], mauza_name, hadbast_number UNIQUE, created_at)
*   **LandClass** (`land_class_id` PK, class_name UNIQUE, description)
*   **Plot** (`plot_id` PK, `mauza_id` FK [RESTRICT], `land_class_id` FK [RESTRICT], `parent_plot_id` FK [SET NULL], khasra_number, area, unit, created_at, updated_at)

### B. People & Ownership
*   **Person** (`person_id` PK, cnic UNIQUE, first_name, last_name, date_of_birth, email UNIQUE, created_at)
*   **OwnershipShare** (`share_id` PK, `plot_id` FK [CASCADE], `person_id` FK [RESTRICT], share_percent, UNIQUE(plot_id, person_id))
*   **OwnershipAudit** (`audit_id` PK, `plot_id` FK [CASCADE], `person_id` FK [RESTRICT], action_type, old_share_percent, new_share_percent, changed_at)
*   **LandRecord** (`record_id` PK, `plot_id` FK [CASCADE], record_type, record_date, period_start, period_end, record_status)
*   **LandRecordEntry** (`entry_id` PK, `record_id` FK [CASCADE], `person_id` FK [SET NULL], entry_type, text, recorded_at)

### C. Mutation Management
*   **MutationType** (`mutation_type_id` PK, type_name UNIQUE, description)
*   **Mutation** (`mutation_id` PK, `mutation_type_id` FK [RESTRICT], `plot_id` FK [RESTRICT], `applicant_person_id` FK [RESTRICT], `sub_tehsildar_officer_id` FK [SET NULL], submitted_at, completed_at, mutation_status, remarks)
*   **MutationStage** (`stage_id` PK, `mutation_id` FK [CASCADE], stage_name, stage_status, `assigned_officer_id` FK [SET NULL], started_at, completed_at, remarks)
*   **RegistryDeed** (`deed_id` PK, `mutation_id` FK [CASCADE] UNIQUE, deed_number UNIQUE, registration_date, deed_value, text)
*   **MutationDocument** (`document_id` PK, `mutation_id` FK [CASCADE], document_type, document_reference, is_required, uploaded_at)
*   **DocumentVerification** (`verification_id` PK, `document_id` FK [CASCADE], `officer_id` FK [RESTRICT], verification_status, verified_at, remarks)

### D. Revenue & Officers
*   **RevenueOfficer** (`officer_id` PK, `person_id` FK [RESTRICT] UNIQUE, officer_number UNIQUE, officer_type, `supervisor_officer_id` FK [SET NULL], is_active)
*   **OfficerAssignment** (`assignment_id` PK, `officer_id` FK [CASCADE], `mauza_id` FK [RESTRICT], authority_scope, start_date, end_date)
*   **LandInspection** (`inspection_id` PK, `plot_id` FK [CASCADE], `officer_id` FK [RESTRICT], inspection_date, findings, inspection_status)

### E. Disputes & Finance
*   **Objection** (`objection_id` PK, `mutation_id` FK [CASCADE], `filed_by_person_id` FK [RESTRICT], filed_at, reason, objection_status, resolved_at)
*   **InheritanceClaim** (`claim_id` PK, `mutation_id` FK [CASCADE], `claimant_person_id` FK [RESTRICT], inheritance_shares, claim_status)
*   **CourtCase** (`case_id` PK, `objection_id` FK [SET NULL], `mutation_id` FK [CASCADE], case_number UNIQUE, court_name, case_status)
*   **Appeal** (`appeal_id` PK, `court_case_id` FK [CASCADE], `filed_by_person_id` FK [RESTRICT], filed_at, appeal_reason, appeal_status, decision_date)
*   **LandTaxAssessment** (`assessment_id` PK, `plot_id` FK [CASCADE], assessment_year, total_amount, outstanding_balance, assessment_status, UNIQUE(plot_id, assessment_year))
*   **LandTaxPayment** (`payment_id` PK, `assessment_id` FK [CASCADE], receipt_number UNIQUE, payment_amount, payment_date, payment_method)

---

## 3. Functional Dependencies (FDs) for Every Table

Functional dependency notation: `X → Y` (X determines Y).

*   **District:** `district_id → district_name, district_code, created_at` (Also: `district_code → district_id`)
*   **Tehsil:** `tehsil_id → district_id, tehsil_name, tehsil_code, created_at`
*   **Mauza:** `mauza_id → tehsil_id, mauza_name, hadbast_number, created_at`
*   **LandClass:** `land_class_id → class_name, description`
*   **Plot:** `plot_id → mauza_id, land_class_id, parent_plot_id, khasra_number, area, unit, created_at, updated_at`
*   **Person:** `person_id → cnic, first_name, last_name, date_of_birth, email, created_at` (Also: `cnic → person_id`, `email → person_id`)
*   **OwnershipShare:** `share_id → plot_id, person_id, share_percent`
*   **OwnershipAudit:** `audit_id → plot_id, person_id, action_type, old_share_percent, new_share_percent, changed_at`
*   **LandRecord:** `record_id → plot_id, record_type, record_date, period_start, period_end, record_status`
*   **LandRecordEntry:** `entry_id → record_id, person_id, entry_type, text, recorded_at`
*   **MutationType:** `mutation_type_id → type_name, description`
*   **Mutation:** `mutation_id → mutation_type_id, plot_id, applicant_person_id, sub_tehsildar_officer_id, submitted_at, completed_at, mutation_status, remarks`
*   **MutationStage:** `(stage_id) → mutation_id, stage_name, stage_status, assigned_officer_id, started_at, completed_at, remarks` *(Note: stage_id is a surrogate PK, otherwise it would be (mutation_id, stage_name) → rest)*
*   **RegistryDeed:** `deed_id → mutation_id, deed_number, registration_date, deed_value, text` (Also: `mutation_id → deed_id`)
*   **MutationDocument:** `document_id → mutation_id, document_type, document_reference, is_required, uploaded_at`
*   **DocumentVerification:** `verification_id → document_id, officer_id, verification_status, verified_at, remarks`
*   **RevenueOfficer:** `officer_id → person_id, officer_number, officer_type, supervisor_officer_id, is_active`
*   **OfficerAssignment:** `assignment_id → officer_id, mauza_id, authority_scope, start_date, end_date`
*   **LandInspection:** `inspection_id → plot_id, officer_id, inspection_date, findings, inspection_status`
*   **Objection:** `objection_id → mutation_id, filed_by_person_id, filed_at, reason, objection_status, resolved_at`
*   **InheritanceClaim:** `claim_id → mutation_id, claimant_person_id, inheritance_shares, claim_status`
*   **CourtCase:** `case_id → objection_id, mutation_id, case_number, court_name, case_status`
*   **Appeal:** `appeal_id → court_case_id, filed_by_person_id, filed_at, appeal_reason, appeal_status, decision_date`
*   **LandTaxAssessment:** `assessment_id → plot_id, assessment_year, total_amount, outstanding_balance, assessment_status`
*   **LandTaxPayment:** `payment_id → assessment_id, receipt_number, payment_amount, payment_date, payment_method`

---

## 4. Normalization Proof (From 1NF to 3NF)

To prove normalization, we will take two unnormalized/1NF tables and show step-by-step conversion to 3NF/BCNF.

### Example 1: `Plot` Table (Starting from Unnormalized)

**1. Unnormalized Form (UNF)**
Suppose we initially stored plot data with multivalued attributes (owners) in a single table:
`Plot_Unnormalized(plot_id, khasra_number, area, owner_names, owner_shares, mauza_name, tehsil_name)`
*Violation:* `owner_names` and `owner_shares` contain multiple values.

**2. First Normal Form (1NF)**
We create a row for each owner to remove multivalued attributes:
`Plot_1NF(plot_id, khasra_number, area, owner_name, owner_share, mauza_name, tehsil_name)`
*Composite PK:* `(plot_id, owner_name)`

**3. Second Normal Form (2NF)**
Check for partial dependencies: `khasra_number`, `area`, `mauza_name`, `tehsil_name` depend only on `plot_id`, not the full composite key `(plot_id, owner_name)`. We decompose:
- `Plot_2NF(plot_id, khasra_number, area, mauza_id)`
- `Plot_Owner(plot_id, owner_id, owner_share)`
- `Mauza(mauza_id, mauza_name, tehsil_id)`
*Note:* We replace `owner_name` with `owner_id` and `mauza_name` with `mauza_id` to maintain FKs.

**4. Third Normal Form (3NF)**
Check for transitive dependencies: In `Mauza`, `tehsil_name` depends on `tehsil_id`, which depends on `mauza_id`. Thus, `mauza_id → tehsil_id → tehsil_name` is a transitive dependency. We decompose:
- `Plot_Final(plot_id, khasra_number, area, mauza_id)` — **3NF/BCNF**
- `OwnershipShare(share_id, plot_id, person_id, share_percent)` — **3NF/BCNF**
- `Mauza(mauza_id, mauza_name, tehsil_id)` — **3NF/BCNF**
- `Tehsil(tehsil_id, tehsil_name, district_id)` — **3NF/BCNF**

*Result:* The final schema is in BCNF (every determinant is a candidate key).

---

### Example 2: `Mutation` Table (Starting from 1NF)

**1. First Normal Form (1NF)**
`Mutation_1NF(mutation_id, plot_khasra, applicant_cnic, applicant_name, officer_number, officer_name, mutation_date, stage1_name, stage1_date, stage2_name, stage2_date)`
*Violation:* Repeating groups (`stage1`, `stage2`).

**2. Second Normal Form (2NF)**
The PK is `mutation_id`. Non-key attributes like `applicant_name` depend on `applicant_cnic` (partial dependency if we consider composite PK, but here `mutation_id` is the sole PK). Let's remove partial dependencies from the composite key:
- `Mutation_2NF(mutation_id, plot_id, applicant_person_id, officer_id, mutation_date)`
- `Applicant(person_id, cnic, name)`
- `RevenueOfficer(officer_id, officer_number, name)`
- `MutationStage(mutation_id, stage_name, stage_date)`

**3. Third Normal Form (3NF)**
Check for transitive dependencies:
In `RevenueOfficer`, `officer_name` depends on `officer_id`, and `officer_id` depends on `mutation_id` (transitive). We remove it.
In `Mutation_2NF`, `officer_id` depends on `mutation_id`, and `officer_number` depends on `officer_id`.
After resolving, we get the final 3NF tables:
- `Mutation(mutation_id, mutation_type_id, plot_id, applicant_person_id, sub_tehsildar_officer_id, submitted_at, completed_at, mutation_status, remarks)` — **3NF/BCNF**
- `MutationStage(stage_id, mutation_id, stage_name, stage_status, assigned_officer_id, started_at, completed_at, remarks)` — **3NF/BCNF**

*Result:* All tables are in 3NF. Because all determinants are candidate keys (surrogate IDs), the schema is also in BCNF.

---

## 5. Intentional Denormalization

**Decision:** We intentionally kept the `outstanding_balance` attribute in the `LandTaxAssessment` table instead of computing it dynamically from `LandTaxPayment` every time.

**Justification:**
- **Performance:** Calculating `SUM(payment_amount)` from the `LandTaxPayment` table every time a tax report is generated would require aggregating thousands of rows. Storing the `outstanding_balance` directly in `LandTaxAssessment` makes reporting much faster.
- **Data Integrity:** We enforce the rule that `outstanding_balance = total_amount - SUM(payments)` using a **PostgreSQL Trigger** on the `LandTaxPayment` table (AFTER INSERT/UPDATE/DELETE). This ensures the denormalized data never becomes stale.
- **Consistency:** This is a classic "materialized aggregate" denormalization pattern used in financial systems where read performance is critical.

Another minor denormalization is storing `created_at` in multiple tables. Strictly speaking, `created_at` could be stored in a central audit table, but keeping it within each table is a standard practice that avoids expensive joins for simple audit queries.
