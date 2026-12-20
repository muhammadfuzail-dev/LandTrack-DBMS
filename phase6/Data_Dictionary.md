# Phase 6 — Data Dictionary

The following table documents the columns implemented in `schema.sql`. Identity primary keys are generated automatically by PostgreSQL.

| Table             | Column              | Type          | Meaning                              | Constraints                                       |
| ----------------- | ------------------- | ------------- | ------------------------------------ | ------------------------------------------------- |
| district          | district_id         | INTEGER       | District identifier                  | PK, identity, NOT NULL                            |
| district          | district_name       | VARCHAR(80)   | District name                        | NOT NULL, UNIQUE                                  |
| tehsil            | tehsil_id           | INTEGER       | Tehsil identifier                    | PK, identity, NOT NULL                            |
| tehsil            | district_id         | INTEGER       | Parent district                      | FK, NOT NULL, ON DELETE RESTRICT                  |
| tehsil            | tehsil_name         | VARCHAR(80)   | Tehsil name                          | NOT NULL; unique within district                  |
| mauza             | mauza_id            | INTEGER       | Mauza identifier                     | PK, identity, NOT NULL                            |
| mauza             | tehsil_id           | INTEGER       | Parent tehsil                        | FK, NOT NULL, ON DELETE RESTRICT                  |
| mauza             | mauza_name          | VARCHAR(80)   | Mauza name                           | NOT NULL                                          |
| mauza             | hadbast_no          | VARCHAR(20)   | Revenue estate number                | NOT NULL, UNIQUE                                  |
| land_class        | land_class_id       | INTEGER       | Land class identifier                | PK, identity, NOT NULL                            |
| land_class        | class_name          | VARCHAR(40)   | Land category                        | NOT NULL, UNIQUE                                  |
| land_class        | description         | TEXT          | Description of category              | NULL allowed                                      |
| person            | person_id           | INTEGER       | Person identifier                    | PK, identity, NOT NULL                            |
| person            | cnic                | VARCHAR(15)   | Fictional identity reference         | NOT NULL, UNIQUE                                  |
| person            | full_name           | VARCHAR(100)  | Person's display name                | NOT NULL                                          |
| person            | phone               | VARCHAR(20)   | Contact number                       | NULL allowed                                      |
| person            | email               | VARCHAR(100)  | Email address                        | NULL allowed, UNIQUE when supplied                |
| revenue_officer   | officer_id          | INTEGER       | Officer identifier                   | PK, identity, NOT NULL                            |
| revenue_officer   | officer_name        | VARCHAR(100)  | Officer name                         | NOT NULL                                          |
| revenue_officer   | designation         | VARCHAR(40)   | Officer designation                  | NOT NULL                                          |
| revenue_officer   | mauza_id            | INTEGER       | Assigned Mauza                       | FK, NOT NULL, ON DELETE RESTRICT                  |
| revenue_officer   | is_active           | BOOLEAN       | Whether officer is active            | NOT NULL, DEFAULT TRUE                            |
| plot              | plot_id             | INTEGER       | Plot identifier                      | PK, identity, NOT NULL                            |
| plot              | mauza_id            | INTEGER       | Plot's Mauza                         | FK, NOT NULL, ON DELETE RESTRICT                  |
| plot              | land_class_id       | INTEGER       | Plot's land category                 | FK, NOT NULL, ON DELETE RESTRICT                  |
| plot              | khasra_no           | VARCHAR(30)   | Khasra/plot reference                | NOT NULL; unique within Mauza                     |
| plot              | area_kanal          | NUMERIC(10,2) | Plot area in kanal                   | NOT NULL, CHECK > 0                               |
| ownership_share   | ownership_id        | INTEGER       | Ownership-row identifier             | PK, identity, NOT NULL                            |
| ownership_share   | plot_id             | INTEGER       | Owned plot                           | FK, NOT NULL, ON DELETE CASCADE                   |
| ownership_share   | person_id           | INTEGER       | Owner                                | FK, NOT NULL, ON DELETE RESTRICT                  |
| ownership_share   | share_percent       | NUMERIC(5,2)  | Owner's percentage share             | NOT NULL, CHECK > 0 AND <= 100                    |
| mutation_type     | mutation_type_id    | INTEGER       | Mutation type identifier             | PK, identity, NOT NULL                            |
| mutation_type     | type_name           | VARCHAR(30)   | Sale, inheritance, gift or partition | NOT NULL, UNIQUE                                  |
| mutation_type     | description         | TEXT          | Type description                     | NULL allowed                                      |
| mutation          | mutation_id         | INTEGER       | Mutation identifier                  | PK, identity, NOT NULL                            |
| mutation          | plot_id             | INTEGER       | Plot concerned                       | FK, NOT NULL, ON DELETE RESTRICT                  |
| mutation          | mutation_type_id    | INTEGER       | Type of mutation                     | FK, NOT NULL, ON DELETE RESTRICT                  |
| mutation          | applicant_id        | INTEGER       | Applicant                            | FK, NOT NULL, ON DELETE RESTRICT                  |
| mutation          | from_person_id      | INTEGER       | Transferor, if applicable            | FK, NULL allowed, ON DELETE RESTRICT              |
| mutation          | to_person_id        | INTEGER       | Transferee, if applicable            | FK, NULL allowed, ON DELETE RESTRICT              |
| mutation          | officer_id          | INTEGER       | Assigned officer                     | FK, NULL allowed, ON DELETE SET NULL              |
| mutation          | requested_share     | NUMERIC(5,2)  | Requested transfer percentage        | NULL allowed; if supplied CHECK > 0 AND <= 100    |
| mutation          | application_date    | DATE          | Date submitted                       | NOT NULL, DEFAULT CURRENT_DATE                    |
| mutation          | status              | VARCHAR(20)   | Workflow status                      | NOT NULL, DEFAULT 'Pending', CHECK allowed values |
| mutation          | remarks             | TEXT          | Notes                                | NULL allowed                                      |
| mutation_document | document_id         | INTEGER       | Document identifier                  | PK, identity, NOT NULL                            |
| mutation_document | mutation_id         | INTEGER       | Parent mutation                      | FK, NOT NULL, ON DELETE CASCADE                   |
| mutation_document | document_type       | VARCHAR(50)   | Document category                    | NOT NULL                                          |
| mutation_document | reference_no        | VARCHAR(60)   | Synthetic document reference         | NULL allowed                                      |
| mutation_document | verification_status | VARCHAR(20)   | Verification state                   | NOT NULL, DEFAULT 'Pending', CHECK allowed values |
| mutation_stage    | stage_id            | INTEGER       | Stage identifier                     | PK, identity, NOT NULL                            |
| mutation_stage    | mutation_id         | INTEGER       | Parent mutation                      | FK, NOT NULL, ON DELETE CASCADE                   |
| mutation_stage    | stage_name          | VARCHAR(50)   | Workflow stage                       | NOT NULL                                          |
| mutation_stage    | stage_status        | VARCHAR(20)   | Stage state                          | NOT NULL, DEFAULT 'Pending', CHECK allowed values |
| mutation_stage    | officer_id          | INTEGER       | Officer handling stage               | FK, NULL allowed, ON DELETE SET NULL              |
| mutation_stage    | stage_date          | DATE          | Stage date                           | NULL allowed, DEFAULT CURRENT_DATE                |
| objection         | objection_id        | INTEGER       | Objection identifier                 | PK, identity, NOT NULL                            |
| objection         | mutation_id         | INTEGER       | Related mutation                     | FK, NOT NULL, ON DELETE CASCADE                   |
| objection         | filed_by            | INTEGER       | Person filing objection              | FK, NOT NULL, ON DELETE RESTRICT                  |
| objection         | reason              | TEXT          | Objection reason                     | NOT NULL                                          |
| objection         | status              | VARCHAR(20)   | Objection state                      | NOT NULL, DEFAULT 'Open', CHECK allowed values    |
| objection         | filed_on            | DATE          | Filing date                          | NOT NULL, DEFAULT CURRENT_DATE                    |
| tax_assessment    | assessment_id       | INTEGER       | Assessment identifier                | PK, identity, NOT NULL                            |
| tax_assessment    | plot_id             | INTEGER       | Assessed plot                        | FK, NOT NULL, ON DELETE CASCADE                   |
| tax_assessment    | tax_year            | INTEGER       | Assessment year                      | NOT NULL, CHECK >= 2000; unique per plot/year     |
| tax_assessment    | assessed_amount     | NUMERIC(12,2) | Amount assessed                      | NOT NULL, CHECK >= 0                              |
| tax_payment       | payment_id          | INTEGER       | Payment identifier                   | PK, identity, NOT NULL                            |
| tax_payment       | assessment_id       | INTEGER       | Related assessment                   | FK, NOT NULL, ON DELETE CASCADE                   |
| tax_payment       | receipt_no          | VARCHAR(40)   | Receipt reference                    | NOT NULL, UNIQUE                                  |
| tax_payment       | payment_date        | DATE          | Payment date                         | NOT NULL, DEFAULT CURRENT_DATE                    |
| tax_payment       | amount              | NUMERIC(12,2) | Amount paid                          | NOT NULL, CHECK > 0                               |

**Note:** The identity/CNIC-like values and all other sample records are fictional. The schema currently enforces individual share bounds but not the aggregate 100% ownership rule; this is a Phase 8 extension.
