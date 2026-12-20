# Phase 5 — Relational Schema and Normalization

## 1. ERD-to-relational mapping
1. Each strong entity becomes a relation with its own primary key.
2. Each 1:N relationship is represented by placing the 1-side primary key as a foreign key in the N-side relation.
3. The Person–Plot M:N relationship becomes the associative relation OwnershipShare, which stores both foreign keys and the relationship attribute `share_percent`.
4. MutationDocument, MutationStage and Objection are represented as child relations with a mandatory `mutation_id` foreign key.
5. TaxPayment references TaxAssessment, and TaxAssessment references Plot.

## 2. Relational schema
- District(**district_id**, district_name UNIQUE)
- Tehsil(**tehsil_id**, district_id FK → District, tehsil_name, UNIQUE(district_id, tehsil_name))
- Mauza(**mauza_id**, tehsil_id FK → Tehsil, mauza_name, hadbast_no UNIQUE)
- LandClass(**land_class_id**, class_name UNIQUE, description)
- Person(**person_id**, cnic UNIQUE, full_name, phone, email UNIQUE)
- RevenueOfficer(**officer_id**, officer_name, designation, mauza_id FK → Mauza, is_active)
- Plot(**plot_id**, mauza_id FK → Mauza, land_class_id FK → LandClass, khasra_no, area_kanal, UNIQUE(mauza_id, khasra_no))
- OwnershipShare(**ownership_id**, plot_id FK → Plot, person_id FK → Person, share_percent, UNIQUE(plot_id, person_id))
- MutationType(**mutation_type_id**, type_name UNIQUE, description)
- Mutation(**mutation_id**, plot_id FK → Plot, mutation_type_id FK → MutationType, applicant_id FK → Person, from_person_id FK → Person, to_person_id FK → Person, officer_id FK → RevenueOfficer, requested_share, application_date, status, remarks)
- MutationDocument(**document_id**, mutation_id FK → Mutation, document_type, reference_no, verification_status)
- MutationStage(**stage_id**, mutation_id FK → Mutation, stage_name, stage_status, officer_id FK → RevenueOfficer, stage_date)
- Objection(**objection_id**, mutation_id FK → Mutation, filed_by FK → Person, reason, status, filed_on)
- TaxAssessment(**assessment_id**, plot_id FK → Plot, tax_year, assessed_amount, UNIQUE(plot_id, tax_year))
- TaxPayment(**payment_id**, assessment_id FK → TaxAssessment, receipt_no UNIQUE, payment_date, amount)

Exact PostgreSQL data types and constraints are defined in `phase6/schema.sql`.

## 3. Referential actions
- `ON DELETE RESTRICT` is used for administrative parents and core references such as District→Tehsil, Tehsil→Mauza, Mauza→Plot, Person→Mutation and Plot→Mutation. This protects historical records from accidental deletion.
- `ON DELETE CASCADE` is used for dependent detail rows such as OwnershipShare, MutationDocument, MutationStage, Objection, TaxAssessment and TaxPayment where deletion of the parent would otherwise leave meaningless child records. In a real registry, archival rather than deletion would normally be preferred.
- `ON DELETE SET NULL` is used for optional officer assignments in Mutation and MutationStage, so an officer record can be retired without deleting the application history.

## 4. Functional dependencies
- District: `district_id → district_name`; `district_name → district_id` (unique).
- Tehsil: `tehsil_id → district_id, tehsil_name`; `(district_id, tehsil_name) → tehsil_id`.
- Mauza: `mauza_id → tehsil_id, mauza_name, hadbast_no`; `hadbast_no → mauza_id`.
- LandClass: `land_class_id → class_name, description`; `class_name → land_class_id`.
- Person: `person_id → cnic, full_name, phone, email`; `cnic → person_id`; non-null email is unique.
- RevenueOfficer: `officer_id → officer_name, designation, mauza_id, is_active`.
- Plot: `plot_id → mauza_id, land_class_id, khasra_no, area_kanal`; `(mauza_id, khasra_no) → plot_id`.
- OwnershipShare: `ownership_id → plot_id, person_id, share_percent`; `(plot_id, person_id) → ownership_id, share_percent`.
- MutationType: `mutation_type_id → type_name, description`; `type_name → mutation_type_id`.
- Mutation: `mutation_id → plot_id, mutation_type_id, applicant_id, from_person_id, to_person_id, officer_id, requested_share, application_date, status, remarks`.
- MutationDocument: `document_id → mutation_id, document_type, reference_no, verification_status`.
- MutationStage: `stage_id → mutation_id, stage_name, stage_status, officer_id, stage_date`.
- Objection: `objection_id → mutation_id, filed_by, reason, status, filed_on`.
- TaxAssessment: `assessment_id → plot_id, tax_year, assessed_amount`; `(plot_id, tax_year) → assessment_id, assessed_amount`.
- TaxPayment: `payment_id → assessment_id, receipt_no, payment_date, amount`; `receipt_no → payment_id`.

## 5. Normalization example 1 — plot and multiple owners
**UNF:** `PlotRecord(plot, khasra, area, mauza, owner_names, owner_shares)` contains repeating owner values.

**1NF:** create one row per owner: `PlotOwner(plot_id, person_name, khasra, area, mauza_name, share_percent)`. Each cell is atomic, but plot details repeat for each owner.

**2NF:** separate attributes that depend only on part of the conceptual composite key `(plot_id, person_name)`: `Plot(plot_id, khasra, area, mauza_id)` and `PlotOwner(plot_id, person_id, share_percent)`.

**3NF:** move location and person descriptions to their own relations: `Mauza(mauza_id, tehsil_id, mauza_name, hadbast_no)`, `Tehsil(tehsil_id, district_id, tehsil_name)`, `District(district_id, district_name)`, and `Person(person_id, cnic, full_name, ...)`. The final `OwnershipShare` references `Plot` and `Person`.

## 6. Normalization example 2 — mutation processing stages
**UNF:** `MutationRecord(mutation_id, applicant_name, plot_no, stage1, stage1_date, stage2, stage2_date, ...)` has repeating stage groups.

**1NF:** one row per mutation-stage pair, with atomic stage name and date. Mutation and applicant/plot details repeat across stage rows.

**2NF:** separate mutation-level attributes from stage-level attributes: `Mutation(mutation_id, plot_id, applicant_id, ...)` and `MutationStage(stage_id, mutation_id, stage_name, stage_status, ...)`.

**3NF:** applicant details remain in `Person`, plot details remain in `Plot`, and officer details remain in `RevenueOfficer`; the Mutation and MutationStage tables store only their keys and attributes. This removes descriptive transitive dependencies from the workflow records.

## 7. Normalization and denormalization decision
The design targets 3NF. It does not store a separate outstanding tax balance; `plot_tax_summary` derives the balance from assessment and payment rows. No intentional denormalization is currently used. The `share_percent` value belongs in OwnershipShare because it describes the Person–Plot relationship, not either entity independently.
