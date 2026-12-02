-- Group E (Surgery) | Master-table reference data
-- Run after database/schema.sql on a fresh imtm2026_cirugia database.
-- Only two master tables are populated: complication_types and operating_rooms.
-- Do not run twice on the same tables (primary keys and room codes are unique).

INSERT INTO `complication_types` (`id_complication_type`, `icd10_code`, `name_es`, `category`, `default_severity`, `is_ssi`, `source_case`, `is_active`) VALUES
(1, 'T81.4', 'Infección del sitio quirúrgico', 'Infection', 'moderate', 1, 10, 1),
(2, 'K65.1', 'Absceso intraabdominal postoperatorio', 'Infection', 'severe', 1, NULL, 1),
(3, 'T81.0', 'Hemorragia o hematoma postoperatorio', 'Bleeding', 'moderate', 0, NULL, 1),
(4, 'T81.3', 'Dehiscencia de herida operatoria', 'Wound', 'moderate', 0, NULL, 1),
(5, 'K43.2', 'Hernia incisional', 'Wound', 'moderate', 0, NULL, 1),
(6, 'T81.2', 'Punción o laceración accidental durante el procedimiento', 'Intraoperative_injury', 'severe', 0, NULL, 1),
(7, 'T81.5', 'Cuerpo extraño dejado accidentalmente', 'Intraoperative_injury', 'critical', 0, NULL, 1),
(8, 'K91.3', 'Obstrucción intestinal postoperatoria', 'Digestive', 'moderate', 0, NULL, 1),
(9, 'I26.9', 'Embolia pulmonar', 'Thromboembolic', 'critical', 0, NULL, 1),
(10, 'T88.2', 'Shock debido a anestesia', 'Anaesthetic', 'critical', 0, NULL, 1),
(11, 'T81.8', 'Otra complicación de procedimiento', 'Other', 'moderate', 0, NULL, 1);

-- Master table: operating_rooms (9 rows)
INSERT INTO `operating_rooms` (`id_OR`, `room_code`, `room_name`, `room_type`, `room_state`, `cost_per_minute`, `daily_available_minutes`) VALUES
(1, 'OR-URG-01', 'Quirófano de urgencias 1', 'Urgent', 'Available', 14.50, 1440),
(2, 'OR-URG-02', 'Quirófano de urgencias 2', 'Urgent', 'Not_available', 14.50, 1440),
(3, 'OR-URG-03', 'Quirófano de urgencias 3', 'Urgent', 'Not_available', 14.50, 1440),
(4, 'OR-PROG-01', 'Quirófano programado 1', 'Programmed', 'Available', 14.50, 480),
(5, 'OR-PROG-02', 'Quirófano programado 2', 'Programmed', 'Available', 14.50, 480),
(6, 'OR-PROG-03', 'Quirófano programado 3', 'Programmed', 'Available', 14.50, 480),
(7, 'OR-PROG-04', 'Quirófano programado 4', 'Programmed', 'Available', 14.50, 480),
(8, 'OR-PROG-05', 'Quirófano programado 5', 'Programmed', 'Available', 14.50, 480),
(9, 'OR-HYB-01', 'Quirófano híbrido 1', 'Hybrid', 'Available', 14.50, 480);
