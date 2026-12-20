# Phase 2 — Software Requirements Specification

## Functional requirements
- FR1: Add and view districts, tehsils and mauzas.
- FR2: Register people.
- FR3: Register plots and their land classes.
- FR4: Record one or more ownership shares per plot.
- FR5: Create mutation applications with type, applicant, plot, parties and status.
- FR6: Assign a revenue officer to a mutation.
- FR7: Record mutation documents and verification status.
- FR8: Record mutation processing stages.
- FR9: Record objections against mutations.
- FR10: Record tax assessments and payments.
- FR11: Generate ownership, pending-mutation and tax reports.

## Non-functional requirements
- Data integrity through keys and constraints.
- Understandable table and column names.
- SQL scripts repeatable on a clean database.
- Reports should return understandable results.
- Use synthetic data for demonstration.

## Stakeholders
Landowners, revenue officers, applicants and administrators are represented as project stakeholders. User login and access control are outside the current database prototype.

## Assumptions
All sample records are fictional. The database is an educational model, not a legal source of land ownership.
