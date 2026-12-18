-- ITDesk | Complete DBMS Project | Veer Dutt | 2510993236 | G-8
-- MySQL 8.0.16+ / MySQL Workbench
-- Run on a fresh database. Existing tables are not dropped.

-- SECTION 1: Schema and feedback validation
CREATE DATABASE IF NOT EXISTS ITDeskDB;
USE ITDeskDB;

CREATE TABLE Department (
    department_id   INT AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL,
    department_code VARCHAR(20)  NOT NULL,
    location        VARCHAR(150) NULL,
    CONSTRAINT pk_department      PRIMARY KEY (department_id),
    CONSTRAINT uq_department_name UNIQUE (department_name),
    CONSTRAINT uq_department_code UNIQUE (department_code)
);

CREATE TABLE Requester (
    requester_id   INT AUTO_INCREMENT,
    department_id  INT          NOT NULL,
    full_name      VARCHAR(120) NOT NULL,
    email          VARCHAR(254) NOT NULL,
    phone          VARCHAR(25)  NULL,
    requester_type VARCHAR(40)  NOT NULL,
    CONSTRAINT pk_requester       PRIMARY KEY (requester_id),
    CONSTRAINT uq_requester_email UNIQUE (email),
    CONSTRAINT fk_requester_dept  FOREIGN KEY (department_id)
        REFERENCES Department(department_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE IT_Staff (
    staff_id       INT AUTO_INCREMENT,
    department_id  INT          NOT NULL,
    full_name      VARCHAR(120) NOT NULL,
    email          VARCHAR(254) NOT NULL,
    role           VARCHAR(60)  NOT NULL,
    specialization VARCHAR(120) NULL,
    CONSTRAINT pk_it_staff       PRIMARY KEY (staff_id),
    CONSTRAINT uq_it_staff_email UNIQUE (email),
    CONSTRAINT fk_staff_dept     FOREIGN KEY (department_id)
        REFERENCES Department(department_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Category (
    category_id   INT AUTO_INCREMENT,
    category_name VARCHAR(80)  NOT NULL,
    description   VARCHAR(500) NULL,
    active_status BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_category      PRIMARY KEY (category_id),
    CONSTRAINT uq_category_name UNIQUE (category_name)
);

CREATE TABLE Priority (
    priority_id             INT AUTO_INCREMENT,
    priority_name           VARCHAR(30)      NOT NULL,
    priority_level          TINYINT UNSIGNED NOT NULL,
    response_time_minutes   INT UNSIGNED     NOT NULL,
    resolution_time_minutes INT UNSIGNED     NOT NULL,
    CONSTRAINT pk_priority       PRIMARY KEY (priority_id),
    CONSTRAINT uq_priority_name  UNIQUE (priority_name),
    CONSTRAINT uq_priority_level UNIQUE (priority_level),
    CONSTRAINT chk_priority_level CHECK (priority_level BETWEEN 1 AND 5),
    CONSTRAINT chk_priority_name  CHECK (priority_name IN ('Critical', 'High', 'Medium', 'Low'))
);

CREATE TABLE Status (
    status_id          INT AUTO_INCREMENT,
    status_name        VARCHAR(40)  NOT NULL,
    status_description VARCHAR(250) NULL,
    CONSTRAINT pk_status      PRIMARY KEY (status_id),
    CONSTRAINT uq_status_name UNIQUE (status_name),
    CONSTRAINT chk_status_name CHECK (
        status_name IN ('Open', 'Assigned', 'In Progress', 'Pending', 'Escalated', 'Resolved', 'Closed')
    )
);

CREATE TABLE Ticket (
    ticket_id         BIGINT AUTO_INCREMENT,
    requester_id      INT          NOT NULL,
    category_id       INT          NOT NULL,
    priority_id       INT          NOT NULL,
    status_id         INT          NOT NULL,
    title             VARCHAR(180) NOT NULL,
    description       TEXT         NOT NULL,
    created_date_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    location          VARCHAR(180) NULL,
    CONSTRAINT pk_ticket          PRIMARY KEY (ticket_id),
    CONSTRAINT fk_ticket_req      FOREIGN KEY (requester_id) REFERENCES Requester(requester_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ticket_cat      FOREIGN KEY (category_id)  REFERENCES Category(category_id)   ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ticket_pri      FOREIGN KEY (priority_id)  REFERENCES Priority(priority_id)   ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ticket_status   FOREIGN KEY (status_id)    REFERENCES Status(status_id)       ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Ticket_Assignment (
    assignment_id          BIGINT AUTO_INCREMENT,
    ticket_id              BIGINT       NOT NULL,
    staff_id               INT          NOT NULL,
    assignment_date_time   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    unassignment_date_time DATETIME     NULL,
    assignment_role        VARCHAR(50)  NOT NULL,
    assignment_remarks     VARCHAR(500) NULL,
    CONSTRAINT pk_assignment      PRIMARY KEY (assignment_id),
    CONSTRAINT uq_assignment_slot UNIQUE (ticket_id, staff_id, assignment_date_time),
    CONSTRAINT chk_assignment_time CHECK (
        unassignment_date_time IS NULL OR unassignment_date_time >= assignment_date_time
    ),
    CONSTRAINT fk_assign_ticket FOREIGN KEY (ticket_id) REFERENCES Ticket(ticket_id)   ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_assign_staff  FOREIGN KEY (staff_id)  REFERENCES IT_Staff(staff_id)  ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Ticket_Status_History (
    history_id          BIGINT AUTO_INCREMENT,
    ticket_id           BIGINT       NOT NULL,
    previous_status_id  INT          NULL,
    new_status_id       INT          NOT NULL,
    changed_by_staff_id INT          NULL,
    changed_date_time   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    remarks             VARCHAR(500) NULL,
    CONSTRAINT pk_status_history PRIMARY KEY (history_id),
    CONSTRAINT fk_hist_ticket    FOREIGN KEY (ticket_id)           REFERENCES Ticket(ticket_id)  ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_hist_prev      FOREIGN KEY (previous_status_id)  REFERENCES Status(status_id)  ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_hist_new       FOREIGN KEY (new_status_id)       REFERENCES Status(status_id)  ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_hist_staff     FOREIGN KEY (changed_by_staff_id) REFERENCES IT_Staff(staff_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE Troubleshooting_Action (
    action_id          BIGINT AUTO_INCREMENT,
    ticket_id          BIGINT   NOT NULL,
    staff_id           INT      NOT NULL,
    action_description TEXT     NOT NULL,
    action_date_time   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_action        PRIMARY KEY (action_id),
    CONSTRAINT fk_action_ticket FOREIGN KEY (ticket_id) REFERENCES Ticket(ticket_id)  ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_action_staff  FOREIGN KEY (staff_id)  REFERENCES IT_Staff(staff_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Escalation (
    escalation_id        BIGINT AUTO_INCREMENT,
    ticket_id            BIGINT           NOT NULL,
    raised_by_staff_id   INT              NULL,
    reason               VARCHAR(500)     NOT NULL,
    escalation_date_time DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    escalation_level     TINYINT UNSIGNED NOT NULL,
    CONSTRAINT pk_escalation     PRIMARY KEY (escalation_id),
    CONSTRAINT chk_esc_level     CHECK (escalation_level >= 1),
    CONSTRAINT fk_esc_ticket     FOREIGN KEY (ticket_id)          REFERENCES Ticket(ticket_id)  ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_esc_staff      FOREIGN KEY (raised_by_staff_id) REFERENCES IT_Staff(staff_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE Resolution (
    resolution_id          BIGINT AUTO_INCREMENT,
    ticket_id              BIGINT   NOT NULL,
    resolved_by_staff_id   INT      NOT NULL,
    resolution_description TEXT     NOT NULL,
    resolution_date_time   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_resolution       PRIMARY KEY (resolution_id),
    CONSTRAINT uq_resolution_ticket UNIQUE (ticket_id),
    CONSTRAINT fk_res_ticket       FOREIGN KEY (ticket_id)            REFERENCES Ticket(ticket_id)  ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_res_staff        FOREIGN KEY (resolved_by_staff_id) REFERENCES IT_Staff(staff_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Feedback (
    feedback_id         BIGINT AUTO_INCREMENT,
    ticket_id           BIGINT           NOT NULL,
    requester_id        INT              NOT NULL,
    rating              TINYINT UNSIGNED NOT NULL,
    comments            VARCHAR(1000)    NULL,
    submitted_date_time DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_feedback        PRIMARY KEY (feedback_id),
    CONSTRAINT uq_feedback_ticket UNIQUE (ticket_id),
    CONSTRAINT chk_feedback_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_fb_ticket       FOREIGN KEY (ticket_id)    REFERENCES Ticket(ticket_id)       ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_fb_requester    FOREIGN KEY (requester_id) REFERENCES Requester(requester_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

DELIMITER //
CREATE TRIGGER trg_feedback_rules
BEFORE INSERT ON Feedback
FOR EACH ROW
BEGIN
    DECLARE v_status_name VARCHAR(40);
    DECLARE v_reporter_id INT;
    SELECT s.status_name, t.requester_id
      INTO v_status_name, v_reporter_id
      FROM Ticket t
      JOIN Status s ON s.status_id = t.status_id
     WHERE t.ticket_id = NEW.ticket_id;

    IF v_status_name NOT IN ('Resolved', 'Closed') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback allowed only for Resolved or Closed tickets';
    END IF;
    IF v_reporter_id <> NEW.requester_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only the reporting requester can submit feedback';
    END IF;
END//
DELIMITER ;

-- SECTION 2: Original sample data

INSERT INTO Department (department_id, department_name, department_code, location) VALUES
(1, 'Computer Science & Engineering', 'CSE', 'Block A, 2nd Floor'),
(2, 'Information Technology Services', 'ITS', 'Admin Wing, Ground Floor'),
(3, 'Electronics & Communication', 'ECE', 'Block B, 1st Floor'),
(4, 'Central Library', 'LIB', 'Knowledge Center'),
(5, 'Administration & Accounts', 'ADM', 'Main Building, 1st Floor');

INSERT INTO Requester (requester_id, department_id, full_name, email, phone, requester_type) VALUES
(1, 1, 'Aarav Verma',   'aarav.verma@college.edu',   '9876501001', 'Student'),
(2, 1, 'Dr. Neha Kapoor','neha.kapoor@college.edu',  '9876501002', 'Faculty'),
(3, 3, 'Rohan Malhotra','rohan.malhotra@college.edu','9876501003', 'Student'),
(4, 4, 'Meera Nair',    'meera.nair@college.edu',    '9876501004', 'Staff'),
(5, 5, 'Suresh Menon',  'suresh.menon@college.edu',  '9876501005', 'Staff');

INSERT INTO IT_Staff (staff_id, department_id, full_name, email, role, specialization) VALUES
(1, 2, 'Vikram Singh',   'vikram.singh@itdesk.edu',   'Network Engineer',     'LAN/Wi-Fi & Firewalls'),
(2, 2, 'Priya Sharma',   'priya.sharma@itdesk.edu',   'Systems Administrator','Windows/Linux & Printers'),
(3, 2, 'Karan Joshi',    'karan.joshi@itdesk.edu',    'Helpdesk Technician',  'Software & Account Access'),
(4, 2, 'Ananya Rao',     'ananya.rao@itdesk.edu',     'Senior IT Lead',       'Server & Escalation Support'),
(5, 1, 'Deepak Kulkarni','deepak.kulkarni@itdesk.edu','Lab Systems Specialist','Lab Workstations');

INSERT INTO Category (category_id, category_name, description, active_status) VALUES
(1, 'Network & Wi-Fi',     'Campus LAN, Wi-Fi connectivity and router issues', TRUE),
(2, 'Hardware & Printers', 'Desktop, projector and printer malfunctions',      TRUE),
(3, 'Software & OS',       'Application crashes, OS updates and installation', TRUE),
(4, 'Account & Access',    'LMS, email and portal login/password resets',      TRUE);

INSERT INTO Priority (priority_id, priority_name, priority_level, response_time_minutes, resolution_time_minutes) VALUES
(1, 'Critical', 1, 15,  120),
(2, 'High',     2, 30,  240),
(3, 'Medium',   3, 120, 1440),
(4, 'Low',      4, 240, 2880);

INSERT INTO Status (status_id, status_name, status_description) VALUES
(1, 'Open',        'Ticket logged and awaiting triage'),
(2, 'Assigned',    'Assigned to one or more IT staff members'),
(3, 'In Progress', 'Active troubleshooting underway'),
(4, 'Pending',     'Awaiting requester reply or external part'),
(5, 'Escalated',   'Escalated to senior IT lead or management'),
(6, 'Resolved',    'Technical fix applied and documented'),
(7, 'Closed',      'Ticket verified and closed');

INSERT INTO Ticket (ticket_id, requester_id, category_id, priority_id, status_id, title, description, created_date_time, location) VALUES
(1, 1, 1, 2, 7, 'Lab 3 Wi-Fi frequent disconnects', 'Wi-Fi drops every 10 minutes in CSE Lab 3',      '2026-10-01 09:15:00', 'Block A, Lab 3'),
(2, 2, 2, 3, 6, 'Faculty room printer paper jam',   'HP LaserJet shows persistent jam error',          '2026-10-03 11:00:00', 'Block A, Room 204'),
(3, 3, 4, 1, 5, 'Portal account locked before exam','Cannot log into exam portal after password reset', '2026-10-05 08:30:00', 'Block B, Exam Cell'),
(4, 4, 3, 3, 3, 'Library catalog software crash',   'OPAC client crashes when scanning barcodes',       '2026-10-07 14:20:00', 'Knowledge Center'),
(5, 1, 3, 4, 1, 'MATLAB license activation prompt', 'Lab PC asks for network license server address',   '2026-10-09 16:00:00', 'Block A, Lab 1');

INSERT INTO Ticket_Assignment (assignment_id, ticket_id, staff_id, assignment_date_time, unassignment_date_time, assignment_role, assignment_remarks) VALUES
(1, 1, 1, '2026-10-01 09:30:00', '2026-10-01 13:00:00', 'Primary Assignee',   'Assigned for AP diagnostics'),
(2, 1, 5, '2026-10-01 10:00:00', '2026-10-01 13:00:00', 'Lab Support',        'Assisted with lab switch port check'),
(3, 2, 2, '2026-10-03 11:30:00', '2026-10-03 15:00:00', 'Primary Assignee',   'Printer roller inspection'),
(4, 3, 3, '2026-10-05 08:40:00', NULL,                  'Initial Technician', 'Checked AD account lock'),
(5, 3, 4, '2026-10-05 09:15:00', NULL,                  'Escalation Lead',    'Handling directory sync override'),
(6, 4, 3, '2026-10-07 14:45:00', NULL,                  'Primary Assignee',   'Investigating OPAC client logs');

INSERT INTO Ticket_Status_History (history_id, ticket_id, previous_status_id, new_status_id, changed_by_staff_id, changed_date_time, remarks) VALUES
(1,  1, NULL, 1, NULL, '2026-10-01 09:15:00', 'Ticket created by requester'),
(2,  1, 1,    2, 1,    '2026-10-01 09:30:00', 'Assigned to Network Engineer'),
(3,  1, 2,    3, 1,    '2026-10-01 09:45:00', 'Started AP channel inspection'),
(4,  1, 3,    6, 1,    '2026-10-01 12:45:00', 'Access point firmware updated'),
(5,  1, 6,    7, 4,    '2026-10-02 09:00:00', 'Requester confirmed stable Wi-Fi'),
(6,  2, NULL, 1, NULL, '2026-10-03 11:00:00', 'Ticket created by requester'),
(7,  2, 1,    2, 2,    '2026-10-03 11:30:00', 'Assigned to Systems Administrator'),
(8,  2, 2,    6, 2,    '2026-10-03 14:50:00', 'Replaced worn pickup roller'),
(9,  3, NULL, 1, NULL, '2026-10-05 08:30:00', 'Ticket created by requester'),
(10, 3, 1,    2, 3,    '2026-10-05 08:40:00', 'Assigned to Helpdesk Technician'),
(11, 3, 2,    5, 3,    '2026-10-05 09:10:00', 'Escalated due to exam urgency'),
(12, 4, NULL, 1, NULL, '2026-10-07 14:20:00', 'Ticket created by requester'),
(13, 4, 1,    3, 3,    '2026-10-07 14:45:00', 'Troubleshooting OPAC crash'),
(14, 5, NULL, 1, NULL, '2026-10-09 16:00:00', 'Ticket created; awaiting assignment');

INSERT INTO Troubleshooting_Action (action_id, ticket_id, staff_id, action_description, action_date_time) VALUES
(1, 1, 1, 'Checked AP signal logs and identified channel interference', '2026-10-01 10:15:00'),
(2, 1, 5, 'Verified switch uplink port stability in Lab 3 rack',       '2026-10-01 11:00:00'),
(3, 2, 2, 'Cleared jammed tray and cleaned feed sensors',              '2026-10-03 12:15:00'),
(4, 3, 3, 'Verified user lockout flag in Active Directory',            '2026-10-05 08:55:00'),
(5, 4, 3, 'Collected Windows Event Viewer crash dump for OPAC client', '2026-10-07 15:10:00');

INSERT INTO Escalation (escalation_id, ticket_id, raised_by_staff_id, reason, escalation_date_time, escalation_level) VALUES
(1, 3, 3, 'SSO token sync failure requires Senior IT Lead privileges', '2026-10-05 09:10:00', 1);

INSERT INTO Resolution (resolution_id, ticket_id, resolved_by_staff_id, resolution_description, resolution_date_time) VALUES
(1, 1, 1, 'Updated AP firmware and switched Lab 3 to non-overlapping 5GHz channel', '2026-10-01 12:45:00'),
(2, 2, 2, 'Replaced worn paper pickup roller and ran 20-page test print',          '2026-10-03 14:50:00');

INSERT INTO Feedback (feedback_id, ticket_id, requester_id, rating, comments, submitted_date_time) VALUES
(1, 1, 1, 5, 'Fast resolution, Wi-Fi is stable now',      '2026-10-02 10:00:00'),
(2, 2, 2, 4, 'Printer works fine after roller change',    '2026-10-04 09:30:00');

-- SECTION 3: Verification queries

SHOW TABLES;
DESCRIBE Ticket;
DESCRIBE Ticket_Assignment;

SELECT t.ticket_id, t.title, r.full_name AS requester, d.department_code,
       c.category_name, p.priority_name, s.status_name
FROM Ticket t
JOIN Requester r  ON r.requester_id  = t.requester_id
JOIN Department d ON d.department_id = r.department_id
JOIN Category c   ON c.category_id   = t.category_id
JOIN Priority p   ON p.priority_id   = t.priority_id
JOIN Status s     ON s.status_id     = t.status_id
ORDER BY t.ticket_id;

SELECT ta.assignment_id, t.ticket_id, t.title, st.full_name AS assigned_staff,
       ta.assignment_role, ta.assignment_date_time
FROM Ticket_Assignment ta
JOIN Ticket t    ON t.ticket_id = ta.ticket_id
JOIN IT_Staff st ON st.staff_id = ta.staff_id
ORDER BY ta.assignment_id;

SELECT h.history_id, COALESCE(ps.status_name, '(initial)') AS prev_status,
       ns.status_name AS new_status, COALESCE(st.full_name, '(system)') AS changed_by,
       h.changed_date_time
FROM Ticket_Status_History h
LEFT JOIN Status ps   ON ps.status_id = h.previous_status_id
JOIN Status ns        ON ns.status_id = h.new_status_id
LEFT JOIN IT_Staff st ON st.staff_id  = h.changed_by_staff_id
WHERE h.ticket_id = 1
ORDER BY h.changed_date_time;

SELECT t.ticket_id, t.title, st.full_name AS staff_member,
       a.action_description, e.escalation_level, e.reason AS escalation_reason
FROM Ticket t
LEFT JOIN Troubleshooting_Action a ON a.ticket_id = t.ticket_id
LEFT JOIN IT_Staff st              ON st.staff_id = a.staff_id
LEFT JOIN Escalation e             ON e.ticket_id = t.ticket_id
WHERE a.action_id IS NOT NULL OR e.escalation_id IS NOT NULL
ORDER BY t.ticket_id, a.action_id;

SELECT t.ticket_id, t.title, st.full_name AS resolved_by,
       res.resolution_description, f.rating, f.comments
FROM Ticket t
JOIN Resolution res ON res.ticket_id = t.ticket_id
JOIN IT_Staff st    ON st.staff_id   = res.resolved_by_staff_id
LEFT JOIN Feedback f ON f.ticket_id  = t.ticket_id
ORDER BY t.ticket_id;

-- SECTION 4: Stored programs
-- Original procedures and audit trigger both log status changes; when used together
-- this produces duplicate history entries. Original report logic retained.

DROP PROCEDURE IF EXISTS sp_audit_sla_breaches;
DELIMITER //
CREATE PROCEDURE sp_audit_sla_breaches(IN p_eval_time DATETIME)
BEGIN
    DECLARE v_done          INT DEFAULT 0;
    DECLARE v_ticket_id     BIGINT;
    DECLARE v_title         VARCHAR(180);
    DECLARE v_priority      VARCHAR(30);
    DECLARE v_status        VARCHAR(40);
    DECLARE v_created       DATETIME;
    DECLARE v_sla_mins      INT;
    DECLARE v_elapsed_mins  INT;
    DECLARE v_sla_state     VARCHAR(30);

    DECLARE cur_active_tickets CURSOR FOR
        SELECT t.ticket_id, t.title, p.priority_name, s.status_name,
               t.created_date_time, p.resolution_time_minutes
        FROM Ticket t
        JOIN Priority p ON p.priority_id = t.priority_id
        JOIN Status s   ON s.status_id   = t.status_id
        WHERE s.status_name NOT IN ('Resolved', 'Closed')
        ORDER BY t.ticket_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_sla_audit;
        RESIGNAL;
    END;

    IF p_eval_time IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Evaluation timestamp cannot be NULL';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_sla_audit;
    CREATE TEMPORARY TABLE tmp_sla_audit (
        ticket_id    BIGINT,
        title        VARCHAR(180),
        priority     VARCHAR(30),
        status_name  VARCHAR(40),
        elapsed_mins INT,
        sla_mins     INT,
        sla_state    VARCHAR(30)
    );

    OPEN cur_active_tickets;
    read_loop: LOOP
        FETCH cur_active_tickets
         INTO v_ticket_id, v_title, v_priority, v_status, v_created, v_sla_mins;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_elapsed_mins = TIMESTAMPDIFF(MINUTE, v_created, p_eval_time);
        IF v_elapsed_mins > v_sla_mins THEN
            SET v_sla_state = 'BREACHED';
        ELSEIF v_elapsed_mins >= (v_sla_mins * 0.8) THEN
            SET v_sla_state = 'WARNING (>=80%)';
        ELSE
            SET v_sla_state = 'WITHIN SLA';
        END IF;

        INSERT INTO tmp_sla_audit
        VALUES (v_ticket_id, v_title, v_priority, v_status, v_elapsed_mins, v_sla_mins, v_sla_state);
    END LOOP;
    CLOSE cur_active_tickets;

    SELECT * FROM tmp_sla_audit ORDER BY elapsed_mins DESC;
    DROP TEMPORARY TABLE IF EXISTS tmp_sla_audit;
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_generate_staff_workload_report;
DELIMITER //
CREATE PROCEDURE sp_generate_staff_workload_report()
BEGIN
    DECLARE v_done          INT DEFAULT 0;
    DECLARE v_staff_id      INT;
    DECLARE v_full_name     VARCHAR(120);
    DECLARE v_role          VARCHAR(60);
    DECLARE v_active_cnt    INT DEFAULT 0;
    DECLARE v_resolved_cnt  INT DEFAULT 0;
    DECLARE v_avg_rating    DECIMAL(3,2) DEFAULT 0.00;

    DECLARE cur_staff CURSOR FOR
        SELECT staff_id, full_name, role
        FROM IT_Staff
        ORDER BY staff_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_staff_workload;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_staff_workload;
    CREATE TEMPORARY TABLE tmp_staff_workload (
        staff_id       INT,
        staff_name     VARCHAR(120),
        role           VARCHAR(60),
        active_tickets INT,
        resolved_count INT,
        avg_rating     DECIMAL(3,2)
    );

    OPEN cur_staff;
    staff_loop: LOOP
        FETCH cur_staff INTO v_staff_id, v_full_name, v_role;
        IF v_done = 1 THEN
            LEAVE staff_loop;
        END IF;

        SELECT COUNT(*) INTO v_active_cnt
        FROM Ticket_Assignment
        WHERE staff_id = v_staff_id AND unassignment_date_time IS NULL;

        SELECT COUNT(*) INTO v_resolved_cnt
        FROM Resolution
        WHERE resolved_by_staff_id = v_staff_id;

        SELECT COALESCE(ROUND(AVG(f.rating), 2), 0.00) INTO v_avg_rating
        FROM Resolution r
        JOIN Feedback f ON f.ticket_id = r.ticket_id
        WHERE r.resolved_by_staff_id = v_staff_id;

        INSERT INTO tmp_staff_workload
        VALUES (v_staff_id, v_full_name, v_role, v_active_cnt, v_resolved_cnt, v_avg_rating);
    END LOOP;
    CLOSE cur_staff;

    SELECT * FROM tmp_staff_workload ORDER BY active_tickets DESC, resolved_count DESC;
    DROP TEMPORARY TABLE IF EXISTS tmp_staff_workload;
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_assign_ticket;
DELIMITER //
CREATE PROCEDURE sp_assign_ticket(
    IN  p_ticket_id     BIGINT,
    IN  p_staff_id      INT,
    IN  p_role          VARCHAR(50),
    IN  p_remarks       VARCHAR(500),
    OUT p_assignment_id BIGINT,
    OUT p_status_msg    VARCHAR(150)
)
BEGIN
    DECLARE v_curr_status_id INT;
    DECLARE v_curr_status    VARCHAR(40);
    DECLARE v_assigned_id    INT;
    DECLARE v_staff_exists   INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_assignment_id = NULL;
        SET p_status_msg = 'ERROR: Database exception occurred; assignment rolled back.';
    END;

    SELECT t.status_id, s.status_name
      INTO v_curr_status_id, v_curr_status
      FROM Ticket t
      JOIN Status s ON s.status_id = t.status_id
     WHERE t.ticket_id = p_ticket_id;

    SELECT COUNT(*) INTO v_staff_exists FROM IT_Staff WHERE staff_id = p_staff_id;
    IF v_staff_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid staff_id: IT staff member does not exist';
    END IF;

    IF v_curr_status IN ('Resolved', 'Closed') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot assign staff to a Resolved or Closed ticket';
    END IF;

    START TRANSACTION;
        INSERT INTO Ticket_Assignment (ticket_id, staff_id, assignment_date_time, assignment_role, assignment_remarks)
        VALUES (p_ticket_id, p_staff_id, NOW(), p_role, p_remarks);
        SET p_assignment_id = LAST_INSERT_ID();

        IF v_curr_status = 'Open' THEN
            SELECT status_id INTO v_assigned_id FROM Status WHERE status_name = 'Assigned';
            UPDATE Ticket SET status_id = v_assigned_id WHERE ticket_id = p_ticket_id;
            INSERT INTO Ticket_Status_History (ticket_id, previous_status_id, new_status_id, changed_by_staff_id, remarks)
            VALUES (p_ticket_id, v_curr_status_id, v_assigned_id, p_staff_id, 'Status updated via sp_assign_ticket');
        END IF;
    COMMIT;

    SET p_status_msg = CONCAT('SUCCESS: Assignment ', p_assignment_id, ' created for Ticket ', p_ticket_id);
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_resolve_and_close_ticket;
DELIMITER //
CREATE PROCEDURE sp_resolve_and_close_ticket(
    IN    p_ticket_id       BIGINT,
    IN    p_staff_id        INT,
    IN    p_resolution_desc TEXT,
    INOUT p_target_status   VARCHAR(40),
    OUT   p_resolution_id   BIGINT
)
BEGIN
    DECLARE v_old_status_id INT;
    DECLARE v_new_status_id INT;

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_resolution_id = NULL;
        SET p_target_status = 'ERROR: Duplicate resolution (ticket already resolved)';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resolution_id = NULL;
        SET p_target_status = 'ERROR: Transaction failed and rolled back';
    END;

    IF p_target_status NOT IN ('Resolved', 'Closed') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'p_target_status must be Resolved or Closed';
    END IF;

    SELECT status_id INTO v_old_status_id FROM Ticket WHERE ticket_id = p_ticket_id;
    SELECT status_id INTO v_new_status_id FROM Status WHERE status_name = p_target_status;

    START TRANSACTION;
        INSERT INTO Resolution (ticket_id, resolved_by_staff_id, resolution_description, resolution_date_time)
        VALUES (p_ticket_id, p_staff_id, p_resolution_desc, NOW());
        SET p_resolution_id = LAST_INSERT_ID();

        UPDATE Ticket_Assignment
           SET unassignment_date_time = NOW()
         WHERE ticket_id = p_ticket_id AND unassignment_date_time IS NULL;

        UPDATE Ticket SET status_id = v_new_status_id WHERE ticket_id = p_ticket_id;

        INSERT INTO Ticket_Status_History (ticket_id, previous_status_id, new_status_id, changed_by_staff_id, remarks)
        VALUES (p_ticket_id, v_old_status_id, v_new_status_id, p_staff_id, 'Resolved via sp_resolve_and_close_ticket');
    COMMIT;
END//
DELIMITER ;

DROP FUNCTION IF EXISTS fn_get_ticket_sla_status;
DELIMITER //
CREATE FUNCTION fn_get_ticket_sla_status(p_ticket_id BIGINT, p_eval_time DATETIME)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_status_name VARCHAR(40);
    DECLARE v_created     DATETIME;
    DECLARE v_sla_mins    INT;
    DECLARE v_elapsed     INT;
    DECLARE v_not_found   INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;

    SELECT s.status_name, t.created_date_time, p.resolution_time_minutes
      INTO v_status_name, v_created, v_sla_mins
      FROM Ticket t
      JOIN Status s   ON s.status_id   = t.status_id
      JOIN Priority p ON p.priority_id = t.priority_id
     WHERE t.ticket_id = p_ticket_id;

    IF v_not_found = 1 THEN
        RETURN 'Invalid Ticket ID';
    END IF;

    IF v_status_name IN ('Resolved', 'Closed') THEN
        RETURN 'Met / Closed';
    END IF;

    SET v_elapsed = TIMESTAMPDIFF(MINUTE, v_created, COALESCE(p_eval_time, NOW()));
    IF v_elapsed > v_sla_mins THEN
        RETURN 'SLA Breached';
    ELSEIF v_elapsed >= (v_sla_mins * 0.8) THEN
        RETURN 'SLA Warning';
    END IF;
    RETURN 'Within SLA';
END//
DELIMITER ;

DROP FUNCTION IF EXISTS fn_calculate_staff_avg_rating;
DELIMITER //
CREATE FUNCTION fn_calculate_staff_avg_rating(p_staff_id INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_avg    DECIMAL(3,2) DEFAULT 0.00;

    SELECT COUNT(*) INTO v_exists FROM IT_Staff WHERE staff_id = p_staff_id;
    IF v_exists = 0 THEN
        RETURN -1.00;
    END IF;

    SELECT COALESCE(ROUND(AVG(f.rating), 2), 0.00)
      INTO v_avg
      FROM Resolution r
      JOIN Feedback f ON f.ticket_id = r.ticket_id
     WHERE r.resolved_by_staff_id = p_staff_id;

    RETURN v_avg;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_ticket_status_audit;
DELIMITER //
CREATE TRIGGER trg_ticket_status_audit
AFTER UPDATE ON Ticket
FOR EACH ROW
BEGIN
    IF OLD.status_id <> NEW.status_id THEN
        INSERT INTO Ticket_Status_History (
            ticket_id, previous_status_id, new_status_id, changed_by_staff_id, changed_date_time, remarks
        ) VALUES (
            NEW.ticket_id, OLD.status_id, NEW.status_id, NULL, NOW(), 'Auto-logged by trg_ticket_status_audit'
        );
    END IF;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_escalation_validate_and_sync;
DELIMITER //
CREATE TRIGGER trg_escalation_validate_and_sync
BEFORE INSERT ON Escalation
FOR EACH ROW
BEGIN
    DECLARE v_status_name VARCHAR(40);
    DECLARE v_esc_status  INT;

    SELECT s.status_name INTO v_status_name
      FROM Ticket t
      JOIN Status s ON s.status_id = t.status_id
     WHERE t.ticket_id = NEW.ticket_id;

    IF v_status_name IN ('Resolved', 'Closed') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot escalate a ticket that is already Resolved or Closed';
    END IF;

    IF NEW.escalation_level < 1 OR NEW.escalation_level > 3 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Escalation level must be between 1 and 3';
    END IF;

    SELECT status_id INTO v_esc_status FROM Status WHERE status_name = 'Escalated';
    UPDATE Ticket SET status_id = v_esc_status WHERE ticket_id = NEW.ticket_id;
END//
DELIMITER ;

-- SECTION 5: Read-only demonstrations

CALL sp_audit_sla_breaches('2026-10-10 10:00:00');

CALL sp_generate_staff_workload_report();

SELECT t.ticket_id, t.title, p.priority_name, s.status_name,
       fn_get_ticket_sla_status(t.ticket_id, '2026-10-10 10:00:00') AS sla_status
FROM Ticket t JOIN Priority p ON p.priority_id=t.priority_id JOIN Status s ON s.status_id=t.status_id ORDER BY t.ticket_id;

SELECT staff_id, full_name, role, fn_calculate_staff_avg_rating(staff_id) AS avg_feedback_rating
FROM IT_Staff ORDER BY staff_id;
