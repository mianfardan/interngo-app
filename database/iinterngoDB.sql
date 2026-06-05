-- ============================================================
--  InternGo Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS interngo
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE interngo;

-- ------------------------------------------------------------
-- 1. USERS
-- ------------------------------------------------------------
CREATE TABLE users (
    id            VARCHAR(36)   NOT NULL,
    name          VARCHAR(100)  NOT NULL,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    password_hash VARCHAR(255)  NOT NULL,
    role          ENUM('seeker','provider') NOT NULL DEFAULT 'seeker',
    phone         VARCHAR(20)   NULL,
    bio           TEXT          NULL,
    university    VARCHAR(150)  NULL,   -- seeker only
    company       VARCHAR(150)  NULL,   -- provider only
    company_logo  VARCHAR(500)  NULL,   -- provider only
    created_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
                                        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);

-- ------------------------------------------------------------
-- 2. USER SKILLS  (normalised from UserModel.skills[])
-- ------------------------------------------------------------
CREATE TABLE user_skills (
    id      INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    user_id VARCHAR(36)   NOT NULL,
    skill   VARCHAR(100)  NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY uq_user_skill (user_id, skill)
);

-- ------------------------------------------------------------
-- 3. INTERNSHIPS
--    Merges Internship + InternshipModel (all fields, union)
-- ------------------------------------------------------------
CREATE TABLE internships (
    id                VARCHAR(36)    NOT NULL,
    provider_id       VARCHAR(36)    NOT NULL,           -- FK → users
    title             VARCHAR(200)   NOT NULL,
    company           VARCHAR(150)   NOT NULL,
    company_initials  VARCHAR(5)     NOT NULL DEFAULT '',
    company_logo      VARCHAR(500)   NULL,
    location          VARCHAR(200)   NOT NULL,
    duration          VARCHAR(50)    NOT NULL,           -- e.g. "3 months"
    salary            DECIMAL(10,2)  NULL,               -- NULL = unpaid
    salary_label      VARCHAR(100)   NULL,               -- e.g. "PKR 20,000/month"
    description       TEXT           NOT NULL,
    category          VARCHAR(80)    NOT NULL,
    type              ENUM('Full-time','Part-time','Flexible',
                           'Remote','On-site','Hybrid')
                                     NOT NULL DEFAULT 'Full-time',
    is_remote         TINYINT(1)     NOT NULL DEFAULT 0,
    is_active         TINYINT(1)     NOT NULL DEFAULT 1,
    is_featured       TINYINT(1)     NOT NULL DEFAULT 0,
    is_draft          TINYINT(1)     NOT NULL DEFAULT 0,
    color_index       TINYINT        NOT NULL DEFAULT 0,
    applicants_count  INT UNSIGNED   NOT NULL DEFAULT 0,
    posted_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deadline          DATETIME       NULL,
    created_at        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP
                                             ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (provider_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_category  (category),
    INDEX idx_is_draft  (is_draft),
    INDEX idx_is_active (is_active)
);

-- ------------------------------------------------------------
-- 4. INTERNSHIP SKILLS  (normalised from internship.skills[])
-- ------------------------------------------------------------
CREATE TABLE internship_skills (
    id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
    internship_id  VARCHAR(36)  NOT NULL,
    skill          VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (internship_id) REFERENCES internships(id) ON DELETE CASCADE,
    UNIQUE KEY uq_intern_skill (internship_id, skill)
);

-- ------------------------------------------------------------
-- 5. INTERNSHIP REQUIREMENTS  (normalised from internship.requirements[])
-- ------------------------------------------------------------
CREATE TABLE internship_requirements (
    id             INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    internship_id  VARCHAR(36)   NOT NULL,
    requirement    VARCHAR(500)  NOT NULL,
    sort_order     TINYINT       NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    FOREIGN KEY (internship_id) REFERENCES internships(id) ON DELETE CASCADE
);

-- ------------------------------------------------------------
-- 6. APPLICATIONS
-- ------------------------------------------------------------
CREATE TABLE applications (
    id                VARCHAR(36)  NOT NULL,
    internship_id     VARCHAR(36)  NOT NULL,
    internship_title  VARCHAR(200) NOT NULL,   -- denormalised for quick display
    company           VARCHAR(150) NOT NULL,   -- denormalised for quick display
    applicant_id      VARCHAR(36)  NOT NULL,   -- FK → users
    applicant_name    VARCHAR(100) NOT NULL,
    applicant_email   VARCHAR(150) NOT NULL,
    applicant_role    VARCHAR(150) NOT NULL DEFAULT 'Student',
    status            ENUM('pending','reviewed','shortlisted',
                           'accepted','rejected')
                                   NOT NULL DEFAULT 'pending',
    applied_date      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (internship_id) REFERENCES internships(id) ON DELETE CASCADE,
    FOREIGN KEY (applicant_id)  REFERENCES users(id)       ON DELETE CASCADE,
    UNIQUE KEY uq_one_application (internship_id, applicant_id),
    INDEX idx_status (status)
);

-- ------------------------------------------------------------
-- 7. SAVED INTERNSHIPS  (seeker's saved/bookmarked list)
-- ------------------------------------------------------------
CREATE TABLE saved_internships (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id       VARCHAR(36)  NOT NULL,
    internship_id VARCHAR(36)  NOT NULL,
    saved_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id)       REFERENCES users(id)        ON DELETE CASCADE,
    FOREIGN KEY (internship_id) REFERENCES internships(id)  ON DELETE CASCADE,
    UNIQUE KEY uq_saved (user_id, internship_id)
);

-- ------------------------------------------------------------
-- 8. FAVOURITE INTERNSHIPS  (seeker's favourites/wishlist)
-- ------------------------------------------------------------
CREATE TABLE favourite_internships (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id       VARCHAR(36)  NOT NULL,
    internship_id VARCHAR(36)  NOT NULL,
    added_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id)       REFERENCES users(id)        ON DELETE CASCADE,
    FOREIGN KEY (internship_id) REFERENCES internships(id)  ON DELETE CASCADE,
    UNIQUE KEY uq_favourite (user_id, internship_id)
);

USE interngo;

INSERT INTO internships (
    id,
    provider_id,
    title,
    company,
    company_initials,
    company_logo,
    location,
    duration,
    salary,
    salary_label,
    description,
    category,
    type,
    is_remote,
    is_active,
    is_featured,
    is_draft,
    color_index,
    applicants_count,
    deadline
)
VALUES
(
    'int-001',
    'user-001',
    'Frontend Developer Intern',
    'Tech Solutions',
    'TS',
    NULL,
    'Lahore, Pakistan',
    '3 months',
    20000,
    'PKR 20,000/month',
    'Work with React and build modern UI components.',
    'Software Development',
    'Remote',
    1,
    1,
    1,
    0,
    1,
    5,
    '2026-06-30 00:00:00'
),
(
    'int-002',
    'user-001',
    'Backend Developer Intern',
    'CodeNest',
    'CN',
    NULL,
    'Islamabad, Pakistan',
    '2 months',
    15000,
    'PKR 15,000/month',
    'Work with Node.js, Express and MySQL APIs.',
    'Backend Development',
    'Full-time',
    0,
    1,
    0,
    0,
    2,
    12,
    '2026-07-15 00:00:00'
),
(
    'int-003',
    'user-002',
    'Mobile App Intern (Flutter)',
    'AppSphere',
    'AS',
    NULL,
    'Remote',
    '3 months',
    NULL,
    'Unpaid Internship',
    'Build Flutter apps and connect APIs.',
    'Mobile Development',
    'Remote',
    1,
    1,
    1,
    0,
    3,
    8,
    '2026-06-20 00:00:00'
);

USE interngo;
select * from  internships


INSERT INTO users (id, name, email, password_hash, role, university, bio) VALUES
  ('u1', 'Alex Johnson', 'alex@example.com',
   '$2b$10$placeholder_hash_seeker', 'seeker',
   'MIT', 'Final-year CS student passionate about mobile dev');
 
INSERT INTO users (id, name, email, password_hash, role, company, bio) VALUES
  ('u2', 'TechCorp Inc.', 'admin@techcorp.com',
   '$2b$10$placeholder_hash_provider', 'provider',
   'TechCorp Inc.', 'Leading tech company building next-gen products');
   
   INSERT INTO user_skills (user_id, skill) VALUES
  ('u1', 'Flutter'), ('u1', 'Dart'), ('u1', 'Firebase'),
  ('u1', 'React'), ('u1', 'Node.js');
  
  
  
  
  
  INSERT INTO internships
  (id, provider_id, title, company, company_initials, location,
   duration, salary_label, description, category, type,
   is_remote, is_active, color_index, deadline)
VALUES
  ('i1','u2','Flutter Developer Intern','TechCorp Inc.','T',
   'San Francisco, CA','3 months','PKR 25,000/month',
   'Join our mobile team and build production Flutter apps.',
   'Technology','Full-time',0,1,0,
   DATE_ADD(NOW(), INTERVAL 30 DAY)),
 
  ('i2','u2','UI/UX Design Intern','CreativeHub','C',
   'Remote','2 months','Unpaid + Certificate',
   'Design beautiful interfaces for our SaaS platform.',
   'Design','Part-time',1,1,1,
   DATE_ADD(NOW(), INTERVAL 45 DAY));
   
   
   INSERT INTO internship_skills (internship_id, skill) VALUES
  ('i1','Flutter'),('i1','Dart'),('i1','Firebase'),('i1','REST APIs'),
  ('i2','Figma'),('i2','Adobe XD'),('i2','Prototyping');
 
INSERT INTO internship_requirements (internship_id, requirement, sort_order) VALUES
  ('i1','Currently enrolled in CS or related degree',1),
  ('i1','Basic Flutter or mobile development knowledge',2),
  ('i2','Portfolio of design work required',1),
  ('i2','Figma proficiency',2);



SELECT * FROM internships;

SELECT * FROM users;