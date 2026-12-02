-- Group E (Surgery) | MySQL 8 setup
-- Schema + reference data (11 complication types, 9 operating rooms).
-- Based on imtm2026_cirugia export, 2026-12-02.
-- Requires shared tables in imtm2026_hospital. Run only on an empty database.

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `imtm2026_cirugia`
--

-- --------------------------------------------------------

--
-- Table structure for table `checklist`
--

CREATE TABLE `checklist` (
  `id_checklist` int NOT NULL,
  `id_operation` int NOT NULL,
  `phase` varchar(20) NOT NULL,
  `checklist_item` varchar(255) NOT NULL,
  `is_completed` tinyint(1) NOT NULL DEFAULT '0',
  `codigo_usuario` varchar(6) DEFAULT NULL,
  `completion_date` datetime DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Table structure for table `complication_types`
--

CREATE TABLE `complication_types` (
  `id_complication_type` int NOT NULL,
  `icd10_code` varchar(20) NOT NULL,
  `name_es` varchar(150) NOT NULL,
  `category` enum('Infection','Bleeding','Wound','Intraoperative_injury','Digestive','Thromboembolic','Anaesthetic','Other') NOT NULL,
  `default_severity` enum('mild','moderate','severe','critical') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'moderate',
  `is_ssi` tinyint(1) NOT NULL DEFAULT '0',
  `source_case` tinyint DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `mod_ajustes`
--

CREATE TABLE `mod_ajustes` (
  `clave` varchar(30) NOT NULL,
  `valor` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `operating_rooms`
--

CREATE TABLE `operating_rooms` (
  `id_OR` int NOT NULL,
  `room_code` varchar(50) NOT NULL,
  `room_name` varchar(100) NOT NULL,
  `room_type` varchar(30) NOT NULL,
  `room_state` varchar(30) NOT NULL DEFAULT 'Available',
  `cost_per_minute` decimal(6,2) NOT NULL DEFAULT '14.50',
  `daily_available_minutes` int NOT NULL DEFAULT '480'
) ;

-- --------------------------------------------------------

--
-- Table structure for table `operation_costs`
--

CREATE TABLE `operation_costs` (
  `id_operation_cost` int NOT NULL,
  `id_operation` int NOT NULL,
  `cost_concept` varchar(30) NOT NULL,
  `concept_description` varchar(150) DEFAULT NULL,
  `billing_unit` varchar(30) NOT NULL,
  `quantity` decimal(10,2) NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `line_total` decimal(12,2) GENERATED ALWAYS AS (round((`quantity` * `unit_price`),2)) STORED,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ;

-- --------------------------------------------------------

--
-- Table structure for table `operation_reschedules`
--

CREATE TABLE `operation_reschedules` (
  `id_reschedule` int NOT NULL,
  `id_operation` int NOT NULL,
  `previous_room_id` int DEFAULT NULL,
  `new_room_id` int DEFAULT NULL,
  `previous_start` datetime DEFAULT NULL,
  `previous_end` datetime DEFAULT NULL,
  `new_start` datetime DEFAULT NULL,
  `new_end` datetime DEFAULT NULL,
  `reason_code` varchar(30) NOT NULL,
  `reason_text` text NOT NULL,
  `displaced_by_operation_id` int DEFAULT NULL,
  `decided_by` varchar(6) NOT NULL,
  `decided_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ;

-- --------------------------------------------------------

--
-- Table structure for table `operation_team`
--

CREATE TABLE `operation_team` (
  `id_operation_team` int NOT NULL,
  `id_operation` int NOT NULL,
  `codigo_usuario` varchar(6) NOT NULL,
  `role_in_operation` varchar(30) NOT NULL,
  `is_lead` tinyint(1) NOT NULL DEFAULT '0'
) ;

-- --------------------------------------------------------

--
-- Table structure for table `surgical_complications`
--

CREATE TABLE `surgical_complications` (
  `id_complication` int NOT NULL,
  `id_operation` int NOT NULL,
  `reported_by` varchar(6) NOT NULL,
  `readmission_episode_id` int DEFAULT NULL,
  `id_complication_type` int NOT NULL,
  `severity` varchar(20) NOT NULL DEFAULT 'moderate',
  `detected_at` datetime NOT NULL,
  `description` text
) ;

-- --------------------------------------------------------

--
-- Table structure for table `surgical_operations`
--

CREATE TABLE `surgical_operations` (
  `id_operation` int NOT NULL,
  `id_episode` int NOT NULL,
  `id_OR` int DEFAULT NULL,
  `parent_operation_id` int DEFAULT NULL,
  `codigo_snomed` varchar(18) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `priority_level` varchar(30) NOT NULL,
  `operation_status` varchar(20) NOT NULL DEFAULT 'Waiting',
  `indicated_by` varchar(6) NOT NULL,
  `indicated_at` datetime NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `scheduled_start` datetime DEFAULT NULL,
  `scheduled_end` datetime DEFAULT NULL,
  `surgery_start_at` datetime DEFAULT NULL,
  `surgery_end_at` datetime DEFAULT NULL,
  `actual_room_start` datetime DEFAULT NULL,
  `actual_room_end` datetime DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Table structure for table `surgical_reports`
--

CREATE TABLE `surgical_reports` (
  `id_report` int NOT NULL,
  `id_operation` int NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `current_version` int NOT NULL,
  `status_r` varchar(20) NOT NULL DEFAULT 'Draft',
  `signed_by` varchar(6) DEFAULT NULL,
  `signed_at` datetime DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Table structure for table `surgical_report_versions`
--

CREATE TABLE `surgical_report_versions` (
  `id_report_version` int NOT NULL,
  `id_report` int NOT NULL,
  `version_number` int NOT NULL,
  `codigo_usuario` varchar(6) NOT NULL,
  `report_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `report_content` text NOT NULL,
  `is_ai_generated` tinyint(1) NOT NULL DEFAULT '0',
  `reviewed_by` varchar(6) DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Table structure for table `sur_auditory_log`
--

CREATE TABLE `sur_auditory_log` (
  `id_audit` int NOT NULL,
  `codigo_usuario` varchar(6) NOT NULL,
  `profile_role` varchar(30) DEFAULT NULL,
  `action_type` varchar(100) NOT NULL,
  `target_table` varchar(100) NOT NULL,
  `target_id` varchar(50) DEFAULT NULL,
  `request_summary` text,
  `generated_sql` text,
  `response_summary` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sur_interconsultations`
--

CREATE TABLE `sur_interconsultations` (
  `id_interconsultation` int NOT NULL,
  `id_episode` int NOT NULL,
  `id_operation` int DEFAULT NULL,
  `requesting_user` varchar(6) NOT NULL,
  `requested_specialty` varchar(150) NOT NULL,
  `responding_user` varchar(6) DEFAULT NULL,
  `urgency` varchar(10) NOT NULL DEFAULT 'Routine',
  `status_ic` varchar(20) NOT NULL DEFAULT 'Pending',
  `outcome` varchar(30) DEFAULT NULL,
  `cost` decimal(10,2) NOT NULL DEFAULT '0.00',
  `request_date` datetime NOT NULL,
  `scheduled_at` datetime DEFAULT NULL,
  `response_date` datetime DEFAULT NULL,
  `reason` text NOT NULL,
  `response` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `checklist`
--
ALTER TABLE `checklist`
  ADD PRIMARY KEY (`id_checklist`),
  ADD KEY `idx_checklist_operation` (`id_operation`),
  ADD KEY `fk_checklist_usuario` (`codigo_usuario`);

--
-- Indexes for table `complication_types`
--
ALTER TABLE `complication_types`
  ADD PRIMARY KEY (`id_complication_type`),
  ADD UNIQUE KEY `icd10_code` (`icd10_code`);

--
-- Indexes for table `mod_ajustes`
--
ALTER TABLE `mod_ajustes`
  ADD PRIMARY KEY (`clave`);

--
-- Indexes for table `operating_rooms`
--
ALTER TABLE `operating_rooms`
  ADD PRIMARY KEY (`id_OR`),
  ADD UNIQUE KEY `room_code` (`room_code`);

--
-- Indexes for table `operation_costs`
--
ALTER TABLE `operation_costs`
  ADD PRIMARY KEY (`id_operation_cost`),
  ADD KEY `fk_costs_operation` (`id_operation`);

--
-- Indexes for table `operation_reschedules`
--
ALTER TABLE `operation_reschedules`
  ADD PRIMARY KEY (`id_reschedule`),
  ADD KEY `idx_resched_operation` (`id_operation`),
  ADD KEY `idx_resched_decided_at` (`decided_at`),
  ADD KEY `fk_resched_prev_room` (`previous_room_id`),
  ADD KEY `fk_resched_new_room` (`new_room_id`),
  ADD KEY `fk_resched_displaced_by` (`displaced_by_operation_id`),
  ADD KEY `fk_resched_decided_by` (`decided_by`);

--
-- Indexes for table `operation_team`
--
ALTER TABLE `operation_team`
  ADD PRIMARY KEY (`id_operation_team`),
  ADD UNIQUE KEY `uq_operation_user` (`id_operation`,`codigo_usuario`),
  ADD KEY `fk_team_user` (`codigo_usuario`);

--
-- Indexes for table `surgical_complications`
--
ALTER TABLE `surgical_complications`
  ADD PRIMARY KEY (`id_complication`),
  ADD KEY `fk_complication_operation` (`id_operation`),
  ADD KEY `fk_complication_type` (`id_complication_type`),
  ADD KEY `fk_complication_user` (`reported_by`);

--
-- Indexes for table `surgical_operations`
--
ALTER TABLE `surgical_operations`
  ADD PRIMARY KEY (`id_operation`),
  ADD KEY `idx_op_episode` (`id_episode`),
  ADD KEY `idx_op_room_schedule` (`id_OR`,`scheduled_start`,`scheduled_end`),
  ADD KEY `fk_operation_procedure` (`codigo_snomed`),
  ADD KEY `fk_parent_operation` (`parent_operation_id`),
  ADD KEY `fk_operation_indicated_by` (`indicated_by`);

--
-- Indexes for table `surgical_reports`
--
ALTER TABLE `surgical_reports`
  ADD PRIMARY KEY (`id_report`),
  ADD UNIQUE KEY `id_operation` (`id_operation`),
  ADD KEY `fk_report_signed_by` (`signed_by`);

--
-- Indexes for table `surgical_report_versions`
--
ALTER TABLE `surgical_report_versions`
  ADD PRIMARY KEY (`id_report_version`),
  ADD UNIQUE KEY `uq_report_version` (`id_report`,`version_number`),
  ADD KEY `fk_report_version_user` (`codigo_usuario`),
  ADD KEY `fk_report_version_reviewer` (`reviewed_by`);

--
-- Indexes for table `sur_auditory_log`
--
ALTER TABLE `sur_auditory_log`
  ADD PRIMARY KEY (`id_audit`),
  ADD KEY `idx_audit_target` (`target_table`,`target_id`),
  ADD KEY `idx_audit_created_at` (`created_at`),
  ADD KEY `fk_sur_audit_usuario` (`codigo_usuario`);

--
-- Indexes for table `sur_interconsultations`
--
ALTER TABLE `sur_interconsultations`
  ADD PRIMARY KEY (`id_interconsultation`),
  ADD KEY `idx_sur_ic_episode` (`id_episode`),
  ADD KEY `idx_sur_ic_status` (`status_ic`),
  ADD KEY `fk_sur_ic_operation` (`id_operation`),
  ADD KEY `fk_sur_ic_req_user` (`requesting_user`),
  ADD KEY `fk_sur_ic_resp_user` (`responding_user`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `checklist`
--
ALTER TABLE `checklist`
  MODIFY `id_checklist` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `complication_types`
--
ALTER TABLE `complication_types`
  MODIFY `id_complication_type` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `operating_rooms`
--
ALTER TABLE `operating_rooms`
  MODIFY `id_OR` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `operation_costs`
--
ALTER TABLE `operation_costs`
  MODIFY `id_operation_cost` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `operation_reschedules`
--
ALTER TABLE `operation_reschedules`
  MODIFY `id_reschedule` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `operation_team`
--
ALTER TABLE `operation_team`
  MODIFY `id_operation_team` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `surgical_complications`
--
ALTER TABLE `surgical_complications`
  MODIFY `id_complication` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `surgical_operations`
--
ALTER TABLE `surgical_operations`
  MODIFY `id_operation` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `surgical_reports`
--
ALTER TABLE `surgical_reports`
  MODIFY `id_report` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `surgical_report_versions`
--
ALTER TABLE `surgical_report_versions`
  MODIFY `id_report_version` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sur_auditory_log`
--
ALTER TABLE `sur_auditory_log`
  MODIFY `id_audit` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sur_interconsultations`
--
ALTER TABLE `sur_interconsultations`
  MODIFY `id_interconsultation` int NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `checklist`
--
ALTER TABLE `checklist`
  ADD CONSTRAINT `fk_checklist_operation` FOREIGN KEY (`id_operation`) REFERENCES `surgical_operations` (`id_operation`),
  ADD CONSTRAINT `fk_checklist_usuario` FOREIGN KEY (`codigo_usuario`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`);

--
-- Constraints for table `operation_costs`
--
ALTER TABLE `operation_costs`
  ADD CONSTRAINT `fk_costs_operation` FOREIGN KEY (`id_operation`) REFERENCES `surgical_operations` (`id_operation`);

--
-- Constraints for table `operation_reschedules`
--
ALTER TABLE `operation_reschedules`
  ADD CONSTRAINT `fk_resched_decided_by` FOREIGN KEY (`decided_by`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`),
  ADD CONSTRAINT `fk_resched_displaced_by` FOREIGN KEY (`displaced_by_operation_id`) REFERENCES `surgical_operations` (`id_operation`),
  ADD CONSTRAINT `fk_resched_new_room` FOREIGN KEY (`new_room_id`) REFERENCES `operating_rooms` (`id_OR`),
  ADD CONSTRAINT `fk_resched_operation` FOREIGN KEY (`id_operation`) REFERENCES `surgical_operations` (`id_operation`),
  ADD CONSTRAINT `fk_resched_prev_room` FOREIGN KEY (`previous_room_id`) REFERENCES `operating_rooms` (`id_OR`);

--
-- Constraints for table `operation_team`
--
ALTER TABLE `operation_team`
  ADD CONSTRAINT `fk_team_operation` FOREIGN KEY (`id_operation`) REFERENCES `surgical_operations` (`id_operation`),
  ADD CONSTRAINT `fk_team_user` FOREIGN KEY (`codigo_usuario`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`);

--
-- Constraints for table `surgical_complications`
--
ALTER TABLE `surgical_complications`
  ADD CONSTRAINT `fk_complication_operation` FOREIGN KEY (`id_operation`) REFERENCES `surgical_operations` (`id_operation`),
  ADD CONSTRAINT `fk_complication_type` FOREIGN KEY (`id_complication_type`) REFERENCES `complication_types` (`id_complication_type`),
  ADD CONSTRAINT `fk_complication_user` FOREIGN KEY (`reported_by`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`);

--
-- Constraints for table `surgical_operations`
--
ALTER TABLE `surgical_operations`
  ADD CONSTRAINT `fk_operation_indicated_by` FOREIGN KEY (`indicated_by`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`),
  ADD CONSTRAINT `fk_operation_procedure` FOREIGN KEY (`codigo_snomed`) REFERENCES `imtm2026_hospital`.`comun_snomed_procedimientos` (`codigo_snomed`),
  ADD CONSTRAINT `fk_operation_room` FOREIGN KEY (`id_OR`) REFERENCES `operating_rooms` (`id_OR`),
  ADD CONSTRAINT `fk_parent_operation` FOREIGN KEY (`parent_operation_id`) REFERENCES `surgical_operations` (`id_operation`);

--
-- Constraints for table `surgical_reports`
--
ALTER TABLE `surgical_reports`
  ADD CONSTRAINT `fk_report_operation` FOREIGN KEY (`id_operation`) REFERENCES `surgical_operations` (`id_operation`),
  ADD CONSTRAINT `fk_report_signed_by` FOREIGN KEY (`signed_by`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`);

--
-- Constraints for table `surgical_report_versions`
--
ALTER TABLE `surgical_report_versions`
  ADD CONSTRAINT `fk_report_version_report` FOREIGN KEY (`id_report`) REFERENCES `surgical_reports` (`id_report`),
  ADD CONSTRAINT `fk_report_version_reviewer` FOREIGN KEY (`reviewed_by`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`),
  ADD CONSTRAINT `fk_report_version_user` FOREIGN KEY (`codigo_usuario`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`);

--
-- Constraints for table `sur_auditory_log`
--
ALTER TABLE `sur_auditory_log`
  ADD CONSTRAINT `fk_sur_audit_usuario` FOREIGN KEY (`codigo_usuario`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`);

--
-- Constraints for table `sur_interconsultations`
--
ALTER TABLE `sur_interconsultations`
  ADD CONSTRAINT `fk_sur_ic_operation` FOREIGN KEY (`id_operation`) REFERENCES `surgical_operations` (`id_operation`),
  ADD CONSTRAINT `fk_sur_ic_req_user` FOREIGN KEY (`requesting_user`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`),
  ADD CONSTRAINT `fk_sur_ic_resp_user` FOREIGN KEY (`responding_user`) REFERENCES `imtm2026_hospital`.`comun_usuarios` (`codigo_usuario`);

-- Master table reference data from the same 2026-12-02 export.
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

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
