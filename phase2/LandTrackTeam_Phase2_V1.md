# Software Requirements Specification (SRS-lite)

## LandTrack: Punjab Land Registry and Intiqal Management System

| | |
|---|---|
| Group | LandTrack Team |
| Course | Database Systems |
| Instructor | Ahmad Hassan |
| University | PUCIT, University of the Punjab |
| Members | Muhammad Fuzail (bcsf25m037), Hayan Ullah (bcsf25m056) |
| Repository | https://github.com/muhammadfuzail-dev/LandTrack-DBMS |
| DBMS | PostgreSQL |
| Document | Phase 2, Version 1 |

---

## 1. Introduction

### 1.1 Purpose
This document specifies the data and business requirements of LandTrack, a relational database for recording land plots, ownership shares, mutation (intiqal) applications, plot subdivisions, disputes and land revenue in Punjab.

### 1.2 Scope
In scope:
- Geographic hierarchy (district, tehsil, mauza)
- Plots and their subdivision
- Persons and fractional ownership with history
- Mutation workflow, registry deeds and supporting documents
- Revenue officers, assignments and inspections
- Objections, inheritance claims, court cases and appeals
- Land tax assessments and payments

Out of scope: integration with real government systems, real citizen data, online payment, GIS maps. All data is synthetic and the project is an academic prototype, not an official land-record service.

### 1.3 Definitions

| Term | Meaning |
|---|---|
| Mauza | Smallest revenue estate; a tehsil contains many mauzas |
| Khasra number | Identifier of a plot within a mauza |
| Intiqal (mutation) | Official change of the ownership record after sale, inheritance, gift or partition |
| Patwari, Girdawar, Tehsildar | Revenue officers at increasing levels of authority |
| Share | Fraction of a plot owned by a person; active shares of a plot total 1 (100%) |
| Jamabandi, Fard | Periodic ownership register, and a certified extract of it |
| Marla | Unit of land area |

### 1.4 Intended audience
Course instructor and TA, the two group members, and future maintainers of the database.

### 1.5 Problem statement
Land ownership is maintained through revenue records kept by patwaris and updated through mutation after every sale, inheritance, gift or partition. Plots are repeatedly subdivided among heirs, ownership is held in fractional shares, and mutations pass through several approval stages, so records become inconsistent and hard to trace. It is difficult to find who owned a plot on a given date, whether the shares of a plot add up, how a plot was subdivided, or where mutations are delayed.

### 1.6 Objectives
1. Store land, owner and mutation data in a consistent relational model.
2. Enforce ownership rules inside the database, not only in an application.
3. Preserve complete ownership history through an audit trail.
4. Support analysis of transfers, delays, disputes and revenue.

---

## 2. Stakeholders and User Classes

| Stakeholder | Role | How they interact with the data | Access level |
|---|---|---|---|
| Patwari | Field revenue officer | Creates mutations, enters plot and share data, attaches documents | Read/write in assigned mauzas |
| Girdawar | Supervisor of patwaris | Verifies documents, inspects land | Read, write verification and inspection |
| Tehsildar | Approving authority | Approves or rejects mutations, resolves objections | Read/write, approval rights |
| Landowners and heirs | Owners | View own plots, shares and mutation status | Read own data only |
| Sub-registrars, lawyers, property dealers | Deed and verification users | Register deeds, check ownership history | Read, deed entry |
| Administrator | System admin | Manage locations, officers and accounts | Full |
| Policy analysts, researchers | Study delays and disputes | Run reports | Read-only (views) |

---

## 3. Data Collection and Sources

| Data | Real-world source | Prototype source |
|---|---|---|
| Districts, tehsils, mauzas | Revenue administrative records | Manually entered |
| Plots, khasra numbers, areas | Field books, jamabandi | Synthetic, generated |
| Owners and shares | Fard, registered deeds | Synthetic |
| Mutations and stages | Mutation registers | Synthetic |
| Deeds | Sub-registrar office | Synthetic |
| Objections, cases | Revenue and court records | Synthetic |
| Tax assessments and payments | Land revenue registers | Synthetic |

### 3.1 Interview summary
See `interview_notes.md` (Appendix A). Interviewee: [name and role]. Key findings: [5 to 8 lines].

---

## 4. Functional Requirements

Priority: M = Must, S = Should, C = Could.

