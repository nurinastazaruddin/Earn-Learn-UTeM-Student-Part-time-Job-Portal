CREATE DATABASE IF NOT EXISTS earn_and_learn
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE earn_and_learn;

-- 1. STUDENT Table
CREATE TABLE STUDENT (
    StudentMatric VARCHAR(20) NOT NULL,
    StudentName   VARCHAR(100) NOT NULL,
    Email         VARCHAR(100) NOT NULL,
    Faculty       VARCHAR(70) NOT NULL,
    PhoneNumber   VARCHAR(20) NOT NULL,
    Password      VARCHAR(255) NOT NULL,
    Programme     VARCHAR(100) NOT NULL,
    PRIMARY KEY (StudentMatric),
    UNIQUE KEY uq_student_email (Email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. HEPA Table (Office of Student Affairs and Alumni)
CREATE TABLE HEPA (
    HEPAID      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    AdminName   VARCHAR(100) NOT NULL,
    Email       VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(20) NOT NULL,
    Password    VARCHAR(255) NOT NULL,
    PRIMARY KEY (HEPAID),
    UNIQUE KEY uq_hepa_email (Email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. PTJ Table (Responsibility Centre)
CREATE TABLE PTJ (
    PTJID   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    HEPAID  INT UNSIGNED NOT NULL,
    PTJName VARCHAR(50) NOT NULL,
    PRIMARY KEY (PTJID),
    KEY idx_ptj_hepa (HEPAID),
    CONSTRAINT fk_ptj_hepa
        FOREIGN KEY (HEPAID) REFERENCES HEPA (HEPAID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. PTJ_EMPLOYEE Table
CREATE TABLE PTJ_EMPLOYEE (
    PTJEmployeeID   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    PTJID           INT UNSIGNED NOT NULL,
    PTJEmployeeName VARCHAR(100) NOT NULL,
    Email           VARCHAR(100) NOT NULL,
    PhoneNumber     VARCHAR(20) NOT NULL,
    Password        VARCHAR(255) NOT NULL,
    PRIMARY KEY (PTJEmployeeID),
    UNIQUE KEY uq_ptj_employee_email (Email),
    KEY idx_ptj_employee_ptj (PTJID),
    CONSTRAINT fk_ptj_employee_ptj
        FOREIGN KEY (PTJID) REFERENCES PTJ (PTJID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. JOB_POSTING Table
CREATE TABLE JOB_POSTING (
    JobID          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    PTJID          INT UNSIGNED NOT NULL,
    JobPosition    VARCHAR(100) NOT NULL,
    Location       VARCHAR(150) NOT NULL,
    WorkingDate    DATE NOT NULL,
    Schedule       VARCHAR(255) NULL,
    PaymentPerHour DECIMAL(8,2) NOT NULL,
    JobVacancy     SMALLINT UNSIGNED NOT NULL,
    JobStatus      ENUM('Open', 'Closed') NOT NULL DEFAULT 'Open',
    PRIMARY KEY (JobID),
    KEY idx_job_posting_ptj (PTJID),
    CONSTRAINT fk_job_posting_ptj
        FOREIGN KEY (PTJID) REFERENCES PTJ (PTJID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. APPLICATION Table
CREATE TABLE APPLICATION (
    ApplicationID          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    StudentMatric          VARCHAR(20) NOT NULL,
    JobID                  INT UNSIGNED NOT NULL,
    ApplicationDate        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ApplicationStatus      ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
    ApplicationDescription VARCHAR(1000) NOT NULL,
    PRIMARY KEY (ApplicationID),
    KEY idx_application_student (StudentMatric),
    KEY idx_application_job (JobID),
    CONSTRAINT fk_application_student
        FOREIGN KEY (StudentMatric) REFERENCES STUDENT (StudentMatric)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_application_job
        FOREIGN KEY (JobID) REFERENCES JOB_POSTING (JobID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. NOTIFICATIONS Table
CREATE TABLE NOTIFICATIONS (
    NotificationID      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    StudentMatric       VARCHAR(20) NOT NULL,
    PTJID               INT UNSIGNED NOT NULL,
    HEPAID              INT UNSIGNED NOT NULL,
    ApplicationID       INT UNSIGNED NOT NULL,
    NotificationTitle   VARCHAR(150) NOT NULL,
    NotificationMessage VARCHAR(500) NOT NULL,
    NotificationDateTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    TimeCreated         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ReadStatus          BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (NotificationID),
    KEY idx_notif_student (StudentMatric),
    KEY idx_notif_ptj (PTJID),
    KEY idx_notif_hepa (HEPAID),
    KEY idx_notif_application (ApplicationID),
    CONSTRAINT fk_notif_student
        FOREIGN KEY (StudentMatric) REFERENCES STUDENT (StudentMatric)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_notif_ptj
        FOREIGN KEY (PTJID) REFERENCES PTJ (PTJID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_notif_hepa
        FOREIGN KEY (HEPAID) REFERENCES HEPA (HEPAID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_notif_application
        FOREIGN KEY (ApplicationID) REFERENCES APPLICATION (ApplicationID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;