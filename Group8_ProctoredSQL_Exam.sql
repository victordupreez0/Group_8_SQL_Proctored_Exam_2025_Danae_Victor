-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Aug 21, 2025 at 01:29 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: ` luxury hotel & resort system`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `AddPaymentForReservation` (IN `p_reservation_id` INT, IN `p_type` ENUM('thirdparty','cash','eft'), IN `p_amount` DECIMAL(10,2))   BEGIN
    DECLARE new_payment_id INT;


    INSERT INTO payments (type, amount, date_paid)
    VALUES (p_type, p_amount, CURDATE());
    SET new_payment_id = LAST_INSERT_ID();

 
    UPDATE reservations
    SET payment_id = new_payment_id,
        status = 'paid'
    WHERE reservation_id = p_reservation_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `AddReservationUnpaid` (IN `p_guest_id` INT, IN `p_room_id` INT, IN `p_service_id` INT, IN `p_check_in` VARCHAR(20), IN `p_check_out` VARCHAR(20), IN `p_status` VARCHAR(20), IN `p_booking_source` VARCHAR(100), IN `p_total_price` DECIMAL(10,2))   BEGIN
  
    INSERT INTO reservations
    (guest_id, room_id, service_id, payment_id,
     check_in_date, check_out_date, reservation_date,
     status, booking_source, total_price)
    VALUES
    (p_guest_id, p_room_id, p_service_id, NULL,
     p_check_in, p_check_out, CURDATE(),
     p_status, p_booking_source, p_total_price);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `CancelReservation` (IN `p_reservation_id` INT)   BEGIN
    UPDATE reservations
    SET status = 'cancelled'
    WHERE reservation_id = p_reservation_id;

    UPDATE rooms
    SET status = 'available'
    WHERE room_id = (SELECT room_id FROM reservations WHERE reservation_id = p_reservation_id);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `GuestOutstandingBalance` (IN `guest_id_input` INT)   BEGIN
  SELECT 
    g.guest_id,
    g.name,
    g.surname,
    r.reservation_id,
    r.total_price,
    IFNULL(p.amount, 0) AS total_paid,
    (CAST(r.total_price AS DECIMAL(10,2)) - IFNULL(p.amount, 0)) AS outstanding_balance
  FROM guest g
  JOIN reservations r 
    ON g.guest_id = r.guest_id
  LEFT JOIN payments p 
    ON r.payment_id = p.payment_id
  WHERE g.guest_id = guest_id_input;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `guest`
--

CREATE TABLE `guest` (
  `guest_id` int(11) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `surname` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `guest`
--

INSERT INTO `guest` (`guest_id`, `name`, `surname`, `email`, `phone`) VALUES
(1, 'Danae', ' Swart', 'danaeswart@gmail.com', ' 0795072640'),
(2, 'Jhon', 'Engles', 'Jhonnyboy@gmail.com', '0264587953'),
(3, 'Mike', 'Wazousky', 'MikeWazz@gmail.com', '0365412987'),
(4, 'Victor', 'du Preez', 'victor.dupreez0@gmail.com', '0799951368'),
(5, 'Lee', 'Wol', 'leewoll@gmail.com', '0237896541'),
(6, 'Rikus', 'Pretorius', 'rikus@gmail.com', '0823509995'),
(7, 'Piet', 'Poggenpoel', 'piet@gmail.com', '0892217775');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL,
  `amount` decimal(10,0) DEFAULT NULL,
  `type` enum('thirdparty','card','eft') DEFAULT NULL,
  `date_paid` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`payment_id`, `amount`, `type`, `date_paid`) VALUES
(1, 7500, '', '2025-08-21'),
(2, 7500, '', '2025-08-21'),
(4, 2500, '', '2025-08-21'),
(5, 2500, 'card', '2025-08-21'),
(6, 2500, '', '2025-08-21');

--
-- Triggers `payments`
--
DELIMITER $$
CREATE TRIGGER `CancelReservationOnPaymentDelete` AFTER DELETE ON `payments` FOR EACH ROW BEGIN
  UPDATE reservations
  SET status = 'cancelled'
  WHERE payment_id = OLD.payment_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `reservations`
--