| ID | Requirement | Pri |
|---|---|---|
| FR-01 | The system shall store districts, tehsils and mauzas in a three-level hierarchy. | M |
| FR-02 | The system shall store plots with khasra number, area, land class and status. | M |
| FR-03 | The system shall keep khasra numbers unique within a mauza. | M |
| FR-04 | The system shall store persons with CNIC and contact details. | M |
| FR-05 | The system shall store ownership shares as fractions with validity periods. | M |
| FR-06 | The system shall ensure active shares of a plot total 100%. | M |
| FR-07 | The system shall record mutation applications with type, plot, parties and share transferred. | M |
| FR-08 | The system shall record mutation stages in a fixed order with dates and officers. | M |
| FR-09 | The system shall store a registry deed linked to exactly one mutation. | M |
| FR-10 | The system shall store supporting documents for each mutation. | M |
| FR-11 | The system shall record verification of each document by an officer. | M |
| FR-12 | The system shall approve a mutation only after required documents are verified. | M |
| FR-13 | The system shall change ownership only through an approved mutation. | M |
| FR-14 | The system shall prevent a seller from transferring more than they hold. | M |
| FR-15 | The system shall support subdividing a plot into child plots. | M |
| FR-16 | The system shall prevent child plot areas from exceeding the parent area. | M |
| FR-17 | The system shall prevent cycles in plot subdivision. | S |
| FR-18 | The system shall record objections against plots or mutations. | M |
| FR-19 | The system shall block mutation completion while an objection is open. | M |
| FR-20 | The system shall record inheritance claims with heirs and claimed shares. | M |
| FR-21 | The system shall record court cases and appeals linked to plots and mutations. | S |
| FR-22 | The system shall record officer assignments to mauzas and enforce authority limits. | S |
| FR-23 | The system shall keep an audit trail of every ownership change. | M |
| FR-24 | The system shall record land tax assessments and payments. | S |
| FR-25 | The system shall prevent payments exceeding the outstanding balance. | S |
| FR-26 | The system shall provide views for current ownership and mutation status. | M |
| FR-27 | The system shall provide reports on ownership transfers, mutation delays and revenue. | M |
| FR-28 | The system shall provide at least two database roles: revenue officer and read-only. | M |
| FR-29 | The system shall record land inspections by officers. | C |
| FR-30 | The system shall store land records (jamabandi/fard) and their entries. | C |

---

## 5. Data Requirements

### 5.1 What must be stored and for how long
All 25 entities of the data model (see Phase 1). Ownership history, audit records, mutations and deeds are kept permanently. Closed objections and appeals are kept for the life of the plot record. Nothing is physically deleted; superseded shares are closed by setting an end date.

### 5.2 Expected volume (prototype, synthetic)

| Table | Rows |
|---|---|
| district / tehsil / mauza | 3 / 12 / 60 |
| person | 600 |
| plot | 800 |
| ownership_share | 1,500 |
| mutation | 1,000 |
| mutation_stage | 3,000 |
| ownership_audit | 2,500 |

The largest table is expected to exceed the 500-row minimum of Phase 6. In a real deployment growth would be continuous, since every mutation adds rows and history is never removed.

### 5.3 Data quality rules
- **Validity:** shares between 0 and 1, areas positive, completion date not before application date.
- **Uniqueness:** CNIC, khasra number per mauza, deed number per mauza, mutation number.
- **Completeness:** plot, mauza, area, land class and share fraction are mandatory.

---

## 6. Business Rules

| ID | Rule | Linked FRs |
|---|---|---|
| BR-01 | Active ownership shares of a plot must total exactly 100%. | FR-05, FR-06 |
| BR-02 | A person cannot transfer more share than they currently hold. | FR-07, FR-14 |
| BR-03 | Ownership may change only through an approved mutation. | FR-13, FR-23 |
| BR-04 | A plot cannot be its own parent. | FR-15, FR-17 |
| BR-05 | The total area of child plots must not exceed the parent plot area. | FR-15, FR-16 |
| BR-06 | Plot subdivision must not contain cycles. | FR-17 |
| BR-07 | Mutation stages must follow the defined workflow. | FR-08 |
| BR-08 | An unresolved objection prevents mutation completion. | FR-18, FR-19 |
| BR-09 | Required documents must be verified before approval. | FR-10, FR-11, FR-12 |
| BR-10 | Officers can process cases only within their assigned authority. | FR-22 |
| BR-11 | Ownership history must be preserved through audit records. | FR-23 |
| BR-12 | Payments must not exceed the outstanding assessment balance. | FR-24, FR-25 |

---

## 7. Non-Functional Requirements (data-focused)

| Area | Requirement |
|---|---|
| Performance | A search of a plot by mauza and khasra number returns in under 1 second for 100,000 plots. |
| Performance | The current-ownership view for a single plot returns in under 1 second. |
| Integrity | All business rules are enforced in PostgreSQL (constraints, triggers), not only in the application. |
| Consistency | Mutation approval and the resulting ownership update happen in one transaction. |
| Security | Role-based access with GRANT/REVOKE; the read-only role cannot modify data. |
| Privacy | Only synthetic names and CNICs are used; no real personal data. |
| Backup | Daily logical backup using pg_dump; recovery tested on a clean database. |
| Availability | Single-instance prototype; restore time under 15 minutes. |
| Scalability | Schema and indexes support growth to 100,000+ plots. |

---

## 8. Use Cases

### 8.1 Use case list
Actors: Patwari, Girdawar, Tehsildar, Landowner, Sub-registrar, Analyst, Administrator. The diagram is in `use_case_diagram.mmd` (exported as `use_case_diagram.png`).

