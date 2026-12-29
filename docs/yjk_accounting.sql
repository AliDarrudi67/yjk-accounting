-- phpMyAdmin SQL Dump
-- version 5.1.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 29, 2026 at 07:19 PM
-- Server version: 10.4.21-MariaDB
-- PHP Version: 7.4.25

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `yjk_accounting`
--

-- --------------------------------------------------------

--
-- Table structure for table `attendance_day_settings`
--

CREATE TABLE `attendance_day_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `attendance_date` date NOT NULL,
  `late_approved` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- Table structure for table `punches`
--

CREATE TABLE `punches` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `punch_date` date NOT NULL,
  `punch_time` time NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `punches`
--

INSERT INTO `punches` (`id`, `user_id`, `punch_date`, `punch_time`, `created_at`, `updated_at`) VALUES
(1, 1, '2026-09-23', '11:05:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(2, 1, '2026-09-23', '11:34:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(3, 1, '2026-09-23', '11:41:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(4, 1, '2026-09-23', '13:14:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(5, 1, '2026-09-23', '13:27:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(6, 1, '2026-09-23', '14:38:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(7, 1, '2026-09-23', '15:31:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(8, 1, '2026-09-23', '18:03:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(9, 1, '2026-09-23', '18:11:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(10, 1, '2026-09-23', '18:29:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(11, 1, '2026-09-23', '19:20:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(12, 1, '2026-09-23', '19:52:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(13, 1, '2026-09-24', '08:13:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(14, 1, '2026-09-24', '09:38:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(15, 1, '2026-09-24', '09:53:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(16, 1, '2026-09-24', '11:32:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(17, 1, '2026-09-24', '11:39:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(18, 1, '2026-09-24', '15:28:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(19, 1, '2026-09-26', '09:13:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(20, 1, '2026-09-26', '09:21:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(21, 1, '2026-09-26', '09:33:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(22, 1, '2026-09-26', '11:30:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(23, 1, '2026-09-26', '11:38:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(24, 1, '2026-09-26', '13:14:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(25, 1, '2026-09-26', '13:37:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(26, 1, '2026-09-26', '17:40:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(27, 1, '2026-09-27', '11:44:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(28, 1, '2026-09-27', '11:50:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(29, 1, '2026-09-27', '11:57:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(30, 1, '2026-09-27', '14:36:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(31, 1, '2026-09-27', '14:56:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(32, 1, '2026-09-27', '18:37:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(33, 1, '2026-09-27', '19:06:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(34, 1, '2026-09-27', '20:07:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(35, 1, '2026-09-28', '08:04:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(36, 1, '2026-09-28', '09:18:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(37, 1, '2026-09-28', '09:27:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(38, 1, '2026-09-28', '11:26:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(39, 1, '2026-09-28', '11:35:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(40, 1, '2026-09-28', '14:58:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(41, 1, '2026-09-28', '15:14:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(42, 1, '2026-09-28', '16:28:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(43, 1, '2026-09-29', '08:39:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(44, 1, '2026-09-29', '09:36:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(45, 1, '2026-09-29', '09:47:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(46, 1, '2026-09-29', '11:33:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(47, 1, '2026-09-29', '11:42:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(48, 1, '2026-09-29', '15:04:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(49, 1, '2026-09-29', '15:26:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(50, 1, '2026-09-29', '16:58:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(51, 1, '2026-09-30', '09:33:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(52, 1, '2026-09-30', '09:47:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(53, 1, '2026-09-30', '09:58:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(54, 1, '2026-09-30', '11:33:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(55, 1, '2026-09-30', '11:41:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(56, 1, '2026-09-30', '13:23:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(57, 1, '2026-09-30', '13:38:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(58, 1, '2026-09-30', '16:11:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(59, 1, '2026-10-01', '08:47:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(60, 1, '2026-10-01', '09:34:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(61, 1, '2026-10-01', '09:47:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(62, 1, '2026-10-01', '11:27:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(63, 1, '2026-10-01', '11:38:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(64, 1, '2026-10-01', '13:29:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(65, 1, '2026-10-01', '13:48:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52'),
(66, 1, '2026-10-01', '17:02:00', '2026-10-02 18:59:52', '2026-10-02 18:59:52');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `token` text DEFAULT NULL,
  `daily_minutes` smallint(5) UNSIGNED NOT NULL DEFAULT 450,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `token`, `daily_minutes`, `created_at`) VALUES
(1, 'darrudi', '$2y$10$MV2DrrVyDspv.FFyBiXUqOUS6mp1IaAzCbXlTmLOP33P9y.9ZgMV2', '1bf65f6e408661ef66f4453227ef30edda658f93be90ffa461fe96c9f18fa522', 0, '2026-10-02 18:33:57');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `attendance_day_settings`
--
ALTER TABLE `attendance_day_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_user_attendance_date` (`user_id`,`attendance_date`);

--
-- Indexes for table `punches`
--
ALTER TABLE `punches`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_date` (`user_id`,`punch_date`),
  ADD KEY `idx_user_date_time` (`user_id`,`punch_date`,`punch_time`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `attendance_day_settings`
--
ALTER TABLE `attendance_day_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `punches`
--
ALTER TABLE `punches`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=67;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `attendance_day_settings`
--
ALTER TABLE `attendance_day_settings`
  ADD CONSTRAINT `fk_attendance_day_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `punches`
--
ALTER TABLE `punches`
  ADD CONSTRAINT `fk_punches_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