CREATE TABLE `reservations` (
  `reservation_id` int(11) NOT NULL,
  `guest_id` int(11) NOT NULL,
  `room_id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `payment_id` int(11) DEFAULT NULL,
  `check_in_date` datetime NOT NULL,
  `check_out_date` datetime NOT NULL,
  `reservation_date` datetime NOT NULL,
  `status` varchar(20) NOT NULL,
  `booking_source` varchar(100) NOT NULL,
  `total_price` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `reservations`
--

INSERT INTO `reservations` (`reservation_id`, `guest_id`, `room_id`, `service_id`, `payment_id`, `check_in_date`, `check_out_date`, `reservation_date`, `status`, `booking_source`, `total_price`) VALUES
(13, 3, 5, 2, 1, '2025-09-10 00:00:00', '2025-09-15 00:00:00', '2025-08-21 00:00:00', 'cancelled', 'Website', '7500'),
(16, 1, 2, 3, 6, '2025-09-01 00:00:00', '2025-09-07 00:00:00', '2025-08-21 00:00:00', 'paid', 'website', '2500.00'),
(17, 3, 5, 1, 5, '2025-09-01 00:00:00', '2025-09-07 00:00:00', '2025-08-21 00:00:00', 'pending', 'website', '2500.00');

--
-- Triggers `reservations`
--
DELIMITER $$
CREATE TRIGGER `PreventDoubleBooking` BEFORE INSERT ON `reservations` FOR EACH ROW BEGIN
  IF EXISTS (
    SELECT 1 FROM reservations
    WHERE room_id = NEW.room_id
      AND status = 'confirmed'
      AND (
          (NEW.check_in_date BETWEEN check_in_date AND check_out_date)
          OR (NEW.check_out_date BETWEEN check_in_date AND check_out_date)
      )
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Room already booked for these dates';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `UpdateRoomStatus` AFTER INSERT ON `reservations` FOR EACH ROW BEGIN
  IF NEW.status = 'confirmed' THEN
    UPDATE rooms
    SET status = 'occupied'
    WHERE room_id = NEW.room_id;
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `rooms`
--

CREATE TABLE `rooms` (
  `room_id` int(11) NOT NULL,
  `floor` int(11) NOT NULL,
  `room_type` enum('villa','room','suites') NOT NULL,
  `status` varchar(20) DEFAULT 'available',
  `price` int(11) NOT NULL,
  `room_num` int(11) NOT NULL,
  `sleeps` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rooms`
--

INSERT INTO `rooms` (`room_id`, `floor`, `room_type`, `status`, `price`, `room_num`, `sleeps`) VALUES
(1, 2, 'villa', 'available', 560, 8, 4),
(2, 3, 'room', 'available', 800, 5, 2),
(3, 6, 'room', 'available', 900, 7, 6),
(4, 1, 'villa', 'available', 500, 9, 2),
(5, 7, 'villa', 'available', 800, 2, 6),
(6, 2, 'room', 'available', 800, 10, 2),
(7, 3, 'room', 'available', 700, 8, 6),
(8, 8, 'suites', 'available', 2000, 2, 8),
(9, 8, 'suites', 'available', 3000, 5, 10),
(10, 8, 'suites', 'available', 2500, 6, 8);

-- --------------------------------------------------------

--
-- Table structure for table `services`
--

CREATE TABLE `services` (
  `service_id` int(11) NOT NULL,
  `staff_id` int(11) DEFAULT NULL,
  `price` decimal(10,0) DEFAULT NULL,
  `type` enum('spa','tour guide','fine dining') DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `services`
--

INSERT INTO `services` (`service_id`, `staff_id`, `price`, `type`) VALUES
(1, 1, 1200, 'spa'),
(2, 2, 800, 'fine dining'),
(3, 3, 2000, '');

-- --------------------------------------------------------

--
-- Table structure for table `staff`
--

CREATE TABLE `staff` (
  `name` varchar(50) DEFAULT NULL,
  `surname` varchar(50) DEFAULT NULL,
  `role` enum('front desk','houskeeping','chefs','tour guide') DEFAULT NULL,
  `staff_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `staff`
--

INSERT INTO `staff` (`name`, `surname`, `role`, `staff_id`) VALUES
('Sarah', 'Mokoena', 'front desk', 1),
('David', 'Khumalo', 'front desk', 2),
('Anna', 'Steyn', 'houskeeping', 3),
('Lerato', 'Mabaso', 'houskeeping', 4),
('Marco', 'Giovanni', 'chefs', 5),
('Emily', 'Smith', 'chefs', 6),
('Johan', 'Botha', 'tour guide', 7),
('Fatima', 'Patel', 'tour guide', 8);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `guest`
--
ALTER TABLE `guest`
  ADD PRIMARY KEY (`guest_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `phone` (`phone`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`payment_id`);

--
-- Indexes for table `reservations`
--
ALTER TABLE `reservations`
  ADD PRIMARY KEY (`reservation_id`),
  ADD KEY `guest_id` (`guest_id`),
  ADD KEY `room_id` (`room_id`),
  ADD KEY `service_id` (`service_id`),
  ADD KEY `payment_id` (`payment_id`);

--
-- Indexes for table `rooms`
--
ALTER TABLE `rooms`
  ADD PRIMARY KEY (`room_id`);

--
-- Indexes for table `services`
--
ALTER TABLE `services`
  ADD PRIMARY KEY (`service_id`),
  ADD KEY `staff_id` (`staff_id`);

--
-- Indexes for table `staff`
--
ALTER TABLE `staff`
  ADD PRIMARY KEY (`staff_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `guest`
--
ALTER TABLE `guest`
  MODIFY `guest_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `reservations`
--
ALTER TABLE `reservations`
  MODIFY `reservation_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `rooms`
--
ALTER TABLE `rooms`
  MODIFY `room_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `services`
--
ALTER TABLE `services`
  MODIFY `service_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `staff`
--
ALTER TABLE `staff`
  MODIFY `staff_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `reservations`
--
ALTER TABLE `reservations`
  ADD CONSTRAINT `payment_id` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`payment_id`),
  ADD CONSTRAINT `reservations_ibfk_1` FOREIGN KEY (`guest_id`) REFERENCES `guest` (`guest_id`),
  ADD CONSTRAINT `reservations_ibfk_2` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`room_id`),
  ADD CONSTRAINT `reservations_ibfk_3` FOREIGN KEY (`service_id`) REFERENCES `services` (`service_id`);

--
-- Constraints for table `services`
--
ALTER TABLE `services`
  ADD CONSTRAINT `services_ibfk_1` FOREIGN KEY (`staff_id`) REFERENCES `staff` (`staff_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
