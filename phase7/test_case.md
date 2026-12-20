# Phase 7/9 — Test Plan

Record the actual result and screenshot for each test when executed in PostgreSQL. Expected results are not proof of execution.

| ID | Test | Expected result |
|---|---|---|
| T01 | Insert a district with a unique name. | Insert succeeds. |
| T02 | Insert a duplicate district name. | UNIQUE violation. |
| T03 | Insert a Tehsil with a non-existent district_id. | FK violation. |
| T04 | Insert a Plot with area_kanal = 0. | CHECK violation. |
| T05 | Insert a Plot with a negative area. | CHECK violation. |
| T06 | Insert a duplicate Khasra number in the same Mauza. | UNIQUE violation. |
| T07 | Insert the same person/plot ownership pair twice. | UNIQUE violation. |
| T08 | Insert an ownership share greater than 100. | CHECK violation. |
| T09 | Insert an ownership share equal to zero. | CHECK violation. |
| T10 | Insert a Mutation whose from_person_id equals to_person_id. | CHECK violation. |
| T11 | Insert a Mutation with an unsupported status. | CHECK violation. |
| T12 | Insert a MutationDocument with an unsupported verification status. | CHECK violation. |
| T13 | Insert a TaxPayment with amount = 0. | CHECK violation. |
| T14 | Insert two tax assessments for the same plot and year. | UNIQUE violation. |
| T15 | Insert a payment with a non-existent assessment_id. | FK violation. |
| T16 | Delete a District that is referenced by a Tehsil. | RESTRICT prevents deletion. |
| T17 | Query the public_plot_directory view. | Only the selected public plot fields are returned; personal CNIC/contact details are absent. |
| T18 | Run a transaction with a valid insert followed by ROLLBACK. | The insert is not retained. |

Phase 8 must add trigger/function-specific tests, and Phase 9 must record defects found and fixed. This file is a test plan until the results column and evidence are completed.
