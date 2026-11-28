-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Nov 28, 2026 at 08:02 PM
-- Server version: 8.0.46-cll-lve
-- PHP Version: 8.3.37

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `dehbas_yjk`
--

-- --------------------------------------------------------

--
-- Table structure for table `punches`
--

CREATE TABLE `punches` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` int UNSIGNED NOT NULL,
  `punch_date` date NOT NULL,
  `punch_time` time NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `punches`
--

INSERT INTO `punches` (`id`, `user_id`, `punch_date`, `punch_time`, `created_at`, `updated_at`) VALUES
(1, 1, '2026-11-24', '09:05:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(2, 1, '2026-11-24', '09:35:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(3, 1, '2026-11-24', '09:47:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(4, 1, '2026-11-24', '13:26:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(5, 1, '2026-11-24', '13:44:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(6, 1, '2026-11-24', '16:22:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(7, 1, '2026-11-25', '10:09:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(8, 1, '2026-11-25', '10:22:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(9, 1, '2026-11-25', '10:34:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(10, 1, '2026-11-25', '15:08:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(11, 1, '2026-11-25', '15:21:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(12, 1, '2026-11-25', '16:31:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(13, 1, '2026-11-28', '10:43:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(14, 1, '2026-11-28', '13:37:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(15, 1, '2026-11-28', '13:55:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48'),
(16, 1, '2026-11-28', '16:45:00', '2026-11-28 19:44:48', '2026-11-28 19:44:48');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int UNSIGNED NOT NULL,
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `token` text COLLATE utf8mb4_general_ci,
  `daily_minutes` smallint UNSIGNED NOT NULL DEFAULT '450',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `token`, `daily_minutes`, `created_at`) VALUES
(1, 'darrudi', '$2y$10$MV2DrrVyDspv.FFyBiXUqOUS6mp1IaAzCbXlTmLOP33P9y.9ZgMV2', 'e9fb592e7b4fd27c57759bc5abcbe13caf816d55454fd8badc0ff3ad74ede2a1', 0, '2026-10-02 18:33:57');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `punches`
--
ALTER TABLE `punches`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_user_date_time` (`user_id`,`punch_date`,`punch_time`),
  ADD KEY `idx_user_date` (`user_id`,`punch_date`);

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
-- AUTO_INCREMENT for table `punches`
--
ALTER TABLE `punches`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `punches`
--
ALTER TABLE `punches`
  ADD CONSTRAINT `fk_punches_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
