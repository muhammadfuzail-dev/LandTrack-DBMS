# Phase 1 — Project Proposal

## Project title
**Punjab Land Records and Mutation Management System (LandTrack)**

## Group information
- **Group name:** LandTrack Team
- **Course:** Database Systems
- **University:** PUCIT, University of the Punjab
- **Members:**
  - Muhammad Fuzail — bcsf25m037
  - Hayan Ullah — bcsf25m056
- **GitHub repository:** https://github.com/muhammadfuzail-dev/LandTrack-DBMS
- **Proposed role division:** Muhammad Fuzail will lead schema design and SQL implementation; Hayan Ullah will lead requirements documentation and test-case preparation. Both members will review the complete database, contribute code and documentation, and prepare for the demo and viva together.

Both members must be added as repository contributors. Confirm the permissions in GitHub before submitting this proposal.

## Problem statement
Land-related information is connected across administrative areas, plots, people, ownership shares, mutation applications, documents and tax records. If these records are stored without clear relationships and integrity rules, it becomes difficult to identify the owners of a plot, follow a mutation application, find its supporting documents, or summarize tax payments. LandTrack proposes a small relational database in PostgreSQL that organizes these records and supports reliable retrieval through SQL queries, views and constraints. The project uses synthetic data and is an academic prototype; it is not connected to government systems and does not legally approve land transfers.

## Stakeholders
- Landowners and applicants who need their plot and application information represented.
- Revenue officers who process mutation applications and related documents.
- Database administrators who maintain records and permissions.
- Project evaluators who review database design, SQL operations and integrity controls.

## Importance and uniqueness
The project uses a familiar local domain and demonstrates how fractional ownership connects people to plots through a many-to-many relationship. It also connects mutation applications to documents, processing stages and objections, while keeping tax assessments and payments linked to plots. The scope is intentionally limited to 15 core tables so the team can explain the design and test the database thoroughly.

## Three sample questions
1. Who owns a selected plot, and what percentage does each person own?
2. Which mutation applications are pending, who submitted them, and what documents are attached?
3. What amount was assessed for a plot, how much has been paid, and what balance remains?

## Initial entities
District, Tehsil, Mauza, LandClass, Person, RevenueOfficer, Plot, OwnershipShare, MutationType, Mutation, MutationDocument, MutationStage, Objection, TaxAssessment and TaxPayment.

## Application-track decision
The simplified plan does **not** use the optional AI-built application track. The project will be demonstrated through PostgreSQL scripts and SQL workflows. If the instructor has already approved the earlier web-application plan, confirm this scope change before submission.

## Proposed role split
The role split above is a working plan. Both members remain responsible for understanding the full schema, queries, constraints and transaction workflow so either member can answer viva questions.
