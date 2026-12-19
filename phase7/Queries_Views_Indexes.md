# LandTrack-DBMS — Phase 7: Queries, Views and Indexes

**Course:** Database Systems  
**Instructor:** Ahmad Hassan  
**Group:** LandTrack Team  
**Members:** Muhammad Fuzail (bcsf25m037), Hayan Ullah (bcsf25m056)  
**University:** PUCIT, University of the Punjab

---

## 1. Queries Answering Real Domain Questions

*(Note: Sample results are based on the synthetic data generated in Phase 6).*

### A. Multi-Table JOINs (5 Queries, including 1 Outer Join)

**Q1: List all plots along with their Mauza, Tehsil, and District names.**
```sql
SELECT p.plot_id, p.khasra_number, p.area, m.mauza_name, t.tehsil_name, d.district_name
FROM Plot p
JOIN Mauza m ON p.mauza_id = m.mauza_id
JOIN Tehsil t ON m.tehsil_id = t.tehsil_id
JOIN District d ON t.district_id = d.district_id
LIMIT 5;
