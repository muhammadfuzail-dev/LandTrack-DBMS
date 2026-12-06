# LandTrack-DBMS Data Dictionary

## Table: Plot
| Column Name | Data Type | Meaning | Constraints |
|-------------|-----------|---------|-------------|
| plot_id | SERIAL | Unique identifier for a land plot | PK, NOT NULL |
| mauza_id | INT | Reference to the Mauza (village) | FK → Mauza.mauza_id, NOT NULL |
| land_class_id | INT | Reference to the land classification | FK → LandClass.land_class_id, NOT NULL |
| parent_plot_id | INT | Reference to parent plot (if subdivided) | FK → Plot.plot_id, NULLABLE |
| khasra_number | VARCHAR(30) | Official land record number | NOT NULL |
| area | NUMERIC(12,4) | Area of the plot | CHECK (area > 0) |
| unit | VARCHAR(10) | Unit of measurement (Kanal, Acre, etc.) | NOT NULL |
| created_at | TIMESTAMP | Record creation time | DEFAULT CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | Last update time | NULLABLE |

## Table: Person
| Column Name | Data Type | Meaning | Constraints |
|-------------|-----------|---------|-------------|
| person_id | SERIAL | Unique identifier for a citizen | PK, NOT NULL |
| cnic | VARCHAR(15) | National ID number | UNIQUE, NOT NULL |
| first_name | VARCHAR(50) | First name | NOT NULL |
| last_name | VARCHAR(50) | Last name | NOT NULL |
| date_of_birth | DATE | Date of birth | NULLABLE |
| email | VARCHAR(100) | Email address | UNIQUE, NULLABLE |
| created_at | TIMESTAMP | Record creation time | DEFAULT CURRENT_TIMESTAMP |
