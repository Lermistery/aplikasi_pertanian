-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 02, 2025 at 08:42 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `pertanian_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `plants`
--

CREATE TABLE `plants` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `location` varchar(100) NOT NULL,
  `date` date NOT NULL,
  `notes` text DEFAULT NULL,
  `reminder_time` varchar(5) DEFAULT '07:00',
  `last_watered` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `plants`
--

INSERT INTO `plants` (`id`, `user_id`, `name`, `location`, `date`, `notes`, `reminder_time`, `last_watered`) VALUES
(2, 2, 'Kebun Sawit', 'Cangkuang', '2025-12-02', 'di tanggal sekian panen, di tanggal sekian jangan lupa kasih pupuk, ditanggal sekian disiram', '07:00', '2025-12-02 14:24:43'),
(3, 2, 'Kebun Pisang', 'dimana mana hatiku senang', '2025-12-02', 'jangan lupa kasih pupuk ditanggal sekian, terus cek di tanggal sekian takut ada hama nempel di tanaman, terus dipanen tanggal sekian', '07:00', '2025-12-02 14:24:43'),
(4, 3, 'Kebun Ganja', 'dimana weh kepo', '2025-12-02', 'cair bos cair', '02:15', '2025-12-02 14:28:30'),
(5, 3, 'Pohon Pisang', 'pohon pisang itu mencurigakan jenderal', '2025-12-02', '', '14:18', '2025-12-02 14:24:43'),
(9, 3, 'Singkong', 'Lahan orang', '2025-12-02', 'senggol dong', '07:00', '2025-12-02 14:24:43'),
(10, 3, 'megapaus', 'laut', '2025-12-02', 'info lawan', '07:00', '2025-12-02 14:29:38'),
(11, 5, 'Mobile Legends', 'Land Of Down', '2025-12-02', '', '08:00', '2025-12-02 14:32:45');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `email` varchar(100) NOT NULL,
  `role` enum('user','admin') NOT NULL,
  `level` int(11) DEFAULT 1,
  `xp` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `email`, `role`, `level`, `xp`) VALUES
(1, 'admin', 'admin123', '', 'admin', 1, 0),
(2, 'bahlil', 'wowo123', 'mutedtai@gmail.com', 'user', 20, 254),
(3, 'crypto', 'cryptonaik00', 'gtanjay739@gmail.com', 'user', 5, 120),
(4, 'asdaw', 'awdiajwnd7654', 'aiwndiawnd@yahoo.com', 'user', 1, 0),
(5, 'argus', 'argusmabar66@', 'awudbhabwd@email.com', 'user', 1, 110);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `plants`
--
ALTER TABLE `plants`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `plants`
--
ALTER TABLE `plants`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `plants`
--
ALTER TABLE `plants`
  ADD CONSTRAINT `plants_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
