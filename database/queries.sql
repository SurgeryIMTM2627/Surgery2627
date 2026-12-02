-- Group E (Surgery) | Read-only checks for the deployed schema
-- Run with imtm2026_cirugia selected in phpMyAdmin.

-- Master tables
SELECT id_OR, room_code, room_type, room_state, cost_per_minute, daily_available_minutes
FROM operating_rooms ORDER BY id_OR;

SELECT id_complication_type, icd10_code, name_es, category, default_severity, is_active
FROM complication_types ORDER BY id_complication_type;

-- Table population (transactional tables may be empty initially)
SELECT 'surgical_operations' AS table_name, COUNT(*) AS row_count FROM surgical_operations
UNION ALL SELECT 'operation_team', COUNT(*) FROM operation_team
UNION ALL SELECT 'checklist', COUNT(*) FROM checklist
UNION ALL SELECT 'operation_reschedules', COUNT(*) FROM operation_reschedules
UNION ALL SELECT 'operation_costs', COUNT(*) FROM operation_costs
UNION ALL SELECT 'surgical_reports', COUNT(*) FROM surgical_reports
UNION ALL SELECT 'surgical_report_versions', COUNT(*) FROM surgical_report_versions
UNION ALL SELECT 'surgical_complications', COUNT(*) FROM surgical_complications
UNION ALL SELECT 'sur_interconsultations', COUNT(*) FROM sur_interconsultations;