| ID | Use case | Actors |
|---|---|---|
| UC-01 | Register plot and initial owners | Patwari |
| UC-02 | Submit mutation application | Patwari, Landowner |
| UC-03 | Verify supporting documents | Girdawar |
| UC-04 | Approve or reject mutation | Tehsildar |
| UC-05 | Subdivide a plot | Patwari, Tehsildar |
| UC-06 | Raise and resolve an objection | Landowner, Tehsildar |
| UC-07 | View current owners and ownership history | Landowner, Sub-registrar |
| UC-08 | Record inheritance claim | Patwari |
| UC-09 | Assess land tax and record payment | Patwari |
| UC-10 | View delay and transfer reports | Analyst |
| UC-11 | Manage officers and locations | Administrator |

### 8.2 Detailed use cases

**UC-02 Submit mutation application**
- Actor: Patwari, on behalf of the Landowner
- Precondition: The plot exists; the seller holds an active share; the actor is assigned to the plot's mauza.
- Main flow:
  1. Select the plot and mutation type.
  2. Enter seller, buyer and the share being transferred.
  3. The system checks the seller holds at least that share.
  4. The system creates the mutation with status PENDING and stage 1.
  5. Supporting documents are attached.
- Alternate flow:
  - 3a. Seller share is insufficient: the system rejects the application with an error.
  - 1a. An open objection exists: the application is accepted but cannot be completed until the objection is resolved.
- Postcondition: A mutation exists in PENDING state; no ownership has changed yet.

**UC-03 Verify supporting documents**
- Actor: Girdawar
- Precondition: A mutation exists with attached documents.
- Main flow:
  1. Open the documents of the mutation.
  2. Check each document.
  3. Mark each as VERIFIED or REJECTED with remarks.
  4. The system records the officer and the date.
- Alternate flow: 3a. A document is rejected: the mutation stays blocked until a replacement is submitted.
- Postcondition: A verification record exists for every required document.

**UC-04 Approve or reject mutation**
- Actor: Tehsildar
- Precondition: All required documents are verified; no open objection; stages are completed in order.
- Main flow:
  1. Review the mutation.
  2. Approve it.
  3. In one transaction the system closes the old shares, creates the new shares, writes audit rows and sets the status to APPROVED.
- Alternate flow:
  - 2a. The Tehsildar rejects it with remarks.
  - 3a. Any rule fails: the transaction rolls back and nothing changes.
- Postcondition: Active shares of the plot total 100%; the audit trail is updated.

**UC-05 Subdivide a plot**
- Actor: Patwari, Tehsildar
- Precondition: The parent plot is active and has no open mutation.
- Main flow:
  1. Enter the child plots with their areas.
  2. The system checks the total child area does not exceed the parent area.
  3. The system creates the child plots linked to the parent.
  4. Shares are carried to the child plots through a partition mutation.
- Alternate flow: 2a. Area exceeds the parent: the system rejects the request.
- Postcondition: The parent plot is marked SUBDIVIDED; child plots are active.

---

## 9. Assumptions, Constraints and Risks

**Assumptions**
- All data is synthetic.
- Shares are stored as fractions of 1.
- PostgreSQL is the only DBMS.
- Area is stored in marla.

**Constraints**
- 10-week course timeline.
- Two-member team.
- The database design (ERD, schema, normalization, SQL logic) must be the group's own work, and all AI use is recorded in the AI Usage Log.

**Risks:** see the risk register in `supporting_artifacts.md`.

---

## 10. Traceability Matrix

Query (Q) and test (T) columns are filled in Phases 7 to 9.

| Requirement | Entity / table | Business rule | Query / test |
|---|---|---|---|
| FR-01 | district, tehsil, mauza | | Q: [ ] T: [ ] |
| FR-02, FR-03 | plot, land_class | | Q: [ ] T: [ ] |
| FR-04 | person | | Q: [ ] T: [ ] |
| FR-05, FR-06 | ownership_share | BR-01 | Q: [ ] T: [ ] |
| FR-07, FR-14 | mutation, mutation_type | BR-02 | Q: [ ] T: [ ] |
| FR-08 | mutation_stage | BR-07 | Q: [ ] T: [ ] |
| FR-09 | registry_deed | | Q: [ ] T: [ ] |
| FR-10, FR-11, FR-12 | mutation_document, document_verification | BR-09 | Q: [ ] T: [ ] |
| FR-13, FR-23 | ownership_share, ownership_audit | BR-03, BR-11 | Q: [ ] T: [ ] |
| FR-15, FR-16, FR-17 | plot (parent plot) | BR-04, BR-05, BR-06 | Q: [ ] T: [ ] |
| FR-18, FR-19 | objection | BR-08 | Q: [ ] T: [ ] |
| FR-20 | inheritance_claim | | Q: [ ] T: [ ] |
| FR-21 | court_case, appeal | | Q: [ ] T: [ ] |
| FR-22 | revenue_officer, officer_assignment | BR-10 | Q: [ ] T: [ ] |
| FR-24, FR-25 | land_tax_assessment, land_tax_payment | BR-12 | Q: [ ] T: [ ] |
| FR-26, FR-27 | views, materialized views | | Q: [ ] T: [ ] |
| FR-28 | database roles | | Q: [ ] T: [ ] |
| FR-29 | land_inspection | | Q: [ ] T: [ ] |
| FR-30 | land_record, land_record_entry | | Q: [ ] T: [ ] |
