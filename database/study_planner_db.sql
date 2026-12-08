-- Study Planner Database
-- MySQL / Aiven

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- =========================================
-- 1. USERS TABLE
-- =========================================

CREATE TABLE `users` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(150) NOT NULL,
    `password_hash` VARCHAR(255) NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP(),

    PRIMARY KEY (`id`),
    UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- =========================================
-- 2. INSERT SAMPLE USER
-- =========================================

INSERT INTO `users`
(`id`, `name`, `email`, `password_hash`, `created_at`)
VALUES
(1, 'Test Student', 'test@student.com',
 'temporary_test_hash', '2026-12-06 02:34:08');


-- =========================================
-- 3. EXAMS TABLE
-- =========================================

CREATE TABLE `exams` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `user_id` INT(11) NOT NULL,
    `subject` VARCHAR(100) NOT NULL,
    `exam_date` DATE NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP(),

    PRIMARY KEY (`id`),
    KEY `fk_exams_user` (`user_id`),

    CONSTRAINT `fk_exams_user`
        FOREIGN KEY (`user_id`)
        REFERENCES `users` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- =========================================
-- 4. INSERT SAMPLE EXAM
-- =========================================

INSERT INTO `exams`
(`id`, `user_id`, `subject`, `exam_date`, `created_at`)
VALUES
(1, 1, 'Mobile Application Development',
 '2026-12-15', '2026-12-06 02:34:08');


-- =========================================
-- 5. TASKS TABLE
-- =========================================

CREATE TABLE `tasks` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `user_id` INT(11) NOT NULL,
    `title` VARCHAR(255) NOT NULL,
    `subject` VARCHAR(100) NOT NULL,
    `priority` ENUM('Low', 'Medium', 'High') DEFAULT 'Medium',
    `due_date` DATE DEFAULT NULL,
    `done` TINYINT(1) DEFAULT 0,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP(),

    PRIMARY KEY (`id`),
    KEY `fk_tasks_user` (`user_id`),

    CONSTRAINT `fk_tasks_user`
        FOREIGN KEY (`user_id`)
        REFERENCES `users` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- =========================================
-- 6. INSERT SAMPLE TASK
-- =========================================

INSERT INTO `tasks`
(`id`, `user_id`, `title`, `subject`, `priority`,
 `due_date`, `done`, `created_at`)
VALUES
(1, 1, 'Complete Database Assignment',
 'Database', 'High', '2026-12-10', 0,
 '2026-12-06 02:34:08');