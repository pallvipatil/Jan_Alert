-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 23, 2026 at 04:24 AM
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
-- Database: `jan_alert_db`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_verify_crime_alerts_summary` ()   BEGIN
    SELECT
        COUNT(*) AS total_records,
        SUM(CASE WHEN status = 'active' AND (expiry_date IS NULL OR expiry_date >= NOW()) THEN 1 ELSE 0 END) AS active_records,
        SUM(CASE WHEN verification_status = 'verified' THEN 1 ELSE 0 END) AS verified_records,
        SUM(CASE WHEN expiry_date IS NOT NULL AND expiry_date < NOW() THEN 1 ELSE 0 END) AS expired_records,
        SUM(CASE WHEN verification_status = 'verified' AND status = 'active' AND (expiry_date IS NULL OR expiry_date >= NOW()) THEN 1 ELSE 0 END) AS public_visible_records
    FROM crime_alerts;

    SELECT
        cc.category_id,
        cc.category_name_en,
        COUNT(ca.id) AS active_verified_count
    FROM crime_categories cc
    LEFT JOIN crime_alerts ca
        ON ca.category_id = cc.category_id
        AND ca.verification_status = 'verified'
        AND ca.status = 'active'
        AND (ca.expiry_date IS NULL OR ca.expiry_date >= NOW())
    WHERE cc.is_active = 1
    GROUP BY cc.category_id, cc.category_name_en
    ORDER BY cc.category_id ASC;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `ai_analysis`
--

CREATE TABLE `ai_analysis` (
  `analysis_id` int(11) NOT NULL,
  `report_id` int(11) NOT NULL,
  `suspicious_score` decimal(5,2) DEFAULT 0.00,
  `suspicious_status` varchar(50) DEFAULT NULL,
  `duplicate_found` tinyint(1) DEFAULT 0,
  `duplicate_details` text DEFAULT NULL,
  `admin_review_required` tinyint(1) DEFAULT 0,
  `analyzed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ai_analysis`
--

INSERT INTO `ai_analysis` (`analysis_id`, `report_id`, `suspicious_score`, `suspicious_status`, `duplicate_found`, `duplicate_details`, `admin_review_required`, `analyzed_at`) VALUES
(6, 6, 10.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:09:19'),
(7, 1, 0.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:10:18'),
(8, 2, 10.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:10:18'),
(9, 3, 10.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:10:18'),
(10, 4, 10.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:10:18'),
(11, 5, 0.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:10:18'),
(12, 7, 0.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:10:18'),
(13, 8, 0.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 14:10:18'),
(14, 9, 10.00, 'LOW_RISK', 0, '[]', 0, '2026-12-21 16:08:59'),
(15, 10, 10.00, 'LOW_RISK', 1, '[{\"location_match\":true,\"report_id\":9,\"similarity_score\":100,\"status\":\"POSSIBLE_DUPLICATE\",\"time_match\":true}]', 1, '2026-12-21 16:12:31'),
(16, 11, 0.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 10:36:57'),
(17, 12, 0.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 14:08:01'),
(18, 13, 20.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 14:22:46'),
(19, 14, 20.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 14:24:25'),
(20, 15, 20.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 14:41:39'),
(21, 16, 20.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 14:53:24'),
(22, 17, 20.00, 'LOW_RISK', 1, '[{\"location_match\":true,\"report_id\":16,\"similarity_score\":100,\"status\":\"POSSIBLE_DUPLICATE\",\"time_match\":true}]', 1, '2026-12-22 14:53:54'),
(23, 18, 20.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 15:16:20'),
(24, 19, 20.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 15:27:09'),
(25, 20, 20.00, 'LOW_RISK', 0, '[]', 0, '2026-12-22 15:30:43');

-- --------------------------------------------------------

--
-- Table structure for table `alerts`
--

CREATE TABLE `alerts` (
  `id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `category` varchar(64) NOT NULL DEFAULT 'public_safety',
  `severity` enum('critical','high','moderate','info') NOT NULL DEFAULT 'info',
  `location` varchar(255) NOT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `source` varchar(150) DEFAULT 'JAN_ALERT Control Room',
  `verification_status` enum('pending','verified','rejected') NOT NULL DEFAULT 'pending',
  `status` enum('draft','published','archived') NOT NULL DEFAULT 'draft',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `published_at` datetime DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `source_report_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `alerts`
--

INSERT INTO `alerts` (`id`, `title`, `description`, `category`, `severity`, `location`, `latitude`, `longitude`, `source`, `verification_status`, `status`, `is_active`, `created_at`, `published_at`, `updated_at`, `source_report_id`) VALUES
(3, 'Flood Alert', 'Heavy rainfall has caused waterlogging near the main area.', 'emergency', 'info', 'Sangli', 16.8503000, 74.5949000, 'JAN_ALERT Control Room', 'verified', 'published', 1, '2026-12-22 18:31:25', '2026-12-21 22:04:25', '2026-12-22 18:31:25', 1),
(4, 'Heavy Rain Alert', 'Heavy rainfall reported in the area.', 'emergency', 'info', 'Sangali', 16.7050000, 74.5949000, 'JAN_ALERT Control Room', 'verified', 'published', 1, '2026-12-22 18:31:25', '2026-12-16 19:48:07', '2026-12-22 18:31:25', 2),
(5, 'Road Damage Alert', 'Road damaged due to heavy rainfall.', 'public_safety', 'info', 'Kolhapur', 16.4130000, 72.9970000, 'JAN_ALERT Control Room', 'verified', 'published', 1, '2026-12-22 18:31:25', '2026-12-17 14:30:57', '2026-12-22 18:31:25', 3),
(6, 'Chemical Leak Alert', 'A possible chemical leak has been reported. The area needs attention.', 'emergency', 'info', 'Tasgaon', 17.0330000, 74.5900000, 'JAN_ALERT Control Room', 'verified', 'published', 1, '2026-12-22 18:31:25', '2026-12-21 22:14:36', '2026-12-22 18:31:25', 7),
(7, 'Water Crisis', 'Monsoon failure', 'emergency', 'info', 'Latur', NULL, NULL, 'JAN_ALERT Control Room', 'verified', 'published', 1, '2026-12-22 18:31:25', '2026-12-22 23:29:43', '2026-12-22 18:31:25', 20);

-- --------------------------------------------------------

--
-- Table structure for table `alert_approval_logs`
--

CREATE TABLE `alert_approval_logs` (
  `id` int(11) NOT NULL,
  `alert_id` int(11) NOT NULL,
  `action` varchar(64) NOT NULL,
  `previous_status` varchar(32) DEFAULT NULL,
  `new_status` varchar(32) NOT NULL,
  `approved_by` int(11) DEFAULT NULL,
  `approval_notes` text DEFAULT NULL,
  `approved_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `alert_instructions`
--

CREATE TABLE `alert_instructions` (
  `id` int(11) NOT NULL,
  `instruction_code` varchar(80) DEFAULT NULL,
  `alert_id` int(11) DEFAULT NULL,
  `category_id` int(11) DEFAULT NULL,
  `instruction_type` enum('before','during','after','precautions','warnings') NOT NULL,
  `instruction_title` varchar(160) NOT NULL,
  `instruction_description` text NOT NULL,
  `language_code` varchar(10) NOT NULL DEFAULT 'en',
  `display_order` int(11) NOT NULL DEFAULT 1,
  `is_general_guidance` tinyint(1) NOT NULL DEFAULT 1,
  `is_approved` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `alert_instructions`
--

INSERT INTO `alert_instructions` (`id`, `instruction_code`, `alert_id`, `category_id`, `instruction_type`, `instruction_title`, `instruction_description`, `language_code`, `display_order`, `is_general_guidance`, `is_approved`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1283, 'GEN-CAT1-BEFORE-EN', NULL, 1, 'before', 'Prepare Flood Emergency Kit', 'Keep drinking water, dry food, flashlight, medicines, and waterproof document copies ready.', 'en', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1284, 'GEN-CAT1-DURING-EN', NULL, 1, 'during', 'Move to Higher Ground', 'Switch off main electrical supply and evacuate to safe elevated shelter immediately.', 'en', 2, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1285, 'GEN-CAT1-PREC-EN', NULL, 1, 'precautions', 'Avoid Moving Floodwater', 'Never walk or drive across flooded roads, bridges, or open drains.', 'en', 3, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1286, 'GEN-CAT1-BEFORE-MR', NULL, 1, 'before', 'पूर आपत्कालीन किट तयार ठेवा', 'पिण्याचे पाणी, कोरडे अन्न, टॉर्च, औषधे आणि महत्त्वाची कागदपत्रे जलरोधक पिशवीत ठेवा.', 'mr', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1287, 'GEN-CAT1-DURING-MR', NULL, 1, 'during', 'उंच सुरक्षित स्थळी जा', 'मुख्य वीज पुरवठा बंद करा आणि तात्काळ सुरक्षित उंच ठिकाणी स्थलांतर करा.', 'mr', 2, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1288, 'GEN-CAT1-BEFORE-HI', NULL, 1, 'before', 'बाढ़ आपातकालीन किट तैयार रखें', 'पीने का पानी, सूखा भोजन, टॉर्च, दवाइयां और दस्तावेज़ वाटरप्रूफ बैग में रखें।', 'hi', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1289, 'GEN-CAT2-BEFORE-EN', NULL, 2, 'before', 'Check Drainage Around Home', 'Clear rooftop gutters and avoid parking vehicles in low-lying basements.', 'en', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1290, 'GEN-CAT2-DURING-EN', NULL, 2, 'during', 'Stay Indoors Safely', 'Avoid wading through stagnant water and stay clear of fallen electric poles.', 'en', 2, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1291, 'GEN-CAT2-WARN-MR', NULL, 2, 'warnings', 'विद्युत तारांपासून दूर राहा', 'पाण्यात तुटलेल्या किंवा लोंबकळणाऱ्या वीज तारांपासून दूर राहा आणि ११२ वर कळवा.', 'mr', 3, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1292, 'GEN-CAT2-DURING-HI', NULL, 2, 'during', 'सुरक्षित रूप से घर के अंदर रहें', 'जलभराव वाली सड़कों और बिजली के खंभों से दूर रहें।', 'hi', 2, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1293, 'GEN-CAT3-DURING-EN', NULL, 3, 'during', 'Evacuate & Stay Low', 'Use stairs instead of elevators, stay low under smoke, and dial 101 or 112.', 'en', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1294, 'GEN-CAT3-PREC-EN', NULL, 3, 'precautions', 'Prevent Electrical Overload', 'Turn off gas cylinders and unplug overloaded electrical appliances before leaving.', 'en', 2, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1295, 'GEN-CAT3-DURING-MR', NULL, 3, 'during', 'लिफ्ट वापरू नका, जिन्याचा वापर करा', 'धूर असल्यास खाली वाकून बाहेर पडा आणि १०१ किंवा ११२ वर संपर्क साधा.', 'mr', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1296, 'GEN-CAT3-DURING-HI', NULL, 3, 'during', 'लिफ्ट का उपयोग न करें, सीढ़ियों से निकलें', 'धुएं में नीचे झुककर बाहर निकलें और तुरंत 101 या 112 पर कॉल करें।', 'hi', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1297, 'GEN-CAT4-DURING-EN', NULL, 4, 'during', 'Drop, Cover, and Hold On', 'Drop to hands and knees, cover your head under sturdy furniture, and stay away from glass.', 'en', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1298, 'GEN-CAT4-AFTER-EN', NULL, 4, 'after', 'Inspect Utilities Before Re-entry', 'Check for gas leaks and structural cracks before re-entering damaged buildings.', 'en', 2, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1299, 'GEN-CAT4-DURING-MR', NULL, 4, 'during', 'खाली बसा, डोके झाका आणि आधार धरा', 'मजबूत टेबलाखाली आश्रय घ्या आणि काचेच्या खिडक्यांपासून दूर राहा.', 'mr', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1300, 'GEN-CAT4-DURING-HI', NULL, 4, 'during', 'झुकें, सिर ढकें और मजबूती से पकड़ें', 'मजबूत मेज़ के नीचे शरण लें और खिड़कियों व भारी अलमारियों से दूर रहें।', 'hi', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1301, 'GEN-CAT5-PREC-EN', NULL, 5, 'precautions', 'Follow Official Police Detours', 'Use verified alternate highways, maintain lane discipline, and keep emergency lanes open.', 'en', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1302, 'GEN-CAT5-PREC-MR', NULL, 5, 'precautions', 'वाहतूक पोलिसांच्या पर्यायी मार्गाचा वापर करा', 'आपत्कालीन वाहनांसाठी रस्ता मोकळा ठेवा आणि अधिकृत सूचनांचे पालन करा.', 'mr', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1303, 'GEN-CAT5-PREC-HI', NULL, 5, 'precautions', 'आधिकारिक यातायात डायवर्जन का पालन करें', 'आपातकालीन वाहनों के लिए रास्ता खुला रखें और सुरक्षित वैकल्पिक मार्ग चुनें।', 'hi', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1304, 'GEN-CAT6-BEFORE-EN', NULL, 6, 'before', 'Watch Slope Warning Signs', 'Notice sudden cracks on hillsides, tilted trees, or muddy spring seepage.', 'en', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1305, 'GEN-CAT6-DURING-EN', NULL, 6, 'during', 'Evacuate Slope Zones Immediately', 'Move away from steep hillsides and valley bottoms toward open safe shelters.', 'en', 2, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1306, 'GEN-CAT6-DURING-MR', NULL, 6, 'during', 'डोंगरउतारावरून तात्काळ सुरक्षित ठिकाणी जा', 'दरडीच्या संभाव्य क्षेत्रापासून दूर खुल्या व सुरक्षित स्थळी आश्रय घ्या.', 'mr', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1307, 'GEN-CAT6-DURING-HI', NULL, 6, 'during', 'पहाड़ी ढलानों से तुरंत सुरक्षित स्थान पर जाएं', 'भूस्खलन संभावित ढलानों और घाट मार्गों से दूर सुरक्षित आश्रय लें।', 'hi', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1308, 'GEN-CAT7-PREC-EN', NULL, 7, 'precautions', 'Dial Unified Helpline 112', 'Call 112 (Emergency), 101 (Fire), or 108 (Ambulance) during any active public emergency.', 'en', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1309, 'GEN-CAT7-PREC-MR', NULL, 7, 'precautions', 'तातडीच्या मदतीसाठी ११२ डायल करा', 'पोलीस, अग्निशमन किंवा रुग्णवाहिका मदतीसाठी ११२ वर संपर्क साधा आणि अधिकृत माहिती तपासा.', 'mr', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(1310, 'GEN-CAT7-PREC-HI', NULL, 7, 'precautions', 'आपातकाल में 112 डायल करें', 'पुलिस, अग्निशमन या एम्बुलेंस सहायता के लिए 112 पर कॉल करें और अफवाहों से बचें।', 'hi', 1, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `alert_notifications`
--

CREATE TABLE `alert_notifications` (
  `id` int(11) NOT NULL,
  `notification_code` varchar(64) DEFAULT NULL,
  `alert_id` int(11) NOT NULL,
  `category_id` int(11) DEFAULT NULL,
  `notification_title` varchar(200) NOT NULL,
  `notification_message` text NOT NULL,
  `notification_type` varchar(50) NOT NULL DEFAULT 'emergency',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `is_demo` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `alert_source_references`
--

CREATE TABLE `alert_source_references` (
  `id` int(11) NOT NULL,
  `reference_code` varchar(64) DEFAULT NULL,
  `alert_id` int(11) NOT NULL,
  `source_id` int(11) NOT NULL,
  `source_title` varchar(200) NOT NULL,
  `source_url` varchar(500) NOT NULL,
  `evidence_document_path` varchar(500) DEFAULT NULL,
  `verification_notes` text DEFAULT NULL,
  `verified_by` int(11) DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL,
  `verification_status` enum('PENDING','VERIFIED','REJECTED') NOT NULL DEFAULT 'PENDING',
  `source_reference_number` varchar(120) DEFAULT NULL,
  `source_published_at` datetime DEFAULT NULL,
  `retrieved_at` datetime DEFAULT NULL,
  `is_demo_reference` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `alert_verification_logs`
--

CREATE TABLE `alert_verification_logs` (
  `id` int(11) NOT NULL,
  `alert_id` int(11) NOT NULL,
  `source_reference_id` int(11) DEFAULT NULL,
  `action` varchar(64) DEFAULT 'VERIFICATION_UPDATE',
  `previous_status` varchar(32) DEFAULT NULL,
  `new_status` varchar(32) NOT NULL,
  `verified_by` int(11) DEFAULT NULL,
  `verification_notes` text DEFAULT NULL,
  `verified_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `app_content_pages`
--

CREATE TABLE `app_content_pages` (
  `id` int(11) NOT NULL,
  `slug` varchar(80) NOT NULL,
  `title` varchar(180) NOT NULL,
  `content` mediumtext NOT NULL,
  `language` varchar(10) NOT NULL DEFAULT 'en',
  `version` varchar(20) NOT NULL DEFAULT '1.0',
  `status` enum('DRAFT','REVIEW','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  `updated_by` int(11) DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `app_content_pages`
--

INSERT INTO `app_content_pages` (`id`, `slug`, `title`, `content`, `language`, `version`, `status`, `updated_by`, `updated_at`) VALUES
(10, 'about-jan-alert', 'About JAN_ALERT', '1. Application Overview\nJAN_ALERT (Android Package: com.example.janalert) is a public safety and emergency information application designed to help citizens access reliable safety guidance, preparedness resources, and verified emergency alerts.\n\n2. Platform Purpose & Verification Standards\nEmergency alerts displayed to citizens are published only after passing the JAN_ALERT backend verification and administrative approval workflow. JAN_ALERT operates solely as a citizen information and awareness platform. It does not replace emergency dispatch services, police departments, fire brigades, hospitals, or government disaster authorities. JAN_ALERT is not officially operated, certified, or endorsed by any government department unless explicitly documented.\n\n3. Main Application Modules & Features\n\nA. Emergency Alerts\n- Flood Alerts\n- Heavy Rainfall\n- Fire Alerts\n- Earthquake\n- Road Blockage\n- Landslide\n- Other Emergencies\n\nB. Public Safety\n- Flood Safety\n- Fire Safety\n- Road Safety\n- Women Safety\n- Child Safety\n- Disaster Preparedness\n- Emergency Guidelines\n\nC. Government Information\n- Public civic information\n- Government announcements\n- Official reference sources and links\n\nD. Crime Alerts\n- Authorized and verified public safety advisories.\n\nE. Citizen Account & Support Features\n- User Registration & Secure Login\n- Guest Access Mode\n- Profile Management & Photo Upload\n- Language Preferences\n- Notification & Location Preferences\n- Saved Safety Articles\n- Help & Support Ticket Submission & History\n\n4. Supported Languages\nJAN_ALERT supports English, Marathi (मराठी), and Hindi (हिंदी).\n\n5. Emergency Reminder\nIn any active life-safety emergency, immediately dial national emergency helpline 112 (or local Police/Fire 101/Ambulance 108) and follow directives from local authorities.\n\n6. Support Contact\nFor inquiries or assistance, registered users may submit a request via the in-app Help & Support screen.\nSupport Email: [Pending Official Support Email Configuration]\nAdministrative Office: [Pending Official Address Configuration]', 'en', '1.0', 'PUBLISHED', NULL, '2026-12-18 09:52:36'),
(11, 'privacy-policy', 'Privacy Policy', '1. Introduction\nThis Privacy Policy explains how JAN_ALERT (Android Package: com.example.janalert) and its PHP/MySQL backend (jan_alert_db) collect, store, and handle information when you use the application as a registered citizen or guest user.\n\n2. Information We Collect\nWe collect only the information needed to provide citizen account access, safety preferences, support resolution, and anonymized article view metrics.\n\n3. Account Information\nWhen registering or updating a citizen account, we collect:\n- Full Name\n- Email Address\n- Mobile Number\n- Password (stored strictly as a cryptographic hash via PHP password_hash(); plaintext passwords are never stored or returned).\n\n4. Profile Information\nRegistered citizens may optionally upload a profile picture (stored as an image asset path on the backend server), view their account status, and manage their preferred language.\n\n5. Language Preferences\nYour selected language code (en, mr, or hi) is stored locally on your device so it persists across restarts, and is synchronized with user_preferences in jan_alert_db when signed in.\n\n6. Location Permission and Usage\nLocation access is optional and requires your explicit Android runtime permission. JAN_ALERT does NOT continuously track your location in the background. When you tap to detect your current locality, the app performs a foreground locality lookup only. You may also manually enter or select your District, Taluka, and Village in Location Preferences without granting GPS permission.\n\n7. Notification Preferences\nRegistered users can toggle notification categories (Emergency Alerts, Critical Alerts, Public Safety Updates, Nearby Emergency Notifications, and General Announcements), which are stored per user in user_notification_settings. On Android 13+, device notification permission (POST_NOTIFICATIONS) is requested only when needed.\n\n8. Device Information and Push Notification Tokens\nDuring login, optional device metadata (device_info) is recorded in user_sessions for session management. The backend database includes a user_devices table structured to store device platform and notification tokens for future push delivery.\n\n9. Support Requests\nWhen you submit a ticket through Help & Support, your ticket number, subject, category, message, status, and any official administrator response are stored in support_tickets linked to your account.\n\n10. Emergency Alert and Safety Article Usage\nRegistered citizens can save/bookmark alerts and Public Safety articles. Viewing a safety article records a view entry using your user ID (if signed in) or an anonymous local guest session UUID (if using Guest Mode).\n\n11. How Information Is Used\nCollected data is used strictly to authenticate sessions, display verified local alerts and safety resources, personalize language and district preferences, synchronize bookmarks, and respond to citizen support requests.\n\n12. Data Storage\nServer records are stored in the jan_alert_db MySQL database on the JAN_ALERT backend server, and non-sensitive offline caches (such as Public Safety articles and language settings) are stored in Android SharedPreferences.\n\n13. Data Security\nPasswords are stored using strong one-way hashing (password_hash()). Authentication tokens are stored server-side as SHA-256 hashes (user_sessions) and, on Android when Remember Me is enabled, encrypted locally using Android Keystore AES-GCM (or kept solely in volatile memory when Remember Me is disabled). Database queries use PDO prepared statements. Production deployments enforce HTTPS transport; local LAN development builds may connect over local HTTP for testing.\n\n14. Data Sharing\nYour account details, incident reports, and support tickets are accessible to authorized JAN_ALERT backend administrators and verifiers only as needed to operate, moderate, verify, or resolve requests. If you tap an external official source link, that request is handled directly by the external website.\n\n15. Third-Party Services\nWhen location permission is granted, locality lookup uses Android location services / Google Play Services Location and Android Geocoder. Opening external government reference links launches your device browser to third-party domains.\n\n16. Firebase Cloud Messaging Notice\nFirebase Cloud Messaging (FCM) is NOT integrated or active in this application build. Although backend endpoints exist to store device registration readiness, live push notifications are not sent unless FCM is properly configured in a future build.\n\n17. Location Data Handling\nPrecise GPS coordinates are never stored persistently without your action, and manual District/Taluka/Village preferences can be updated or cleared anytime in Location Preferences.\n\n18. Guest Mode Privacy\nGuest users can browse verified public alerts, view Public Safety articles, change language, and view legal/information pages without registration or submitting personal account data. Authenticated actions (editing profile, saving permanent bookmarks, syncing notification settings, and support ticket history) require a registered account.\n\n19. Data Retention\nAccount details, preferences, bookmarks, and support tickets remain stored while your account is active. Logging out revokes the active server session token in user_sessions and clears local authentication tokens and user-specific cached data.\n\n20. User Rights\nRegistered users may inspect and update their name, email, mobile number, profile picture, language, location preferences, and notification settings directly within Profile & Settings.\n\n21. Account Deletion Requests\nRegistered users may request permanent deletion of their account and associated personal records by submitting a support request under Help & Support (Category: Account Issue) or by contacting the configured support administrator.\n\n22. Children\'s Privacy\nJAN_ALERT is not intended for registration by children under 13 years of age without parent or guardian supervision, and we do not knowingly collect registration data from children.\n\n23. Changes to This Policy\nUpdates to this Privacy Policy will be published through the app_content_pages backend service with an updated version number and timestamp.\n\n24. Contact and Support\nUse the in-app Help & Support feature or reach the administrator once configured:\nSupport Email: [Pending Official Support Email Configuration]\nSupport Phone: [Pending Official Support Phone Configuration]\nContact Address: [Pending Official Contact Address Configuration]', 'en', '1.0', 'PUBLISHED', NULL, '2026-12-18 09:52:36'),
(12, 'terms-and-conditions', 'Terms and Conditions', '1. Acceptance of Terms\nBy installing, accessing, or using JAN_ALERT (Android Package: com.example.janalert), either as a registered citizen or as a guest user, you agree to be bound by these Terms and Conditions.\n\n2. About JAN_ALERT\nJAN_ALERT is a public safety awareness and emergency information application that aggregates verified emergency alerts, official reference links, public safety guides, and citizen reporting/support tools. JAN_ALERT does not claim government certification or official governmental authorization unless explicitly documented.\n\n3. Eligibility\nYou must provide accurate information and comply with applicable local laws when registering or submitting content through JAN_ALERT.\n\n4. User Registration\nTo access citizen features such as incident reporting, profile customization, permanent bookmarks, synced preferences, and support tickets, you must register with a valid name, email address, and 10-digit Indian mobile number.\n\n5. Account Responsibility\nYou are responsible for safeguarding your login credentials and all activity performed under your account. Standard citizen accounts cannot self-assign ADMIN or VERIFIER privileges.\n\n6. Guest Access\nGuest Mode permits read-only access to public alerts, safety articles, nearby emergency directories, language settings, and information pages without creating an account. Authenticated features remain restricted until sign-in.\n\n7. Emergency Alerts Disclaimer\nJAN_ALERT IS NOT AN EMERGENCY RESPONSE OR DISPATCH SERVICE. In the event of an actual flood, fire, medical crisis, earthquake, crime, or life-threatening emergency, immediately contact official emergency responders (112, Police, Fire 101, Ambulance 108, or local hospitals) instead of relying solely on this application.\n\n8. Verification of Information\nPublic emergency alerts shown in JAN_ALERT follow a verification and approval workflow before publication. Nevertheless, critical directives during rapidly evolving situations should always be cross-checked directly against linked official authorities.\n\n9. Government and Official Sources\nReference links, titles, and URLs citing official agencies (such as disaster management authorities, meteorological departments, police, or ministries) belong solely to their respective organizations. JAN_ALERT is not responsible for the availability or content of external sites.\n\n10. Public Safety Information\nEducational safety articles (Flood Safety, Fire Safety, Road Safety, Women Safety, Child Safety, Disaster Preparedness, and Emergency Guidelines) are provided strictly for general public awareness and do not replace professional medical, legal, or rescue instruction.\n\n11. Crime Alert Information\nCrime-related advisories displayed in the application reflect verified public-safety notices published by authorized administrators.\n\n12. User Responsibilities\nUsers must act lawfully, provide truthful information when submitting incident reports or support tickets, and respect community safety.\n\n13. Prohibited Activities\nYou may not attempt unauthorized access to backend APIs, probe server infrastructure, upload executable or malicious files, impersonate other citizens or administrators, or tamper with verification workflows.\n\n14. False Information and Misuse\nSubmitting fabricated emergency reports, spreading false warnings, or abusing reporting/support channels is strictly prohibited and may result in immediate account suspension or legal reporting where required.\n\n15. Location Services\nLocation-based features operate only after your consent via Android permissions or manual District/Taluka/Village entry. Accuracy depends on device sensors, network availability, and user-provided details.\n\n16. Notifications\nNotification settings record your alert preferences in the database. Timely alert reception depends on network connectivity, device settings, operating system permissions, and active push transport configuration.\n\n17. Third-Party Links\nTapping external source links or map coordinates leaves JAN_ALERT and connects to third-party services governed by their own terms and privacy policies.\n\n18. Intellectual Property\nThe JAN_ALERT application codebase, layout, and original educational summaries belong to the project owners, while cited government documents and trademarks remain the property of their respective owners.\n\n19. Service Availability\nJAN_ALERT is provided on an as-available basis. We do not guarantee uninterrupted, error-free, or real-time availability at all times due to network outages, server maintenance, or technical constraints.\n\n20. Limitation of Liability\nTo the fullest extent permitted by applicable law, the developers and maintainers of JAN_ALERT shall not be liable for any direct, indirect, incidental, or consequential damages arising from reliance on application information, delayed updates, or service unavailability.\n\n21. Changes to Services\nFeatures, alert categories, supported modules, or backend endpoints may be updated, modified, or discontinued at any time.\n\n22. Changes to Terms\nUpdated Terms and Conditions will be reflected in app_content_pages with a revised version number and update timestamp.\n\n23. Account Suspension\nAccounts found violating these Terms—especially through false reporting, unauthorized API misuse, or harassment—may be suspended or disabled by administrators.\n\n24. Contact and Support\nFor questions regarding these Terms, please submit a request via the in-app Help & Support screen.\nSupport Email: [Pending Official Support Email Configuration]\nSupport Phone: [Pending Official Support Phone Configuration]\nOfficial Address: [Pending Official Address Configuration]', 'en', '1.0', 'PUBLISHED', NULL, '2026-12-18 09:52:36'),
(13, 'about-jan-alert', 'JAN_ALERT बद्दल', '१. अॅप्लिकेशन माहिती\nJAN_ALERT (Android पॅकेज: com.example.janalert) हे नागरिकांना सत्यापित आपत्कालीन इशारे व सार्वजनिक सुरक्षा माहिती उपलब्ध करून देणारे अँड्रॉइड माहिती व जनजागृती व्यासपीठ आहे.\n\n२. मुख्य सुविधा\n• आपत्कालीन इशारे: पूर, मुसळधार पाऊस, आग, भूकंप, रस्ता बंद, दरड कोसळणे आणि इतर आपत्कालीन सूचना.\n• सार्वजनिक सुरक्षा: पूर सुरक्षा, अग्नि सुरक्षा, रस्ता सुरक्षा, महिला सुरक्षा, बाल सुरक्षा, आपत्ती सज्जता आणि आपत्कालीन मार्गदर्शक सूचना.\n• शासकीय माहिती व नागरी सुविधा: मराठी, हिंदी व इंग्रजी भाषा निवड, सूचना प्राधान्ये, स्थान प्राधान्ये, जतन केलेले लेख आणि मदत व सहाय्य.\n• अतिथी आणि नोंदणीकृत वापर: अतिथी वापरकर्ते सार्वजनिक लेख व माहिती वाचू शकतात; प्रोफाइल व प्राधान्ये खात्यात जतन करण्यासाठी नोंदणी व लॉगिन उपलब्ध आहे.\n\n३. महत्त्वाची सूचना\nनागरिक अँपमध्ये केवळ अधिकृत पडताळणी व मंजुरी प्रक्रिया पूर्ण झालेले आपत्कालीन इशारे प्रदर्शित केले जातात. JAN_ALERT ही केवळ माहिती देणारी प्रणाली असून ती पोलीस, अग्निशमन दल, रुग्णालय किंवा शासन प्राधिकरणांचा पर्याय नाही. आपत्कालीन परिस्थितीत नेहमी ११२ / १०० / १०१ / १०८ या अधिकृत हेल्पलाइनवर संपर्क साधावा.\nJAN_ALERT हे कोणत्याही शासकीय विभागाकडून चालवलेले किंवा प्रमाणित केलेले अधिकृत सरकारी पोर्टल असल्याचा दावा करत नाही.', 'mr', '1.0', 'PUBLISHED', NULL, '2026-12-19 08:18:49'),
(14, 'about-jan-alert', 'JAN_ALERT के बारे में', '1. एप्लिकेशन का उद्देश्य\nJAN_ALERT (Android पैकेज: com.example.janalert) नागरिकों को सत्यापित आपातकालीन अलर्ट और जन सुरक्षा जानकारी प्रदान करने वाला एक Android सूचना और जागरूकता मंच है।\n\n2. मुख्य विशेषताएँ\n• आपातकालीन अलर्ट: बाढ़, भारी वर्षा, आग, भूकंप, सड़क अवरोध, भूस्खलन और अन्य आपातकालीन चेतावनियाँ।\n• जन सुरक्षा: बाढ़ सुरक्षा, अग्नि सुरक्षा, सड़क सुरक्षा, महिला सुरक्षा, बाल सुरक्षा, आपदा तैयारी और आपातकालीन दिशानिर्देश।\n• नागरिक सुविधाएँ: अंग्रेज़ी, मराठी और हिंदी भाषा विकल्प, सूचना प्राथमिकताएँ, स्थान प्राथमिकताएँ, सहेजे गए लेख और सहायता व समर्थन।\n• अतिथि और पंजीकृत पहुँच: अतिथि उपयोगकर्ता सार्वजनिक सुरक्षा जानकारी पढ़ सकते हैं; प्रोफ़ाइल व सेटिंग्स सहेजने के लिए पंजीकरण और लॉगिन उपलब्ध है।\n\n3. महत्वपूर्ण अस्वीकरण\nनागरिक ऐप में केवल आवश्यक सत्यापन और अनुमोदन प्रक्रिया पूरी करने वाले अलर्ट प्रदर्शित किए जाते हैं। JAN_ALERT पुलिस, अस्पताल, अग्निशमन सेवा या सरकारी प्राधिकरण का स्थान नहीं लेता। आपात स्थिति में सदैव आधिकारिक हेल्पलाइन (112 / 100 / 101 / 108) पर संपर्क करें।\nJAN_ALERT तब तक किसी सरकारी विभाग द्वारा संचालित या प्रमाणित होने का दावा नहीं करता जब तक कि ऐसी अनुमति लिखित रूप में न हो।', 'hi', '1.0', 'PUBLISHED', NULL, '2026-12-19 08:18:49'),
(15, 'privacy-policy', 'गोपनीयता धोरण', '१. प्रस्तावना\nहे गोपनीयता धोरण JAN_ALERT (Android पॅकेज: com.example.janalert) आणि त्याचा PHP/MySQL सर्व्हर (jan_alert_db) वापरकर्त्याची माहिती कशी संकलित व हाताळतो हे स्पष्ट करते.\n\n२. आम्ही संकलित करत असलेली माहिती\n• खाते माहिती: नोंदणी व प्रोफाइल व्यवस्थापनासाठी पूर्ण नाव, ईमेल पत्ता, मोबाईल क्रमांक आणि पर्यायी प्रोफाइल फोटो.\n• प्राधान्ये व सेटिंग्ज: निवडलेली भाषा (en/mr/hi), सूचना प्राधान्ये (आपत्कालीन, गंभीर, सार्वजनिक सुरक्षा, जवळपास, घोषणा) आणि स्थान प्राधान्ये (जिल्हा, तालुका, गाव).\n• मदत व सहाय्य: आपण पाठवलेल्या सहाय्य विनंत्यांचा विषय, श्रेणी आणि संदेश.\n\n३. स्थान परवानगी व वापर\nस्थान प्रवेश केवळ वापरकर्त्याच्या स्पष्ट अँड्रॉइड परवानगीनंतर वापरला जातो. JAN_ALERT पार्श्वभूमीत सातत्याने वापरकर्त्याचे स्थान ट्रॅक करत नाही. स्थान प्राधान्य सेटिंग्जमधून कधीही बंद करता येते.\n\n४. अतिथी मोड व नोंदणीकृत खाते\nअतिथी मोडमध्ये भाषा निवड तुमच्या डिव्हाइसवर स्थानिक पातळीवर जतन केली जाते आणि नाव/ईमेल/मोबाईल संकलित केला जात नाही.\n\n५. डेटा सुरक्षा, जतन व खाते हटविणे\nपासवर्ड सुरक्षित हॅश स्वरूपात जतन केले जातात आणि प्रोफाइल API मध्ये कधीही पाठवले जात नाहीत. नोंदणीकृत वापरकर्ते मदत व सहाय्य विभागातून खाते हटविण्याची किंवा माहिती दुरुस्तीची विनंती करू शकतात. अधिकृत संपर्क तपशील अद्ययावत होईपर्यंत अॅपमधील मदत व सहाय्य विभागाचा वापर करावा.', 'mr', '1.0', 'PUBLISHED', NULL, '2026-12-19 08:18:49'),
(16, 'privacy-policy', 'गोपनीयता नीति', '1. परिचय\nयह गोपनीयता नीति बताती है कि JAN_ALERT (Android पैकेज: com.example.janalert) और उसका PHP/MySQL बैकएंड (jan_alert_db) उपयोगकर्ता जानकारी कैसे संग्रहीत और उपयोग करते हैं।\n\n2. एकत्र की जाने वाली जानकारी\n• खाता जानकारी: पंजीकरण व प्रोफ़ाइल प्रबंधन के लिए पूरा नाम, ईमेल पता, मोबाइल नंबर और वैकल्पिक प्रोफ़ाइल फ़ोटो।\n• प्राथमिकताएँ: चयनित भाषा (en/mr/hi), सूचना सेटिंग्स (आपातकालीन, गंभीर, जन सुरक्षा, नजदीकी, घोषणाएँ) और स्थान प्राथमिकताएँ (जिला, तालुका, गाँव)।\n• सहायता अनुरोध: सहायता एवं समर्थन के माध्यम से भेजे गए विषय, श्रेणी और विवरण।\n\n3. स्थान अनुमति और उपयोग\nस्थान जानकारी केवल आपकी स्पष्ट Android अनुमति से ली जाती है। JAN_ALERT पृष्ठभूमि में लगातार आपका स्थान ट्रैक नहीं करता। आप स्थान सेटिंग्स से इसे कभी भी बंद कर सकते हैं।\n\n4. अतिथि मोड बनाम पंजीकृत खाता\nअतिथि उपयोग में भाषा चयन डिवाइस पर स्थानीय रूप से सहेजा जाता है और व्यक्तिगत खाता डेटा संग्रहीत नहीं होता।\n\n5. डेटा सुरक्षा एवं खाता हटाना\nपासवर्ड सुरक्षित रूप से हैश किए जाते हैं और प्रोफ़ाइल API में कभी उजागर नहीं किए जाते। पंजीकृत उपयोगकर्ता सहायता व समर्थन अनुभाग के माध्यम से खाता हटाने या सुधार का अनुरोध कर सकते हैं।', 'hi', '1.0', 'PUBLISHED', NULL, '2026-12-19 08:18:49'),
(17, 'terms-and-conditions', 'नियम आणि अटी', '१. अटींची स्वीकृती\nJAN_ALERT (com.example.janalert) वापरून आपण खालील अटी व शर्ती मान्य करत आहात.\n\n२. सेवेचे स्वरूप व जबाबदारी मर्यादा\nJAN_ALERT ही सार्वजनिक सुरक्षा जागरूकता व सत्यापित आपत्कालीन सूचना प्रणाली आहे. सार्वजनिक स्क्रीनवर केवळ आवश्यक पडताळणी व मंजुरीनंतरचे इशारे दाखवले जातात. ही सेवा पोलीस, अग्निशमन दल किंवा वैद्यकीय सेवेला पर्याय नाही.\n\n३. वापरकर्ता खाते व जबाबदारी\nनोंदणी करताना अचूक माहिती देणे आणि खाते तपशील सुरक्षित ठेवणे वापरकर्त्याची जबाबदारी आहे. चुकीच्या तक्रारी, दिशाभूल करणारी माहिती किंवा प्रणालीचा गैरवापर सक्त मनाई आहे; अशा खात्यांवर निलंबन किंवा बंदीची कारवाई होऊ शकते.\n\n४. अतिथी वापर व तृतीय-पक्ष दुवे\nअतिथी वापरकर्ते सार्वजनिक माहिती पाहू शकतात. अधिकृत सरकारी संदर्भांचे बाह्य दुवे केवळ माहितीसाठी दिले आहेत; बाह्य वेबसाइटच्या उपलब्धतेबाबत JAN_ALERT जबाबदार नाही.\n\n५. अटींमध्ये बदल व सहाय्य\nसेवेतील सुधारणांनुसार या अटी अद्ययावत केल्या जाऊ शकतात. कोणत्याही शंका किंवा तक्रारीसाठी अॅपमधील मदत आणि सहाय्य विभागाचा वापर करावा.', 'mr', '1.0', 'PUBLISHED', NULL, '2026-12-19 08:18:49'),
(18, 'terms-and-conditions', 'नियम और शर्तें', '1. शर्तों की स्वीकृति\nJAN_ALERT (com.example.janalert) का उपयोग करके आप इन नियमों और शर्तों से सहमत होते हैं।\n\n2. सेवा का स्वरूप और सीमाएँ\nJAN_ALERT एक जन सुरक्षा जागरूकता और सत्यापित आपातकालीन सूचना मंच है। सार्वजनिक ऐप में केवल सत्यापित व स्वीकृत अलर्ट दिखाए जाते हैं। यह पुलिस, अग्निशमन या आपातकालीन चिकित्सा सेवाओं का विकल्प नहीं है।\n\n3. खाता और उपयोगकर्ता उत्तरदायित्व\nसही जानकारी दर्ज करना और लॉगिन विवरण सुरक्षित रखना उपयोगकर्ता की जिम्मेदारी है। झूठी सूचना फैलाना, दुरुपयोग या अनधिकृत गतिविधि प्रतिबंधित है और इससे खाता निलंबित किया जा सकता है।\n\n4. अतिथि उपयोग और बाहरी लिंक\nअतिथि उपयोगकर्ता सार्वजनिक सुरक्षा सामग्री पढ़ सकते हैं। आधिकारिक संदर्भ लिंक केवल सूचना हेतु दिए जाते हैं।\n\n5. परिवर्तन और सहायता\nसेवा में सुधार के अनुसार इन शर्तों को अपडेट किया जा सकता है। सहायता के लिए ऐप के सहायता और समर्थन अनुभाग का उपयोग करें।', 'hi', '1.0', 'PUBLISHED', NULL, '2026-12-19 08:18:49');

-- --------------------------------------------------------

--
-- Table structure for table `auth_rate_limits`
--

CREATE TABLE `auth_rate_limits` (
  `rate_id` int(11) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `endpoint` varchar(64) NOT NULL,
  `attempt_count` int(11) NOT NULL DEFAULT 1,
  `window_start` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auth_rate_limits`
--

INSERT INTO `auth_rate_limits` (`rate_id`, `ip_address`, `endpoint`, `attempt_count`, `window_start`) VALUES
(31, '10.40.131.143', 'auth_register', 3, '2026-12-21 08:48:55'),
(32, '10.40.131.143', 'auth_login', 1, '2026-12-21 08:49:38'),
(33, '127.0.0.1', 'auth_register', 1, '2026-12-17 16:09:37'),
(34, '127.0.0.1', 'auth_login', 1, '2026-12-17 16:09:37'),
(35, '10.40.131.143', 'login_fail_00fd9aba223d2777b1ee737d', 1, '2026-12-17 14:14:36'),
(36, '10.40.131.143', 'auth_forgot_password', 2, '2026-12-19 09:53:31'),
(37, '10.40.131.143', 'auth_validate_session', 1, '2026-12-21 08:27:41'),
(38, '10.40.131.32', 'auth_register', 1, '2026-12-18 09:38:12'),
(39, '10.40.131.32', 'auth_login', 1, '2026-12-18 09:38:12'),
(40, '10.40.131.32', 'login_fail_da3262199699dddbb4f200eb', 1, '2026-12-18 08:00:32'),
(41, '192.168.43.32', 'auth_register', 1, '2026-12-18 11:44:29'),
(42, '192.168.43.32', 'auth_login', 1, '2026-12-18 11:44:30'),
(43, '10.40.131.143', 'login_fail_1e4c3b698efe0f0939e7a9e3', 1, '2026-12-19 04:22:04'),
(44, '10.40.131.143', 'login_fail_ee89d2a364bd2544a3f5596b', 2, '2026-12-18 14:37:33'),
(45, '::1', 'auth_login', 1, '2026-12-22 17:39:45'),
(46, '::1', 'login_fail_b74c6a8057bc03c8e671b178', 1, '2026-12-22 06:18:57'),
(47, '10.229.216.189', 'auth_login', 1, '2026-12-22 18:54:30');

-- --------------------------------------------------------

--
-- Table structure for table `crime_alerts`
--

CREATE TABLE `crime_alerts` (
  `id` int(11) NOT NULL,
  `category_id` int(11) DEFAULT NULL,
  `title` varchar(200) NOT NULL,
  `title_en` varchar(255) DEFAULT NULL,
  `title_mr` varchar(255) DEFAULT NULL,
  `title_hi` varchar(255) DEFAULT NULL,
  `category` enum('Theft Alerts','Missing Person Notices','Traffic Safety Notices','Public Safety Warnings','Police Announcements') NOT NULL,
  `location` varchar(255) NOT NULL,
  `location_en` varchar(255) DEFAULT NULL,
  `location_mr` varchar(255) DEFAULT NULL,
  `location_hi` varchar(255) DEFAULT NULL,
  `incident_date` datetime DEFAULT NULL,
  `alert_date` datetime DEFAULT NULL,
  `description` text NOT NULL,
  `description_en` text DEFAULT NULL,
  `description_mr` text DEFAULT NULL,
  `description_hi` text DEFAULT NULL,
  `official_source` varchar(255) NOT NULL,
  `source_name` varchar(255) DEFAULT NULL,
  `source_url` varchar(500) DEFAULT NULL,
  `verification_status` enum('pending','verified','rejected') NOT NULL DEFAULT 'pending',
  `severity` enum('low','medium','high','critical') DEFAULT 'medium',
  `published_at` datetime DEFAULT NULL,
  `expiry_date` datetime NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'inactive',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `authority_contact` varchar(100) DEFAULT NULL,
  `is_published` tinyint(1) DEFAULT 0,
  `is_test` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `crime_alerts`
--

INSERT INTO `crime_alerts` (`id`, `category_id`, `title`, `title_en`, `title_mr`, `title_hi`, `category`, `location`, `location_en`, `location_mr`, `location_hi`, `incident_date`, `alert_date`, `description`, `description_en`, `description_mr`, `description_hi`, `official_source`, `source_name`, `source_url`, `verification_status`, `severity`, `published_at`, `expiry_date`, `status`, `is_active`, `authority_contact`, `is_published`, `is_test`, `created_at`, `updated_at`) VALUES
(1, 1, ' Theft Notice', 'TEST ONLY - Theft Notice', NULL, NULL, 'Theft Alerts', 'Kolhapur', 'Kolhapur', 'कोल्हापूर', 'कोल्हापुर', '2026-12-20 09:43:49', NULL, 'Fictional test record. Not an actual police notice.', 'Fictional test record. Not an actual police notice.', NULL, NULL, 'TEST SOURCE - NOT OFFICIAL', 'TEST SOURCE - NOT OFFICIAL', NULL, 'pending', 'medium', NULL, '2027-12-31 23:59:59', 'inactive', 0, NULL, 0, 1, '2026-12-20 04:13:49', '2026-12-21 12:14:26'),
(2, 2, ' Missing Person Notice', 'TEST ONLY - Missing Person Notice', NULL, NULL, 'Missing Person Notices', 'Radhanagari', 'Radhanagari', 'राधानगरी', 'राधानगरी', '2026-12-20 09:43:49', NULL, 'Fictional test record. Contains no real missing person information.', 'Fictional test record. Contains no real missing person information.', NULL, NULL, 'TEST SOURCE - NOT OFFICIAL', 'TEST SOURCE - NOT OFFICIAL', NULL, 'pending', 'high', NULL, '2027-12-31 23:59:59', 'inactive', 0, NULL, 0, 1, '2026-12-20 04:13:49', '2026-12-21 12:14:32'),
(3, 3, 'Traffic Safety', 'TEST ONLY - Traffic Safety', NULL, NULL, 'Traffic Safety Notices', 'Kolhapur', 'Kolhapur', 'कोल्हापूर', 'कोल्हापुर', '2026-12-20 09:43:49', NULL, 'Fictional test traffic advisory for application testing.', 'Fictional test traffic advisory for application testing.', NULL, NULL, 'TEST SOURCE - NOT OFFICIAL', 'TEST SOURCE - NOT OFFICIAL', NULL, 'pending', 'medium', NULL, '2027-12-31 23:59:59', 'inactive', 0, NULL, 0, 1, '2026-12-20 04:13:49', '2026-12-21 12:28:26'),
(4, 4, ' Public Safety', 'TEST ONLY - Public Safety', NULL, NULL, 'Public Safety Warnings', 'Kolhapur', 'Kolhapur', 'कोल्हापूर', 'कोल्हापुर', '2026-12-20 09:43:49', NULL, 'Fictional public safety testing information.', 'Fictional public safety testing information.', NULL, NULL, 'TEST SOURCE - NOT OFFICIAL', 'TEST SOURCE - NOT OFFICIAL', NULL, 'pending', 'high', NULL, '2027-12-31 23:59:59', 'inactive', 0, NULL, 0, 1, '2026-12-20 04:13:49', '2026-12-21 12:28:12'),
(5, 5, ' Police Announcement', 'TEST ONLY - Police Announcement', NULL, NULL, 'Police Announcements', 'Kolhapur', 'Kolhapur', 'कोल्हापूर', 'कोल्हापुर', '2026-12-20 09:43:49', NULL, 'Fictional police announcement for testing only.', 'Fictional police announcement for testing only.', NULL, NULL, 'TEST SOURCE - NOT OFFICIAL', 'TEST SOURCE - NOT OFFICIAL', NULL, 'pending', 'low', NULL, '2027-12-31 23:59:59', 'inactive', 0, NULL, 0, 1, '2026-12-20 04:13:49', '2026-12-21 12:27:54'),
(101, 1, 'Two-Wheeler Theft Prevention Advisory', 'DEMO: Two-Wheeler Theft Prevention Advisory', 'DEMO: दुचाकी चोरी प्रतिबंधक सूचना', 'DEMO: दोपहिया वाहन चोरी रोकथाम सूचना', 'Theft Alerts', 'Shivajinagar, Pune', 'Shivajinagar, Pune', 'शिवाजीनगर, पुणे', 'शिवाजीनगर, पुणे', NULL, NULL, 'DEMO NOTICE: Citizens are advised to use double-lock security and park in well-lit designated parking zones.', 'DEMO NOTICE: Citizens are advised to use double-lock security and park in well-lit designated parking zones.', 'DEMO सूचना: नागरिकांनी दुहेरी कुलूप वापरावे आणि प्रकाश असलेल्या अधिकृत पार्किंगमध्येच वाहने उभी करावीत.', 'DEMO सूचना: नागरिकों को सलाह दी जाती है कि वे डबल-लॉक का उपयोग करें और रोशनी वाले पार्किंग क्षेत्र में ही वाहन खड़ा करें।', 'DEMO - Pune Traffic & Local Police', 'DEMO - Pune Traffic & Local Police', 'https://mahapolice.gov.in', 'verified', 'medium', '2026-12-20 21:10:54', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:40:54', '2026-12-21 12:27:47'),
(102, 2, ' Public Missing Person Helpdesk Notice', 'DEMO: Public Missing Person Helpdesk Notice', 'DEMO: बेपत्ता व्यक्ती मदत कक्ष सूचना', 'DEMO: लापता व्यक्ति सहायता केंद्र सूचना', 'Missing Person Notices', 'Dadar, Mumbai', 'Dadar, Mumbai', 'दादर, मुंबई', 'दादर, मुंबई', NULL, NULL, 'DEMO NOTICE: For missing person assistance, contact the nearest police station or dial 112. No private details are published here.', 'DEMO NOTICE: For missing person assistance, contact the nearest police station or dial 112. No private details are published here.', 'DEMO सूचना: बेपत्ता व्यक्तींच्या मदतीसाठी जवळच्या पोलीस ठाण्याशी संपर्क साधा किंवा 112 वर कॉल करा.', 'DEMO सूचना: लापता व्यक्ति की सहायता के लिए नजदीकी पुलिस स्टेशन से संपर्क करें या 112 पर कॉल करें।', 'DEMO - State Missing Persons Bureau', 'DEMO - State Missing Persons Bureau', 'https://mahapolice.gov.in', 'verified', 'high', '2026-12-20 21:10:54', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:40:54', '2026-12-21 12:27:41'),
(103, 3, ' Highway Traffic Diversion Advisory', 'DEMO: Highway Traffic Diversion Advisory', 'DEMO: महामार्ग वाहतूक वळवण्याबाबत सूचना', 'DEMO: राजमार्ग यातायात डायवर्जन सूचना', 'Traffic Safety Notices', 'Expressway Sector 4, Navi Mumbai', 'Expressway Sector 4, Navi Mumbai', 'द्रुतगती मार्ग सेक्टर ४, नवी मुंबई', 'एक्सप्रेसवे सेक्टर 4, नवी मुंबई', NULL, NULL, 'DEMO NOTICE: Road maintenance work is scheduled between 10 PM and 5 AM. Please follow traffic police signboards.', 'DEMO NOTICE: Road maintenance work is scheduled between 10 PM and 5 AM. Please follow traffic police signboards.', 'DEMO सूचना: रात्री १० ते पहाटे ५ वाजेपर्यंत रस्ता दुरुस्तीचे काम सुरू राहील. वाहतूक पोलिसांच्या सूचनांचे पालन करा.', 'DEMO सूचना: रात 10 बजे से सुबह 5 बजे तक सड़क मरम्मत कार्य निर्धारित है। कृपया यातायात संकेतों का पालन करें।', 'DEMO - Highway Traffic Police', 'DEMO - Highway Traffic Police', 'https://mahatraffic.gov.in', 'verified', 'medium', '2026-12-20 21:10:54', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:40:54', '2026-12-21 12:27:35'),
(104, 4, ' Monsoon Public Safety Warning', 'DEMO: Monsoon Public Safety Warning', 'DEMO: मान्सून सार्वजनिक सुरक्षा इशारा', 'DEMO: मानसून जन सुरक्षा चेतावनी', 'Public Safety Warnings', 'Thane West', 'Thane West', 'ठाणे पश्चिम', 'ठाणे पश्चिम', NULL, NULL, 'DEMO NOTICE: Avoid waterlogged underpasses and report fallen electric poles to emergency helpline 112.', 'DEMO NOTICE: Avoid waterlogged underpasses and report fallen electric poles to emergency helpline 112.', 'DEMO सूचना: पाणी साचलेल्या भुयारी मार्गांचा वापर टाळा आणि पडलेल्या वीज खांबांची माहिती ११२ वर द्या.', 'DEMO सूचना: जलभराव वाले अंडरपास से बचें और गिरे हुए बिजली के खंभों की सूचना 112 पर दें।', 'DEMO - District Disaster Management', 'DEMO - District Disaster Management', 'https://ndma.gov.in', 'verified', 'high', '2026-12-20 21:10:54', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:40:54', '2026-12-21 12:27:29'),
(105, 5, ' Cyber Safety Awareness Announcement', 'DEMO: Cyber Safety Awareness Announcement', 'DEMO: सायबर सुरक्षा जनजागृती घोषणा', 'DEMO: साइबर सुरक्षा जागरूकता घोषणा', 'Police Announcements', 'Nagpur City', 'Nagpur City', 'नागपूर शहर', 'नागपुर शहर', NULL, NULL, 'DEMO NOTICE: Never share OTP, UPI PIN, or bank details with unknown callers. Report cyber fraud at cybercrime.gov.in or 1930.', 'DEMO NOTICE: Never share OTP, UPI PIN, or bank details with unknown callers. Report cyber fraud at cybercrime.gov.in or 1930.', 'DEMO सूचना: अनोळखी कॉलरसोबत ओटीपी किंवा यूपीआय पिन शेअर करू नका. सायबर फसवणुकीची तक्रार १९३० वर करा.', 'DEMO सूचना: अनजान कॉलर के साथ ओटीपी या यूपीआई पिन साझा न करें। साइबर धोखाधड़ी की रिपोर्ट 1930 पर करें।', 'DEMO - Cyber Crime Cell', 'DEMO - Cyber Crime Cell', 'https://cybercrime.gov.in', 'verified', 'medium', '2026-12-20 21:10:54', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:40:54', '2026-12-21 12:27:23'),
(106, 1, ' Market Area Pickpocket Vigilance Notice', 'DEMO: Market Area Pickpocket Vigilance Notice', 'DEMO: बाजारपेठ परिसरात पाकीटमारीपासून सावधानता सूचना', 'DEMO: बाजार क्षेत्र में जेबकतरी से सतर्कता सूचना', 'Theft Alerts', 'Laxmi Road, Pune', 'Laxmi Road, Pune', 'लक्ष्मी रोड, पुणे', 'लक्ष्मी रोड, पुणे', NULL, NULL, 'DEMO NOTICE: Keep valuables secure in crowded market areas and report suspicious activity to patrolling officers.', 'DEMO NOTICE: Keep valuables secure in crowded market areas and report suspicious activity to patrolling officers.', 'DEMO सूचना: गर्दीच्या बाजारपेठेत मौल्यवान वस्तू सुरक्षित ठेवा आणि संशयास्पद हालचालींची माहिती पोलिसांना द्या.', 'DEMO सूचना: भीड़भाड़ वाले बाजार क्षेत्रों में कीमती सामान सुरक्षित रखें और संदिग्ध गतिविधि की सूचना पुलिस को दें।', 'DEMO - City Police Patrol', 'DEMO - City Police Patrol', 'https://mahapolice.gov.in', 'verified', 'low', '2026-12-20 21:10:54', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:40:54', '2026-12-21 12:27:19'),
(107, 2, 'Senior Citizen Safety Helpline Notice', 'DEMO: Senior Citizen Safety Helpline Notice', 'DEMO: ज्येष्ठ नागरिक सुरक्षा हेल्पलाईन सूचना', 'DEMO: वरिष्ठ नागरिक सुरक्षा हेल्पलाइन सूचना', 'Missing Person Notices', 'Kothrud, Pune', 'Kothrud, Pune', 'कोथरूड, पुणे', 'कोथरूड, पुणे', NULL, NULL, 'DEMO NOTICE: Senior citizens needing assistance can contact the 112 helpline or local police beat.', 'DEMO NOTICE: Senior citizens needing assistance can contact the 112 helpline or local police beat.', 'DEMO सूचना: मदतीची आवश्यकता असलेल्या ज्येष्ठ नागरिकांनी ११२ हेल्पलाईन किंवा स्थानिक पोलीस चौकीशी संपर्क साधावा.', 'DEMO सूचना: सहायता की आवश्यकता वाले वरिष्ठ नागरिक 112 हेल्पलाइन या स्थानीय पुलिस चौकी से संपर्क कर सकते हैं।', 'DEMO - Citizen Helpdesk', 'DEMO - Citizen Helpdesk', 'https://mahapolice.gov.in', 'verified', 'medium', '2026-12-20 21:21:07', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:51:07', '2026-12-21 12:27:13'),
(108, 3, ' School Zone Speed Limit Advisory', 'DEMO: School Zone Speed Limit Advisory', 'DEMO: शाळा परिसर वेग मर्यादा सूचना', 'DEMO: स्कूल क्षेत्र गति सीमा सूचना', 'Traffic Safety Notices', 'JM Road, Pune', 'JM Road, Pune', 'जे. एम. रोड, पुणे', 'जे. एम. रोड, पुणे', NULL, NULL, 'DEMO NOTICE: Motorists are requested to maintain a 25 km/h speed limit near school zones during morning and afternoon hours.', 'DEMO NOTICE: Motorists are requested to maintain a 25 km/h speed limit near school zones during morning and afternoon hours.', 'DEMO सूचना: सकाळी आणि दुपारी शाळा परिसरात वाहनचालकांनी ताशी २५ किमी वेग मर्यादा पाळावी.', 'DEMO सूचना: सुबह और दोपहर के समय स्कूल क्षेत्रों के पास वाहन चालकों से 25 किमी/घंटा की गति सीमा बनाए रखने का अनुरोध है।', 'DEMO - Traffic Safety Cell', 'DEMO - Traffic Safety Cell', 'https://mahatraffic.gov.in', 'verified', 'medium', '2026-12-20 21:21:07', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:51:07', '2026-12-21 12:27:08'),
(109, 4, ' Festival Crowd Safety Guidelines', 'DEMO: Festival Crowd Safety Guidelines', 'DEMO: सण उत्सव गर्दी सुरक्षा मार्गदर्शक सूचना', 'DEMO: त्योहार भीड़ सुरक्षा दिशानिर्देश', 'Public Safety Warnings', 'Nashik City', 'Nashik City', 'नाशिक शहर', 'नासिक शहर', NULL, NULL, 'DEMO NOTICE: Follow designated entry/exit routes and keep emergency exits clear during public gatherings.', 'DEMO NOTICE: Follow designated entry/exit routes and keep emergency exits clear during public gatherings.', 'DEMO सूचना: सार्वजनिक कार्यक्रमांदरम्यान निश्चित प्रवेश व निर्गमन मार्गांचा वापर करा.', 'DEMO सूचना: सार्वजनिक समारोहों के दौरान निर्धारित प्रवेश और निकास मार्गों का पालन करें।', 'DEMO - Public Safety Unit', 'DEMO - Public Safety Unit', 'https://ndma.gov.in', 'verified', 'medium', '2026-12-20 21:21:07', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:51:07', '2026-12-21 12:27:02'),
(110, 5, ' Night Patrolling Community Notice', 'DEMO: Night Patrolling Community Notice', 'DEMO: रात्रीच्या गस्तीबाबत समुदाय सूचना', 'DEMO: रात्रि गश्त सामुदायिक सूचना', 'Police Announcements', 'Aurangabad', 'Aurangabad', 'छत्रपती संभाजीनगर', 'औरंगाबाद', NULL, NULL, 'DEMO NOTICE: Regular night patrolling is active across residential sectors. Dial 112 for any urgent assistance.', 'DEMO NOTICE: Regular night patrolling is active across residential sectors. Dial 112 for any urgent assistance.', 'DEMO सूचना: निवासी भागांत नियमित रात्रीची गस्त सुरू आहे. तातडीच्या मदतीसाठी ११२ वर कॉल करा.', 'DEMO सूचना: आवासीय क्षेत्रों में नियमित रात्रि गश्त सक्रिय है। किसी भी तत्काल सहायता के लिए 112 डायल करें।', 'DEMO - Community Policing', 'DEMO - Community Policing', 'https://mahapolice.gov.in', 'verified', 'low', '2026-12-20 21:21:07', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:51:07', '2026-12-21 12:26:57'),
(111, 6, 'Emergency Helpline 112 Awareness', 'DEMO: Emergency Helpline 112 Awareness', 'DEMO: आपत्कालीन हेल्पलाईन ११२ जनजागृती', 'DEMO: आपातकालीन हेल्पलाइन 112 जागरूकता', 'Public Safety Warnings', 'Statewide', 'Statewide', 'राज्यव्यापी', 'राज्यव्यापी', NULL, NULL, 'DEMO NOTICE: Dial 112 for unified police, fire, and medical emergency response across the state.', 'DEMO NOTICE: Dial 112 for unified police, fire, and medical emergency response across the state.', 'DEMO सूचना: पोलीस, अग्निशमन आणि वैद्यकीय आपत्कालीन मदतीसाठी ११२ वर कॉल करा.', 'DEMO सूचना: पुलिस, अग्निशमन और चिकित्सा आपातकालीन सहायता के लिए 112 डायल करें।', 'DEMO - Emergency Response', 'DEMO - Emergency Response', 'https://112.gov.in', 'verified', 'low', '2026-12-20 21:21:07', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:51:07', '2026-12-21 12:26:51'),
(112, 6, 'Streetlight Outage Reporting Notice', 'DEMO: Streetlight Outage Reporting Notice', 'DEMO: पथदिवे बंद असल्यास तक्रार सूचना', 'DEMO: स्ट्रीटलाइट खराबी रिपोर्टिंग सूचना', 'Public Safety Warnings', 'Kolhapur', 'Kolhapur', 'कोल्हापूर', 'कोल्हापुर', NULL, NULL, 'DEMO NOTICE: Citizens can report non-working streetlights to their local municipal ward office for safer evening commutes.', 'DEMO NOTICE: Citizens can report non-working streetlights to their local municipal ward office for safer evening commutes.', 'DEMO सूचना: सुरक्षित प्रवासासाठी बंद पडलेल्या पथदिव्यांची माहिती स्थानिक महापालिका कार्यालयास द्यावी.', 'DEMO सूचना: सुरक्षित यात्रा के लिए खराब स्ट्रीटलाइट की सूचना स्थानीय नगर निगम कार्यालय को दें।', 'DEMO - Municipal Safety Desk', 'DEMO - Municipal Safety Desk', 'https://mahapolice.gov.in', 'verified', 'low', '2026-12-20 21:21:07', '2027-12-31 23:59:59', 'active', 1, NULL, 1, 1, '2026-12-20 15:51:07', '2026-12-21 12:26:44');

-- --------------------------------------------------------

--
-- Table structure for table `crime_categories`
--

CREATE TABLE `crime_categories` (
  `category_id` int(11) NOT NULL,
  `category_name_en` varchar(100) NOT NULL,
  `category_name_mr` varchar(100) NOT NULL,
  `category_name_hi` varchar(100) NOT NULL,
  `category_icon` varchar(100) NOT NULL DEFAULT 'ic_crime_alert',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `crime_categories`
--

INSERT INTO `crime_categories` (`category_id`, `category_name_en`, `category_name_mr`, `category_name_hi`, `category_icon`, `is_active`, `created_at`) VALUES
(1, 'Theft Alerts', 'चोरी सूचना', 'चोरी अलर्ट', 'ic_crime_theft', 1, '2026-12-20 20:31:11'),
(2, 'Missing Person Notices', 'बेपत्ता व्यक्ती सूचना', 'लापता व्यक्ति सूचना', 'ic_crime_missing', 1, '2026-12-20 20:31:11'),
(3, 'Traffic Safety Notices', 'वाहतूक सुरक्षा सूचना', 'यातायात सुरक्षा सूचना', 'ic_crime_traffic', 1, '2026-12-20 20:31:11'),
(4, 'Public Safety Warnings', 'सार्वजनिक सुरक्षा इशारे', 'जन सुरक्षा चेतावनी', 'ic_crime_warning', 1, '2026-12-20 20:31:11'),
(5, 'Police Announcements', 'पोलीस घोषणा', 'पुलिस घोषणाएं', 'ic_crime_police', 1, '2026-12-20 20:31:11'),
(6, 'General Public Safety', 'सर्वसामान्य सार्वजनिक सुरक्षा', 'सामान्य जन सुरक्षा', 'ic_crime_alert', 1, '2026-12-20 21:21:07');

-- --------------------------------------------------------

--
-- Table structure for table `emergency_alerts`
--

CREATE TABLE `emergency_alerts` (
  `id` int(11) NOT NULL,
  `alert_code` varchar(40) NOT NULL,
  `title` varchar(200) NOT NULL,
  `slug` varchar(220) NOT NULL,
  `category_id` int(11) NOT NULL,
  `description` text NOT NULL,
  `severity` enum('critical','high','medium','low') NOT NULL DEFAULT 'medium',
  `location_id` int(11) DEFAULT NULL,
  `affected_area` varchar(255) DEFAULT NULL,
  `source_id` int(11) DEFAULT NULL,
  `verification_status` enum('DRAFT','PENDING_VERIFICATION','VERIFIED','REJECTED') NOT NULL DEFAULT 'DRAFT',
  `approval_status` enum('NOT_SUBMITTED','PENDING_APPROVAL','APPROVED','REJECTED') NOT NULL DEFAULT 'NOT_SUBMITTED',
  `publication_status` enum('DRAFT','PUBLISHED','EXPIRED','CLOSED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `is_demo` tinyint(1) NOT NULL DEFAULT 0,
  `issued_at` datetime DEFAULT NULL,
  `published_at` datetime DEFAULT NULL,
  `effective_from` datetime DEFAULT NULL,
  `submitted_for_verification_at` datetime DEFAULT NULL,
  `valid_until` datetime DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  `closed_at` datetime DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL,
  `verified_by` int(11) DEFAULT NULL,
  `approved_by` int(11) DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `closed_by` int(11) DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `emergency_alerts`
--

INSERT INTO `emergency_alerts` (`id`, `alert_code`, `title`, `slug`, `category_id`, `description`, `severity`, `location_id`, `affected_area`, `source_id`, `verification_status`, `approval_status`, `publication_status`, `is_active`, `is_demo`, `issued_at`, `published_at`, `effective_from`, `submitted_for_verification_at`, `valid_until`, `expires_at`, `closed_at`, `verified_at`, `verified_by`, `approved_by`, `approved_at`, `closed_by`, `created_by`, `updated_at`, `deleted_at`, `created_at`) VALUES
(341, 'TEST-FLD-001', 'Flood Integration Record - Sangli Krishna Riverbed', 'test-sample-flood-sangli-krishna-001', 1, '[TEST/SAMPLE] Integration test record for Flood Alerts UI/API validation in low-lying Krishna Riverbed zones near Sangli. Not a real emergency warning.', 'critical', 120, 'Haripur and Suryavanshi Plot low-lying zones, Sangli', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 09:41:56', NULL, '2026-12-19 09:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:03:29', NULL, '2026-12-19 04:11:56'),
(342, 'TEST-FLD-002', ' Flood Integration Record - Kolhapur Panchganga Belt', 'test-sample-flood-kolhapur-panchganga-002', 1, '[TEST/SAMPLE] Integration test record for Flood Alerts filtering and category counts in Kolhapur Panchganga river corridor. Not an official advisory.', 'high', 114, 'Prayag Chikhali and Bapat Camp riverfront stretches, Kolhapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 08:41:56', NULL, '2026-12-19 08:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:53:00', NULL, '2026-12-19 03:11:56'),
(343, 'TEST-FLD-003', ' Flood Integration Record - Chiplun Vashishti Basin', 'test-sample-flood-chiplun-vashishti-003', 1, '[TEST/SAMPLE] Integration test record for coastal river flood parsing in Chiplun Vashishti Basin, Ratnagiri district. For database testing only.', 'high', 125, 'Peth Killa and Bazarpeth low-elevation market streets, Chiplun', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 07:41:56', NULL, '2026-12-19 07:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:53:19', NULL, '2026-12-19 02:11:56'),
(344, 'TEST-FLD-004', 'Flood Integration Record - Mahad Savitri Catchment', 'test-sample-flood-mahad-savitri-004', 1, '[TEST/SAMPLE] Integration test record simulating Savitri catchment water-rise test payload in Mahad, Raigad. Not a live civil warning.', 'medium', 127, 'Savitri bank approach lanes and old market area, Mahad', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 06:41:56', NULL, '2026-12-19 06:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:53:28', NULL, '2026-12-19 01:11:56'),
(345, 'TEST-FLD-005', 'Flood Integration Record - Pune Mula-Mutha Fringe', 'test-sample-flood-pune-mula-mutha-005', 1, '[TEST/SAMPLE] Integration test record validating urban riverfront flood notice schema in Pune. Strictly synthetic sample data.', 'medium', 112, 'Deccan riverside causeway and Sangamwadi low bridge, Pune', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 05:41:56', NULL, '2026-12-19 05:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:53:40', NULL, '2026-12-19 00:11:56'),
(346, 'TEST-FLD-006', ' Flood Integration Record - Nashik Godavari Ghats', 'test-sample-flood-nashik-godavari-006', 1, '[TEST/SAMPLE] Integration test record validating reservoir downstream flood metadata for Nashik Godavari Ghats. Not an official bulletin.', 'high', 122, 'Ramkund and Holkar Bridge riverside walkway, Nashik', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 04:41:56', NULL, '2026-12-19 04:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:53:58', NULL, '2026-12-18 23:11:56'),
(347, 'TEST-FLD-007', 'Flood Integration Record - Shirol Krishna Confluence', 'test-sample-flood-shirol-confluence-007', 1, '[TEST/SAMPLE] Integration test record verifying NULL coordinate location handling for Shirol Riverfront Sub-Area, Kolhapur. Development data only.', 'low', 115, 'Kurundwad-Shirol agricultural riverfront road, Kolhapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 03:41:56', NULL, '2026-12-19 03:41:56', NULL, '2026-12-23 10:41:56', '2026-12-23 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:54:04', NULL, '2026-12-18 22:11:56'),
(348, 'TEST-FLD-008', ' Flood Integration Record - Nanded Godavari Valley', 'test-sample-flood-nanded-godavari-008', 1, '[TEST/SAMPLE] Integration test record verifying Marathwada district filtering for Flood Alerts in Nanded. For API verification only.', 'medium', 132, 'Goverdhan Ghat and downstream bank wards, Nanded', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 02:41:56', NULL, '2026-12-19 02:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:54:11', NULL, '2026-12-18 21:11:56'),
(349, 'TEST-FLD-009', ' Flood Integration Record - Solapur Bhima Riverbank', 'test-sample-flood-solapur-bhima-009', 1, '[TEST/SAMPLE] Integration test record checking multi-severity flood sorting in Solapur Bhima Basin. Not an active incident.', 'low', 130, 'Pandharpur approach riverfront wards, Solapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 01:41:56', NULL, '2026-12-19 01:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:54:17', NULL, '2026-12-18 20:11:56'),
(350, 'TEST-FLD-010', ' Flood Integration Record - Miraj Krishna Bridge Zone', 'test-sample-flood-miraj-bridge-010', 1, '[TEST/SAMPLE] Integration test record verifying pagination item 10 for Flood Alerts in Miraj, Sangli. Test data only.', 'critical', 121, 'Miraj-Sangli bypass bridge approaches, Sangli', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 00:41:56', NULL, '2026-12-19 00:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:54:35', NULL, '2026-12-18 19:11:56'),
(351, 'TEST-RN-001', ' Heavy Rainfall Integration Record - Mumbai City Sector', 'test-sample-rain-mumbai-city-001', 2, '[TEST/SAMPLE] Integration test record for Heavy Rainfall urban waterlogging display in Mumbai. Not an IMD forecast.', 'critical', 116, 'Hindmata, King Circle, and Sion underpass corridors, Mumbai', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 09:41:56', NULL, '2026-12-19 09:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:54:40', NULL, '2026-12-19 04:11:56'),
(352, 'TEST-RN-002', ' Heavy Rainfall Integration Record - Mumbai Suburban West', 'test-sample-rain-mumbai-suburban-002', 2, '[TEST/SAMPLE] Integration test record checking district filter Mumbai Suburban under Heavy Rainfall category. Test payload only.', 'high', 117, 'Andheri Subway and Milan Subway arterial pockets, Mumbai Suburban', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 08:41:56', NULL, '2026-12-19 08:41:56', NULL, '2026-12-20 22:41:56', '2026-12-20 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:54:46', NULL, '2026-12-19 03:11:56'),
(353, 'TEST-RN-003', ' Heavy Rainfall Integration Record - Thane Creek Belt', 'test-sample-rain-thane-creek-003', 2, '[TEST/SAMPLE] Integration test record verifying rainfall detail rendering for Thane Creek Urban Center. Not an official warning.', 'high', 128, 'Vandana ST Stand and Kalwa creek frontage, Thane', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 07:41:56', NULL, '2026-12-19 07:41:56', NULL, '2026-12-20 22:41:56', '2026-12-20 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:54:55', NULL, '2026-12-19 02:11:56'),
(354, 'TEST-RN-004', 'Heavy Rainfall Integration Record - Ratnagiri Coastal Zone', 'test-sample-rain-ratnagiri-coast-004', 2, '[TEST/SAMPLE] Integration test record for Konkan coast intense rainfall schema validation in Ratnagiri. Synthetic record.', 'high', 124, 'Ratnagiri coastal taluka and port access road, Ratnagiri', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 06:41:56', NULL, '2026-12-19 06:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:55:03', NULL, '2026-12-19 01:11:56'),
(355, 'TEST-RN-005', '[TEST/SAMPLE] Heavy Rainfall Integration Record - Alibag Coastal Plain', 'test-sample-rain-alibag-plain-005', 2, '[TEST/SAMPLE] Integration test record for Raigad coastal precipitation entry. Strictly for backend/Android testing.', 'medium', 126, 'Alibag town coastal road and Revdanda stretch, Raigad', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 05:41:56', NULL, '2026-12-19 05:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 00:11:56'),
(356, 'TEST-RN-006', ' Heavy Rainfall Integration Record - Mahabaleshwar ', 'test-sample-rain-mahabaleshwar-006', 2, '[TEST/SAMPLE] Integration test record for high-elevation monsoon squall testing in Mahabaleshwar, Satara. Non-operational data.', 'critical', 119, 'Venna Lake catchment and plateau market roads, Satara', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 04:41:56', NULL, '2026-12-19 04:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:55:19', NULL, '2026-12-18 23:11:56'),
(357, 'TEST-RN-007', ' Heavy Rainfall Integration Record - Lonavala Western Ghats', 'test-sample-rain-lonavala-ghat-007', 2, '[TEST/SAMPLE] Integration test record verifying coordinate serialization for Heavy Rainfall in Lonavala, Pune.', 'medium', 113, 'Bhushi Dam feeder stream and town station area, Pune', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 03:41:56', NULL, '2026-12-19 03:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:55:25', NULL, '2026-12-18 22:11:56'),
(358, 'TEST-RN-008', ' Heavy Rainfall Integration Record - Amravati Chikhaldara', 'test-sample-rain-amravati-008', 2, '[TEST/SAMPLE] Integration test record verifying Vidarbha rainfall alert filtering in Amravati district.', 'medium', 136, 'Chikhaldara hill block and feeder road, Amravati', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 02:41:56', NULL, '2026-12-19 02:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:55:30', NULL, '2026-12-18 21:11:56'),
(359, 'TEST-RN-009', ' Heavy Rainfall Integration Record - Nagpur Urban Drains', 'test-sample-rain-nagpur-009', 2, '[TEST/SAMPLE] Integration test record for Nagpur stormwater alert payload formatting. Not a live bulletin.', 'low', 129, 'Nag River corridor and Sitabuldi market drainage lanes, Nagpur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 01:41:56', NULL, '2026-12-19 01:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:56:18', NULL, '2026-12-18 20:11:56'),
(360, 'TEST-RN-010', ' Heavy Rainfall Integration Record - Kolhapur Western Talukas', 'test-sample-rain-kolhapur-010', 2, '[TEST/SAMPLE] Integration test record completing the 10-item Heavy Rainfall test batch for Kolhapur district.', 'low', 114, 'Gaganbawda and Radhanagari rain-gauge test zones, Kolhapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 00:41:56', NULL, '2026-12-19 00:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:56:14', NULL, '2026-12-18 19:11:56'),
(361, 'TEST-FIR-001', ' Fire Integration Record - Pune Industrial Warehouse', 'test-sample-fire-pune-industrial-001', 3, '[TEST/SAMPLE] Integration test record simulating industrial fire alert structure in Pune. Strictly synthetic data.', 'critical', 112, 'Chakan-Bhosari industrial estate block C, Pune', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 09:41:56', NULL, '2026-12-19 09:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:56:09', NULL, '2026-12-19 04:11:56'),
(362, 'TEST-FIR-002', ' Fire Integration Record - Thane Commercial Complex', 'test-sample-fire-thane-commercial-002', 3, '[TEST/SAMPLE] Integration test record validating high-severity fire detail fields in Thane. Not a real fire emergency.', 'high', 128, 'Wagle Estate industrial feeder lane, Thane', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 08:41:56', NULL, '2026-12-19 08:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:56:04', NULL, '2026-12-19 03:11:56'),
(363, 'TEST-FIR-003', ' Fire Integration Record - Mumbai Port Storage Yard', 'test-sample-fire-mumbai-storage-003', 3, '[TEST/SAMPLE] Integration test record checking emergency response schema for Fire Alerts in Mumbai.', 'high', 116, 'Sewri East storage warehouse perimeter, Mumbai', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 07:41:56', NULL, '2026-12-19 07:41:56', NULL, '2026-12-20 22:41:56', '2026-12-20 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:55:58', NULL, '2026-12-19 02:11:56'),
(364, 'TEST-FIR-004', ' Fire Integration Record - Nashik MIDC Chemical Unit', 'test-sample-fire-nashik-midc-004', 3, '[TEST/SAMPLE] Integration test record for industrial smoke and fire hazard formatting in Nashik.', 'critical', 122, 'Satpur MIDC sector 4 perimeter, Nashik', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 06:41:56', NULL, '2026-12-19 06:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:55:51', NULL, '2026-12-19 01:11:56'),
(365, 'TEST-FIR-005', ' Fire Integration Record - Nagpur Dry Scrubland Belt', 'test-sample-fire-nagpur-scrubland-005', 3, '[TEST/SAMPLE] Integration test record for dry-grass and forest fringe fire alert parsing in Nagpur.', 'medium', 129, 'Hingna dry forest boundary zone, Nagpur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 05:41:56', NULL, '2026-12-19 05:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-21 06:55:45', NULL, '2026-12-19 00:11:56'),
(366, 'TEST-FIR-006', '[TEST/SAMPLE] Fire Integration Record - Chhatrapati Sambhajinagar MIDC', 'test-sample-fire-sambhajinagar-midc-006', 3, '[TEST/SAMPLE] Integration test record verifying search keyword MIDC inside Fire Alerts.', 'medium', 131, 'Waluj MIDC packaging unit lane, Chhatrapati Sambhajinagar', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 04:41:56', NULL, '2026-12-19 04:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 23:11:56'),
(367, 'TEST-FIR-007', '[TEST/SAMPLE] Fire Integration Record - Jalgaon Cotton Ginning Yard', 'test-sample-fire-jalgaon-ginning-007', 3, '[TEST/SAMPLE] Integration test record validating agricultural storage fire template in Jalgaon.', 'medium', 135, 'Dharangaon road ginning cluster, Jalgaon', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 03:41:56', NULL, '2026-12-19 03:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 22:11:56'),
(368, 'TEST-FIR-008', '[TEST/SAMPLE] Fire Integration Record - Solapur Textile Workshop', 'test-sample-fire-solapur-textile-008', 3, '[TEST/SAMPLE] Integration test record checking medium/low severity distribution in Fire Alerts for Solapur.', 'low', 130, 'Akkalkot road textile workshop lane, Solapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 02:41:56', NULL, '2026-12-19 02:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 21:11:56'),
(369, 'TEST-FIR-009', '[TEST/SAMPLE] Fire Integration Record - Ahmednagar Timber Depot', 'test-sample-fire-ahmednagar-timber-009', 3, '[TEST/SAMPLE] Integration test record validating fire safety linkage for Ahmednagar Central Zone.', 'low', 134, 'Market yard timber depot lane, Ahmednagar', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 01:41:56', NULL, '2026-12-19 01:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 20:11:56'),
(370, 'TEST-FIR-010', '[TEST/SAMPLE] Fire Integration Record - Satara Kaas Forest Grassline', 'test-sample-fire-satara-grassline-010', 3, '[TEST/SAMPLE] Integration test record completing the 10-item Fire Alerts batch for Satara district.', 'high', 118, 'Yavateshwar hillside grass verge, Satara', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 00:41:56', NULL, '2026-12-19 00:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 19:11:56'),
(371, 'TEST-EQ-001', '[TEST/SAMPLE] Earthquake Integration Record - Koyna Satara Seismic Belt', 'test-sample-eq-satara-koyna-001', 4, '[TEST/SAMPLE] Integration test record verifying Earthquake category rendering for Satara region. Synthetic sample only.', 'critical', 118, 'Patan and Koynanagar seismic monitoring test belt, Satara', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 09:41:56', NULL, '2026-12-19 09:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 04:11:56'),
(372, 'TEST-EQ-002', '[TEST/SAMPLE] Earthquake Integration Record - Latur Killari Test Zone', 'test-sample-eq-latur-killari-002', 4, '[TEST/SAMPLE] Integration test record for Marathwada seismic preparedness card validation in Latur. Not an actual tremor report.', 'high', 133, 'Killari and Ausa rural cluster, Latur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 08:41:56', NULL, '2026-12-19 08:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 03:11:56'),
(373, 'TEST-EQ-003', '[TEST/SAMPLE] Earthquake Integration Record - Ratnagiri Warna Belt', 'test-sample-eq-ratnagiri-warna-003', 4, '[TEST/SAMPLE] Integration test record verifying Konkan minor-tremor payload structure in Ratnagiri.', 'medium', 124, 'Sangameshwar and eastern ridge belt, Ratnagiri', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 07:41:56', NULL, '2026-12-19 07:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 02:11:56'),
(374, 'TEST-EQ-004', '[TEST/SAMPLE] Earthquake Integration Record - Kolhapur Western Ridge', 'test-sample-eq-kolhapur-ridge-004', 4, '[TEST/SAMPLE] Integration test record verifying Kolhapur Earthquake API filtering. Test record only.', 'medium', 114, 'Shahuwadi and Chandoli buffer fringe, Kolhapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 06:41:56', NULL, '2026-12-19 06:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 01:11:56'),
(375, 'TEST-EQ-005', '[TEST/SAMPLE] Earthquake Integration Record - Sangli Western Taluka', 'test-sample-eq-sangli-western-005', 4, '[TEST/SAMPLE] Integration test record for Earthquake safety guidance linking in Sangli.', 'low', 120, 'Shirala and Valva border wards, Sangli', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 05:41:56', NULL, '2026-12-19 05:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 00:11:56'),
(376, 'TEST-EQ-006', '[TEST/SAMPLE] Earthquake Integration Record - Thane Palghar Fringe', 'test-sample-eq-thane-fringe-006', 4, '[TEST/SAMPLE] Integration test record verifying micro-tremor awareness notice format in Thane.', 'medium', 128, 'Bhiwandi northern urban fringe, Thane', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 04:41:56', NULL, '2026-12-19 04:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 23:11:56'),
(377, 'TEST-EQ-007', '[TEST/SAMPLE] Earthquake Integration Record - Pune Sahyadri Foothills', 'test-sample-eq-pune-foothills-007', 4, '[TEST/SAMPLE] Integration test record for structural inspection test alert in Pune.', 'low', 112, 'Mulshi and Lavasa valley foothills, Pune', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 03:41:56', NULL, '2026-12-19 03:41:56', NULL, '2026-12-23 10:41:56', '2026-12-23 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 22:11:56'),
(378, 'TEST-EQ-008', '[TEST/SAMPLE] Earthquake Integration Record - Nanded Southern Basin', 'test-sample-eq-nanded-basin-008', 4, '[TEST/SAMPLE] Integration test record checking multi-district Earthquake list serialization in Nanded.', 'low', 132, 'Degloor and Mukhed southern perimeter, Nanded', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 02:41:56', NULL, '2026-12-19 02:41:56', NULL, '2026-12-23 10:41:56', '2026-12-23 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 21:11:56'),
(379, 'TEST-EQ-009', '[TEST/SAMPLE] Earthquake Integration Record - Raigad Western Belt', 'test-sample-eq-raigad-belt-009', 4, '[TEST/SAMPLE] Integration test record verifying Earthquake detail endpoint in Raigad.', 'high', 126, 'Roha and Mangaon interior hills, Raigad', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 01:41:56', NULL, '2026-12-19 01:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 20:11:56'),
(380, 'TEST-EQ-010', '[TEST/SAMPLE] Earthquake Integration Record - Solapur Border Zone', 'test-sample-eq-solapur-border-010', 4, '[TEST/SAMPLE] Integration test record completing the 10-item Earthquake test batch in Solapur.', 'low', 130, 'Akkalkot southeastern plains, Solapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 00:41:56', NULL, '2026-12-19 00:41:56', NULL, '2026-12-23 10:41:56', '2026-12-23 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 19:11:56'),
(381, 'TEST-RD-001', '[TEST/SAMPLE] Road Blockage Integration Record - Pune Mumbai Expressway', 'test-sample-road-expressway-lonavala-001', 5, '[TEST/SAMPLE] Integration test record verifying Road Blockage alert metadata near Lonavala Ghat, Pune. Not an actual NHAI closure.', 'high', 113, 'Khandala tunnel approach westbound carriageway, Pune', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 09:41:56', NULL, '2026-12-19 09:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 04:11:56'),
(382, 'TEST-RD-002', '[TEST/SAMPLE] Road Blockage Integration Record - Kasara Ghat NH160', 'test-sample-road-kasara-ghat-002', 5, '[TEST/SAMPLE] Integration test record testing Igatpuri Kasara Ghat NULL-coordinate road blockage record in Nashik.', 'high', 123, 'Kasara Ghat single-lane diversion sector, Nashik', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 08:41:56', NULL, '2026-12-19 08:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 03:11:56'),
(383, 'TEST-RD-003', '[TEST/SAMPLE] Road Blockage Integration Record - Sangli Miraj Civic Link', 'test-sample-road-miraj-link-003', 5, '[TEST/SAMPLE] Integration test record checking city traffic diversion details for Miraj, Sangli.', 'medium', 121, 'Miraj Mission Hospital railway overbridge detour, Sangli', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 07:41:56', NULL, '2026-12-19 07:41:56', NULL, '2026-12-20 22:41:56', '2026-12-20 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 02:11:56'),
(384, 'TEST-RD-004', '[TEST/SAMPLE] Road Blockage Integration Record - Kolhapur Shiroli Approach', 'test-sample-road-kolhapur-shiroli-004', 5, '[TEST/SAMPLE] Integration test record checking Kolhapur highway closure filter.', 'critical', 114, 'NH48 Shiroli flyover service-lane closure test, Kolhapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 06:41:56', NULL, '2026-12-19 06:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 01:11:56'),
(385, 'TEST-RD-005', '[TEST/SAMPLE] Road Blockage Integration Record - Mumbai Eastern Freeway', 'test-sample-road-mumbai-freeway-005', 5, '[TEST/SAMPLE] Integration test record testing urban arterial diversion schema in Mumbai.', 'medium', 116, 'Chembur-Wadala elevated ramp diversion test, Mumbai', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 05:41:56', NULL, '2026-12-19 05:41:56', NULL, '2026-12-20 22:41:56', '2026-12-20 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 00:11:56'),
(386, 'TEST-RD-006', '[TEST/SAMPLE] Road Blockage Integration Record - Satara Khambatki Ghat', 'test-sample-road-satara-khambatki-006', 5, '[TEST/SAMPLE] Integration test record for ghat highway obstruction display in Satara.', 'high', 118, 'Khambatki Ghat north-bound lane diversion, Satara', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 04:41:56', NULL, '2026-12-19 04:41:56', NULL, '2026-12-20 22:41:56', '2026-12-20 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 23:11:56'),
(387, 'TEST-RD-007', '[TEST/SAMPLE] Road Blockage Integration Record - Thane Ghodbunder Road', 'test-sample-road-thane-ghodbunder-007', 5, '[TEST/SAMPLE] Integration test record checking multi-word search in Road Blockage alerts for Thane.', 'medium', 128, 'Gaimukh Ghat bend carriageway maintenance zone, Thane', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 03:41:56', NULL, '2026-12-19 03:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 22:11:56'),
(388, 'TEST-RD-008', '[TEST/SAMPLE] Road Blockage Integration Record - Chiplun Kumbharli Ghat', 'test-sample-road-chiplun-kumbharli-008', 5, '[TEST/SAMPLE] Integration test record for Konkan-Desh ghat connector notice in Chiplun, Ratnagiri.', 'medium', 125, 'Kumbharli Ghat steep hairpin bend sector, Ratnagiri', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 02:41:56', NULL, '2026-12-19 02:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 21:11:56'),
(389, 'TEST-RD-009', '[TEST/SAMPLE] Road Blockage Integration Record - Chhatrapati Sambhajinagar Ring', 'test-sample-road-sambhajinagar-ring-009', 5, '[TEST/SAMPLE] Integration test record verifying Marathwada road closure schema.', 'low', 131, 'Jalna Road eastern bypass intersection, Chhatrapati Sambhajinagar', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 01:41:56', NULL, '2026-12-19 01:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 20:11:56'),
(390, 'TEST-RD-010', '[TEST/SAMPLE] Road Blockage Integration Record - Ahmednagar Pune Highway', 'test-sample-road-ahmednagar-highway-010', 5, '[TEST/SAMPLE] Integration test record completing the 10-item Road Blockage batch in Ahmednagar.', 'low', 134, 'Supa bypass culvert repair diversion, Ahmednagar', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 00:41:56', NULL, '2026-12-19 00:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 19:11:56'),
(391, 'TEST-LS-001', '[TEST/SAMPLE] Landslide Integration Record - Mahad Poladpur Ghat', 'test-sample-landslide-mahad-poladpur-001', 6, '[TEST/SAMPLE] Integration test record verifying Landslide category schema in Mahad, Raigad. Synthetic test data only.', 'critical', 127, 'Ambenali approach and hillfoot settlements, Raigad', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 09:41:56', NULL, '2026-12-19 09:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 04:11:56'),
(392, 'TEST-LS-002', '[TEST/SAMPLE] Landslide Integration Record - Lonavala Amrutanjan Point', 'test-sample-landslide-lonavala-ghat-002', 6, '[TEST/SAMPLE] Integration test record for hillside boulder risk card in Lonavala, Pune.', 'high', 113, 'Khandala ghat cutting wall near Amrutanjan curve, Pune', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 08:41:56', NULL, '2026-12-19 08:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 03:11:56'),
(393, 'TEST-LS-003', '[TEST/SAMPLE] Landslide Integration Record - Mahabaleshwar Pasarni Slope', 'test-sample-landslide-mahabaleshwar-003', 6, '[TEST/SAMPLE] Integration test record for Western Ghats mudslide notice in Mahabaleshwar, Satara.', 'high', 119, 'Pasarni-Mahabaleshwar hill slope embankment, Satara', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 07:41:56', NULL, '2026-12-19 07:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 02:11:56'),
(394, 'TEST-LS-004', '[TEST/SAMPLE] Landslide Integration Record - Chiplun Parshuram Ghat', 'test-sample-landslide-chiplun-parshuram-004', 6, '[TEST/SAMPLE] Integration test record for Parshuram Ghat slope-stability sample data in Ratnagiri.', 'high', 125, 'Parshuram Ghat NH66 hillside cutting, Ratnagiri', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 06:41:56', NULL, '2026-12-19 06:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 01:11:56'),
(395, 'TEST-LS-005', '[TEST/SAMPLE] Landslide Integration Record - Igatpuri Thal Ghat Ridge', 'test-sample-landslide-igatpuri-005', 6, '[TEST/SAMPLE] Integration test record verifying NULL coordinate Landslide record in Igatpuri, Nashik.', 'medium', 123, 'Thal Ghat steep basalt cutting, Nashik', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 05:41:56', NULL, '2026-12-19 05:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 00:11:56'),
(396, 'TEST-LS-006', '[TEST/SAMPLE] Landslide Integration Record - Ratnagiri Hathkhamba Slope', 'test-sample-landslide-ratnagiri-006', 6, '[TEST/SAMPLE] Integration test record validating Coastal Konkan Landslide filtering in Ratnagiri.', 'medium', 124, 'Hathkhamba-Pali laterite hill cutting, Ratnagiri', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 04:41:56', NULL, '2026-12-19 04:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 23:11:56'),
(397, 'TEST-LS-007', '[TEST/SAMPLE] Landslide Integration Record - Alibag Kankeshwar Foothills', 'test-sample-landslide-alibag-007', 6, '[TEST/SAMPLE] Integration test record testing low-severity Landslide guidance linkage in Raigad.', 'low', 126, 'Kankeshwar hill staircase and base hamlet road, Raigad', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 03:41:56', NULL, '2026-12-19 03:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 22:11:56'),
(398, 'TEST-LS-008', '[TEST/SAMPLE] Landslide Integration Record - Mumbai Suburban Ghatkopar Slope', 'test-sample-landslide-mumbai-suburban-008', 6, '[TEST/SAMPLE] Integration test record simulating urban hill-cut alert layout in Mumbai Suburban.', 'critical', 117, 'Parksite-Saki Vihar steep rock cutting belt, Mumbai Suburban', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 02:41:56', NULL, '2026-12-19 02:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 21:11:56'),
(399, 'TEST-LS-009', '[TEST/SAMPLE] Landslide Integration Record - Amravati Gawilgarh Escarpment', 'test-sample-landslide-amravati-009', 6, '[TEST/SAMPLE] Integration test record checking Satpura escarpment Landslide filtering in Amravati.', 'medium', 136, 'Chikhaldara approach ridge cutting, Amravati', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 01:41:56', NULL, '2026-12-19 01:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 20:11:56'),
(400, 'TEST-LS-010', '[TEST/SAMPLE] Landslide Integration Record - Kolhapur Amba Ghat Curve', 'test-sample-landslide-kolhapur-amba-010', 6, '[TEST/SAMPLE] Integration test record completing the 10-item Landslide batch for Kolhapur district.', 'high', 114, 'Amba Ghat section km 14 embankment, Kolhapur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 00:41:56', NULL, '2026-12-19 00:41:56', NULL, '2026-12-21 22:41:56', '2026-12-21 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 19:11:56'),
(401, 'TEST-OTH-001', '[TEST/SAMPLE] Other Emergency Integration Record - Ratnagiri Coastal Squall', 'test-sample-other-ratnagiri-squall-001', 7, '[TEST/SAMPLE] Integration test record verifying Other Emergencies rendering for coastal wind gusts in Ratnagiri. Test payload only.', 'high', 124, 'Mirkarwada harbor and coastal fishing hamlets, Ratnagiri', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 09:41:56', NULL, '2026-12-19 09:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 04:11:56'),
(402, 'TEST-OTH-002', '[TEST/SAMPLE] Other Emergency Integration Record - Alibag Coastal Tide Advisory', 'test-sample-other-alibag-tide-002', 7, '[TEST/SAMPLE] Integration test record checking high-tide safety template in Alibag, Raigad.', 'medium', 126, 'Mandwa jetty and Alibag shoreline promenade, Raigad', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 08:41:56', NULL, '2026-12-19 08:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 03:11:56'),
(403, 'TEST-OTH-003', '[TEST/SAMPLE] Other Emergency Integration Record - Jalgaon Heatwave Shelter Notice', 'test-sample-other-jalgaon-heatwave-003', 7, '[TEST/SAMPLE] Integration test record validating heatwave preparedness metadata in Jalgaon.', 'high', 135, 'Jalgaon urban wards and bus terminus cooling points, Jalgaon', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 07:41:56', NULL, '2026-12-19 07:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 02:11:56'),
(404, 'TEST-OTH-004', '[TEST/SAMPLE] Other Emergency Integration Record - Nagpur Thunderstorm Lightning', 'test-sample-other-nagpur-lightning-004', 7, '[TEST/SAMPLE] Integration test record checking severe lightning metadata in Nagpur.', 'critical', 129, 'Kamptee and Umred open agricultural plains, Nagpur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 06:41:56', NULL, '2026-12-19 06:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 01:11:56'),
(405, 'TEST-OTH-005', '[TEST/SAMPLE] Other Emergency Integration Record - Pune Power Feeder Outage', 'test-sample-other-pune-grid-005', 7, '[TEST/SAMPLE] Integration test record verifying utility disruption formatting in Pune.', 'low', 112, 'Kothrud-Bavdhan substation maintenance feeder area, Pune', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 05:41:56', NULL, '2026-12-19 05:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-19 00:11:56'),
(406, 'TEST-OTH-006', '[TEST/SAMPLE] Other Emergency Integration Record - Mumbai High Tide Promenade', 'test-sample-other-mumbai-tide-006', 7, '[TEST/SAMPLE] Integration test record testing high-swell coastal crowd notice in Mumbai.', 'medium', 116, 'Marine Drive and Worli seaface walkway, Mumbai', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 04:41:56', NULL, '2026-12-19 04:41:56', NULL, '2026-12-20 22:41:56', '2026-12-20 22:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 23:11:56'),
(407, 'TEST-OTH-007', '[TEST/SAMPLE] Other Emergency Integration Record - Thane Industrial Gas Odor Check', 'test-sample-other-thane-hazmat-007', 7, '[TEST/SAMPLE] Integration test record validating hazmat emergency guidance structure in Thane.', 'critical', 128, 'Trans-Thane Creek industrial corridor perimeter, Thane', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 03:41:56', NULL, '2026-12-19 03:41:56', NULL, '2026-12-20 10:41:56', '2026-12-20 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 22:11:56'),
(408, 'TEST-OTH-008', '[TEST/SAMPLE] Other Emergency Integration Record - Latur Cold Wave Livestock Advisory', 'test-sample-other-latur-weather-008', 7, '[TEST/SAMPLE] Integration test record checking rural weather-advisory fields in Latur.', 'low', 133, 'Udgir and Nilanga rural agricultural clusters, Latur', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 02:41:56', NULL, '2026-12-19 02:41:56', NULL, '2026-12-22 10:41:56', '2026-12-22 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 21:11:56'),
(409, 'TEST-OTH-009', '[TEST/SAMPLE] Other Emergency Integration Record - Nanded Gusty Squall Alert', 'test-sample-other-nanded-squall-009', 7, '[TEST/SAMPLE] Integration test record validating severity low/medium filtering in Nanded.', 'medium', 132, 'Ardhapur and Mudkhed rural block roads, Nanded', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 01:41:56', NULL, '2026-12-19 01:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 20:11:56'),
(410, 'TEST-OTH-010', '[TEST/SAMPLE] Other Emergency Integration Record - Sangli Drinking Water Pipeline', 'test-sample-other-sangli-water-010', 7, '[TEST/SAMPLE] Integration test record completing the 10-item Other Emergencies batch in Sangli.', 'low', 120, 'Kupwad civic water distribution zone, Sangli', NULL, 'DRAFT', 'NOT_SUBMITTED', 'DRAFT', 0, 1, '2026-12-19 00:41:56', NULL, '2026-12-19 00:41:56', NULL, '2026-12-21 10:41:56', '2026-12-21 10:41:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-19 05:11:56', NULL, '2026-12-18 19:11:56');

-- --------------------------------------------------------

--
-- Table structure for table `emergency_alert_audit_logs`
--

CREATE TABLE `emergency_alert_audit_logs` (
  `id` int(11) NOT NULL,
  `audit_code` varchar(64) DEFAULT NULL,
  `alert_id` int(11) NOT NULL,
  `action` varchar(80) NOT NULL,
  `previous_status` varchar(32) DEFAULT NULL,
  `new_status` varchar(32) DEFAULT NULL,
  `performed_by` int(11) DEFAULT NULL,
  `actor_role` varchar(32) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `verification_note` text DEFAULT NULL,
  `details` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `emergency_alert_media`
--

CREATE TABLE `emergency_alert_media` (
  `id` int(11) NOT NULL,
  `alert_id` int(11) NOT NULL,
  `media_type` enum('image','document','map','video') NOT NULL DEFAULT 'image',
  `media_url` varchar(500) NOT NULL,
  `caption` varchar(255) DEFAULT NULL,
  `display_order` int(11) NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `emergency_categories`
--

CREATE TABLE `emergency_categories` (
  `id` int(11) NOT NULL,
  `category_name` varchar(100) NOT NULL,
  `category_name_mr` varchar(120) DEFAULT NULL,
  `category_name_hi` varchar(120) DEFAULT NULL,
  `category_slug` varchar(80) NOT NULL,
  `description` text DEFAULT NULL,
  `icon_name` varchar(64) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `emergency_categories`
--

INSERT INTO `emergency_categories` (`id`, `category_name`, `category_name_mr`, `category_name_hi`, `category_slug`, `description`, `icon_name`, `is_active`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Flood Alerts', 'पूर सूचना', 'बाढ़ अलर्ट', 'flood-alerts', 'River overflow, dam discharge, and urban flood advisories.', 'waves', 1, '2026-12-17 16:05:51', '2026-12-19 06:46:40', NULL),
(2, 'Heavy Rainfall', 'मुसळधार पाऊस', 'भारी वर्षा', 'heavy-rainfall', 'Intense monsoon downpour, cloudburst, and waterlogging warnings.', 'cloud_rain', 1, '2026-12-17 16:05:51', '2026-12-19 06:46:40', NULL),
(3, 'Fire Alerts', 'आग सूचना', 'आग अलर्ट', 'fire-alerts', 'Industrial, residential, and forest fire safety alerts.', 'flame', 1, '2026-12-17 16:05:51', '2026-12-19 06:46:40', NULL),
(4, 'Earthquake', 'भूकंप', 'भूकंप अलर्ट', 'earthquake', 'Seismic tremor notifications and aftershock preparedness guidance.', 'activity', 1, '2026-12-17 16:05:51', '2026-12-19 06:46:40', NULL),
(5, 'Road Blockage', 'रस्ता बंद', 'सड़क अवरोध', 'road-blockage', 'Highway closures, submerged bridges, and major traffic diversions.', 'construction', 1, '2026-12-17 16:05:51', '2026-12-19 06:46:40', NULL),
(6, 'Landslide', 'दरड कोसळणे', 'भूस्खलन अलर्ट', 'landslide', 'Ghat section rockfall, mudslide, and slope instability alerts.', 'mountain', 1, '2026-12-17 16:05:51', '2026-12-19 06:46:40', NULL),
(7, 'Other Emergencies', 'इतर आपत्कालीन सूचना', 'अन्य आपातकालीन अलर्ट', 'other-emergencies', 'Cyclone, lightning, gas leak, and general civil defense advisories.', 'alert_triangle', 1, '2026-12-17 16:05:51', '2026-12-19 06:46:40', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `emergency_locations`
--

CREATE TABLE `emergency_locations` (
  `id` int(11) NOT NULL,
  `location_code` varchar(64) DEFAULT NULL,
  `location_name` varchar(160) DEFAULT NULL,
  `country` varchar(80) NOT NULL DEFAULT 'India',
  `state` varchar(100) NOT NULL,
  `district` varchar(100) NOT NULL,
  `city` varchar(100) NOT NULL,
  `area_name` varchar(150) DEFAULT NULL,
  `full_address` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `is_coordinates_verified` tinyint(1) NOT NULL DEFAULT 0,
  `is_demo` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `emergency_locations`
--

INSERT INTO `emergency_locations` (`id`, `location_code`, `location_name`, `country`, `state`, `district`, `city`, `area_name`, `full_address`, `latitude`, `longitude`, `is_coordinates_verified`, `is_demo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(112, 'LOC_MH_PUNE', 'Pune District Center', 'India', 'Maharashtra', 'Pune', 'Pune', 'Shivajinagar', 'Pune District Emergency Reference Area, Maharashtra', 18.5204000, 73.8567000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(113, 'LOC_MH_LONAVALA', 'Lonavala Ghat Zone', 'India', 'Maharashtra', 'Pune', 'Lonavala', 'Khandala Ghat', 'Lonavala Highway Section, Pune District, Maharashtra', 18.7557000, 73.4091000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(114, 'LOC_MH_KOLHAPUR', 'Kolhapur Panchganga Belt', 'India', 'Maharashtra', 'Kolhapur', 'Kolhapur', 'Kasba Bawada', 'Kolhapur Municipal Area, Maharashtra', 16.6913000, 74.2449000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(115, 'LOC_MH_SHIROL', 'Shirol Riverfront Sub-Area', 'India', 'Maharashtra', 'Kolhapur', 'Shirol', 'Kurundwad Road', 'Shirol Taluka, Kolhapur District, Maharashtra', NULL, NULL, 0, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(116, 'LOC_MH_MUMBAI', 'Mumbai Metropolitan Center', 'India', 'Maharashtra', 'Mumbai', 'Mumbai', 'Mumbai Central', 'Greater Mumbai Region, Maharashtra', 19.0760000, 72.8777000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(117, 'LOC_MH_ANDHERI', 'Mumbai Suburban West Sub-Area', 'India', 'Maharashtra', 'Mumbai Suburban', 'Mumbai', 'Andheri West', 'Western Suburbs Test Zone, Mumbai, Maharashtra', NULL, NULL, 0, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(118, 'LOC_MH_SATARA', 'Satara Central Region', 'India', 'Maharashtra', 'Satara', 'Satara', 'Powai Naka', 'Satara City & Koyna Catchment Belt, Maharashtra', 17.6859000, 73.9933000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(119, 'LOC_MH_MAHABAL', 'Mahabaleshwar Ghat Area', 'India', 'Maharashtra', 'Satara', 'Mahabaleshwar', 'Ambenali Ghat', 'Mahabaleshwar Hill Slope Area, Satara, Maharashtra', NULL, NULL, 0, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(120, 'LOC_MH_SANGLI', 'Sangli Krishna Basin', 'India', 'Maharashtra', 'Sangli', 'Sangli', 'Irwin Bridge Road', 'Sangli City Riverbank Zone, Maharashtra', 16.8544000, 74.5642000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(121, 'LOC_MH_MIRAJ', 'Miraj Railway & Civic Area', 'India', 'Maharashtra', 'Sangli', 'Miraj', 'Station Road', 'Miraj Town Test Area, Sangli District, Maharashtra', 16.8242000, 74.6466000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(122, 'LOC_MH_NASHIK', 'Nashik Godavari Basin', 'India', 'Maharashtra', 'Nashik', 'Nashik', 'Panchavati', 'Nashik Municipal Area, Maharashtra', 19.9973000, 73.7910000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(123, 'LOC_MH_IGATPURI', 'Igatpuri Kasara Ghat', 'India', 'Maharashtra', 'Nashik', 'Igatpuri', 'Kasara Ghat Pass', 'Igatpuri Taluka, Nashik District, Maharashtra', NULL, NULL, 0, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(124, 'LOC_MH_RATNAGIRI', 'Ratnagiri Coastal Center', 'India', 'Maharashtra', 'Ratnagiri', 'Ratnagiri', 'Mandvi Coast', 'Ratnagiri District Area, Maharashtra', 16.9921000, 73.2919000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(125, 'LOC_MH_CHIPLUN', 'Chiplun Vashishti Basin', 'India', 'Maharashtra', 'Ratnagiri', 'Chiplun', 'Market Area', 'Chiplun Municipal Zone, Ratnagiri, Maharashtra', 17.5323000, 73.5177000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(126, 'LOC_MH_RAIGAD', 'Alibag Coastal Center', 'India', 'Maharashtra', 'Raigad', 'Alibag', 'Alibag Beach Road', 'Raigad District Headquarters Area, Maharashtra', 18.5122000, 73.2234000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(127, 'LOC_MH_MAHAD', 'Mahad Savitri Basin', 'India', 'Maharashtra', 'Raigad', 'Mahad', 'Savitri Bridge Area', 'Mahad Taluka Test Area, Raigad, Maharashtra', NULL, NULL, 0, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(128, 'LOC_MH_THANE', 'Thane Creek Urban Center', 'India', 'Maharashtra', 'Thane', 'Thane', 'Ghodbunder Road', 'Thane Municipal Region, Maharashtra', 19.2183000, 72.9781000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(129, 'LOC_MH_NAGPUR', 'Nagpur Vidarbha Center', 'India', 'Maharashtra', 'Nagpur', 'Nagpur', 'Sitabuldi', 'Nagpur City Central Area, Maharashtra', 21.1458000, 79.0882000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(130, 'LOC_MH_SOLAPUR', 'Solapur Bhima Basin', 'India', 'Maharashtra', 'Solapur', 'Solapur', 'Sidheshwar Area', 'Solapur City Area, Maharashtra', 17.6581000, 75.9068000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(131, 'LOC_MH_SAMBHAJI', 'Chhatrapati Sambhajinagar Center', 'India', 'Maharashtra', 'Chhatrapati Sambhajinagar', 'Chhatrapati Sambhajinagar', 'CIDCO N-5', 'Chhatrapati Sambhajinagar City Area, Maharashtra', 19.8773000, 75.3390000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(132, 'LOC_MH_NANDED', 'Nanded Godavari Belt', 'India', 'Maharashtra', 'Nanded', 'Nanded', 'Wazirabad', 'Nanded Municipal Area, Maharashtra', 19.1602000, 77.3150000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(133, 'LOC_MH_LATUR', 'Latur Marathwada Center', 'India', 'Maharashtra', 'Latur', 'Latur', 'Gandhi Chowk', 'Latur City Area, Maharashtra', 18.3972000, 76.5678000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(134, 'LOC_MH_AHMEDNAGAR', 'Ahmednagar Central Zone', 'India', 'Maharashtra', 'Ahmednagar', 'Ahmednagar', 'Savedi', 'Ahmednagar Municipal Area, Maharashtra', 19.0946000, 74.7384000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(135, 'LOC_MH_JALGAON', 'Jalgaon Tapi Basin', 'India', 'Maharashtra', 'Jalgaon', 'Jalgaon', 'Station Chowk', 'Jalgaon City Area, Maharashtra', 21.0101000, 75.5684000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(136, 'LOC_MH_AMRAVATI', 'Amravati Chikhaldara Belt', 'India', 'Maharashtra', 'Amravati', 'Amravati', 'Rajkamal Square', 'Amravati Region, Maharashtra', 20.9333000, 77.7500000, 1, 1, '2026-12-18 12:16:13', '2026-12-18 12:16:13', NULL),
(137, 'LOC-CAP-394CA0E87EEF', 'Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Maharashtra', 'Maharashtra', NULL, 'Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:45', '2026-12-18 15:36:45', NULL),
(138, 'LOC-CAP-5DE515700E99', 'Dharashiv,Latur,Solapur districts of Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Dharashiv,Latur,Solapur districts of Maharashtra', 'Dharashiv,Latur,Solapur districts of Maharashtra', NULL, 'Dharashiv,Latur,Solapur districts of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:45', '2026-12-18 15:36:45', NULL),
(139, 'LOC-CAP-A196AD6C571F', 'Pune district of Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Pune district of Maharashtra', 'Pune district of Maharashtra', NULL, 'Pune district of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:46', '2026-12-18 15:36:46', NULL),
(140, 'LOC-CAP-F665C8845B09', 'Kolhapur,Sindhudurg districts of Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Kolhapur,Sindhudurg districts of Maharashtra', 'Kolhapur,Sindhudurg districts of Maharashtra', NULL, 'Kolhapur,Sindhudurg districts of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:46', '2026-12-18 15:36:46', NULL),
(141, 'LOC-CAP-9E9491E89F09', '4 districts of Maharashtra, Maharashtra', 'India', 'Maharashtra', '4 districts of Maharashtra', '4 districts of Maharashtra', NULL, '4 districts of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:46', '2026-12-18 15:36:46', NULL),
(142, 'LOC-CAP-79C3D12CCC45', 'Satara,Solapur districts of Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Satara,Solapur districts of Maharashtra', 'Satara,Solapur districts of Maharashtra', NULL, 'Satara,Solapur districts of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:47', '2026-12-18 15:36:47', NULL),
(143, 'LOC-CAP-96226B724768', 'Hingoli district of Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Hingoli district of Maharashtra', 'Hingoli district of Maharashtra', NULL, 'Hingoli district of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:48', '2026-12-18 15:36:48', NULL),
(144, 'LOC-CAP-268069F6B7C8', 'Pune,Ratnagiri,Sindhudurg districts of Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Pune,Ratnagiri,Sindhudurg districts of Maharashtra', 'Pune,Ratnagiri,Sindhudurg districts of Maharashtra', NULL, 'Pune,Ratnagiri,Sindhudurg districts of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:48', '2026-12-18 15:36:48', NULL),
(145, 'LOC-CAP-07307189D0FC', 'Kolhapur,Sangli,Satara districts of Maharashtra, Maharashtra', 'India', 'Maharashtra', 'Kolhapur,Sangli,Satara districts of Maharashtra', 'Kolhapur,Sangli,Satara districts of Maharashtra', NULL, 'Kolhapur,Sangli,Satara districts of Maharashtra, Maharashtra, India', NULL, NULL, 0, 0, '2026-12-18 15:36:49', '2026-12-18 15:36:49', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `emergency_services`
--

CREATE TABLE `emergency_services` (
  `id` int(11) NOT NULL,
  `service_name` varchar(150) NOT NULL,
  `service_type` varchar(64) NOT NULL,
  `address` varchar(255) NOT NULL,
  `phone` varchar(30) NOT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `emergency_services`
--

INSERT INTO `emergency_services` (`id`, `service_name`, `service_type`, `address`, `phone`, `latitude`, `longitude`, `is_active`, `created_at`) VALUES
(1, 'National Emergency Response System (ERSS)', 'emergency', 'All Maharashtra / India Unified Dispatch Control Room', '112', NULL, NULL, 1, '2026-12-18 15:35:10'),
(2, 'Maharashtra State Emergency Operations Centre (SEOC - MSDMA)', 'disaster', 'Mantralaya, Mumbai, Maharashtra', '1070', NULL, NULL, 1, '2026-12-18 15:35:10'),
(3, 'District Emergency Operations Centre (DEOC Maharashtra)', 'disaster', 'District Collectorate Control Rooms, Maharashtra', '1077', NULL, NULL, 1, '2026-12-18 15:35:10'),
(4, 'NDMA Disaster Management Helpline', 'disaster', 'National Disaster Management Authority, India', '1078', NULL, NULL, 1, '2026-12-18 15:35:10'),
(5, 'Maharashtra Police Control Room', 'police', 'Maharashtra State Police Emergency Dispatch', '100', NULL, NULL, 1, '2026-12-18 15:35:10'),
(6, 'Directorate of Maharashtra Fire Services', 'fire', 'Maharashtra Fire & Rescue Dispatch', '101', NULL, NULL, 1, '2026-12-18 15:35:10'),
(7, 'Maharashtra Emergency Medical Ambulance Service', 'ambulance', 'State Emergency Medical Services (MEMS)', '108', NULL, NULL, 1, '2026-12-18 15:35:10'),
(8, 'NHAI National Highway Helpline', 'highway', 'National Highways Authority of India 24x7 Helpline', '1033', NULL, NULL, 1, '2026-12-18 15:35:10');

-- --------------------------------------------------------

--
-- Table structure for table `government_categories`
--

CREATE TABLE `government_categories` (
  `category_id` int(11) NOT NULL,
  `category_code` varchar(60) NOT NULL,
  `category_name` varchar(120) NOT NULL,
  `category_name_mr` varchar(140) DEFAULT NULL,
  `category_name_hi` varchar(140) DEFAULT NULL,
  `category_description` text DEFAULT NULL,
  `category_description_mr` text DEFAULT NULL,
  `category_description_hi` text DEFAULT NULL,
  `icon_name` varchar(64) NOT NULL DEFAULT 'public_info',
  `display_order` int(11) NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `government_categories`
--

INSERT INTO `government_categories` (`category_id`, `category_code`, `category_name`, `category_name_mr`, `category_name_hi`, `category_description`, `category_description_mr`, `category_description_hi`, `icon_name`, `display_order`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'GOVT_SCHEMES', 'Government Schemes', 'सरकारी योजना', 'सरकारी योजनाएं', 'Official state and central welfare and citizen benefit schemes.', 'राज्य व केंद्र शासनाच्या अधिकृत कल्याणकारी व नागरिक योजना.', 'राज्य और केंद्र सरकार की आधिकारिक कल्याणकारी एवं नागरिक योजनाएं।', 'schemes', 1, 1, '2026-12-19 10:21:19', '2026-12-19 10:21:19'),
(2, 'GOVT_ANNOUNCEMENTS', 'Government Announcements', 'शासकीय घोषणा', 'सरकारी घोषणाएं', 'Verified official announcements, meteorological alerts, and forecasts.', 'सत्यापित अधिकृत शासकीय घोषणा आणि हवामान अद्यतने.', 'सत्यापित आधिकारिक सरकारी घोषणाएं और मौसम अपडेट।', 'announcements', 2, 1, '2026-12-19 10:21:19', '2026-12-19 12:09:26'),
(3, 'PUBLIC_NOTICES', 'Public Notices', 'सार्वजनिक सूचना', 'सार्वजनिक सूचनाएं', 'Civic circulars, Government Resolutions (GRs), and official public notices.', 'नागरी परिपत्रके, शासन निर्णय (GR) आणि अधिकृत सार्वजनिक सूचना.', 'नागरिक परिपत्र, सरकारी प्रस्ताव (GR) और आधिकारिक सार्वजनिक सूचनाएं।', 'notices', 3, 1, '2026-12-19 10:21:19', '2026-12-19 12:09:26'),
(4, 'DISASTER_RELIEF', 'Disaster Relief Information', 'आपत्ती मदत माहिती', 'आपदा राहत जानकारी', 'Official preparedness resources, CAP disaster portal, and SEOC guidance.', 'अधिकृत आपत्ती सज्जता, सचेत पोर्टल आणि मदत मार्गदर्शक सूचना.', 'आधिकारिक आपदा तैयारी, सचेत पोर्टल और राहत मार्गदर्शन।', 'relief', 4, 1, '2026-12-19 10:21:19', '2026-12-19 12:09:26'),
(5, 'IMPORTANT_HELPLINES', 'Important Helplines', 'महत्त्वाचे हेल्पलाइन', 'महत्वपूर्ण हेल्पलाइन', 'Verified national and state emergency and highway helpline numbers.', 'सत्यापित राष्ट्रीय व राज्य आपत्कालीन आणि महामार्ग हेल्पलाइन क्रमांक.', 'सत्यापित राष्ट्रीय और राज्य आपातकालीन एवं राजमार्ग हेल्पलाइन नंबर।', 'helplines', 5, 1, '2026-12-19 10:21:19', '2026-12-19 12:09:26'),
(6, 'CITIZEN_SERVICES', 'Citizen Services', 'नागरिक सेवा', 'नागरिक सेवाएं', 'Official e-governance portals for certificates, land records, and digital docs.', 'प्रमाणपत्रे, ७/१२ उतारा आणि डिजिटल कागदपत्रांसाठी अधिकृत ई-प्रशासन सेवा.', 'प्रमाणपत्र, भूमि अभिलेख और डिजिटल दस्तावेजों के लिए आधिकारिक ई-गवर्नेंस सेवाएं।', 'services', 6, 1, '2026-12-19 10:21:19', '2026-12-19 12:09:26');

-- --------------------------------------------------------

--
-- Table structure for table `government_information`
--

CREATE TABLE `government_information` (
  `information_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `short_description` text NOT NULL,
  `full_description` longtext NOT NULL,
  `important_instructions` text DEFAULT NULL,
  `department_name` varchar(180) NOT NULL,
  `source_id` int(11) DEFAULT NULL,
  `official_source_url` varchar(500) NOT NULL,
  `document_url` varchar(500) DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `video_url` text DEFAULT NULL,
  `video_title` varchar(255) DEFAULT NULL,
  `video_thumbnail` text DEFAULT NULL,
  `language_code` varchar(10) NOT NULL DEFAULT 'en',
  `is_featured` tinyint(1) NOT NULL DEFAULT 0,
  `verification_status` enum('PENDING','VERIFIED','REJECTED') NOT NULL DEFAULT 'PENDING',
  `status` enum('DRAFT','PENDING_VERIFICATION','VERIFIED','APPROVED','PUBLISHED','REJECTED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  `created_by` int(11) DEFAULT NULL,
  `verified_by` int(11) DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL,
  `approved_by` int(11) DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `published_date` datetime DEFAULT NULL,
  `last_updated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `government_information`
--

INSERT INTO `government_information` (`information_id`, `category_id`, `title`, `short_description`, `full_description`, `important_instructions`, `department_name`, `source_id`, `official_source_url`, `document_url`, `image_url`, `video_url`, `video_title`, `video_thumbnail`, `language_code`, `is_featured`, `verification_status`, `status`, `created_by`, `verified_by`, `verified_at`, `approved_by`, `approved_at`, `published_date`, `last_updated`, `created_at`, `updated_at`) VALUES
(1, 1, 'Aaple Sarkar MahaDBT Official Schemes Portal', 'Official Direct Benefit Transfer (DBT) portal of Maharashtra for scholarships, farmer welfare, and citizen benefit schemes.', 'Aaple Sarkar MahaDBT is the official Direct Benefit Transfer platform operated by the Government of Maharashtra enabling eligible citizens, students, and farmers to check scheme eligibility, apply online, track status, and receive transparent Aadhaar-seeded benefits.', 'Verify eligibility criteria and required documents exclusively on https://mahadbt.maharashtra.gov.in.', 'Department of Information Technology, Govt. of Maharashtra', 19, 'https://mahadbt.maharashtra.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 1, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-01 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(2, 1, 'National Portal of India – Government Schemes & Citizen Guide', 'Single-window official portal providing verified information on Central and State Government schemes across sectors.', 'Operated by the National Informatics Centre (NIC), india.gov.in serves as the National Portal of India offering authenticated access to government welfare schemes, forms, ministries, and official citizen services across India.', 'Always confirm central scheme notifications on https://india.gov.in.', 'National Informatics Centre (NIC), Govt. of India', 19, 'https://india.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-02 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(3, 2, 'IMD Official Weather Forecasts & District Warnings', 'Official India Meteorological Department portal for monsoon forecasts, heavy rainfall alerts, and Maharashtra district warnings.', 'The India Meteorological Department (IMD) under the Ministry of Earth Sciences publishes official weather forecasts, regional meteorological bulletins, cyclone tracks, and color-coded district weather warnings.', 'Check official district warnings directly at https://mausam.imd.gov.in.', 'India Meteorological Department (IMD)', 2, 'https://mausam.imd.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-03 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(4, 2, 'Central Water Commission (CWC) Official Flood Forecasting Portal', 'Official river basin water level monitoring and flood forecasting advisories issued across India.', 'The Central Water Commission (CWC) operates flood forecasting stations across major river basins including Krishna, Godavari, and Tapi, publishing official danger-level monitoring bulletins at https://ffs.cwc.gov.in/.', 'Monitor official river water levels on https://ffs.cwc.gov.in/.', 'Central Water Commission (CWC)', 7, 'https://ffs.cwc.gov.in/', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-04 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(5, 3, 'Maharashtra Government Resolutions (GR) Repository', 'Official searchable archive of Government Resolutions, official orders, and departmental circulars of Maharashtra.', 'gr.maharashtra.gov.in is the official repository maintained by the Government of Maharashtra where citizens can view and download authentic Government Resolutions (GRs), gazette notices, and administrative orders.', 'Verify authentic GR numbers and dates via https://gr.maharashtra.gov.in.', 'General Administration Department, Govt. of Maharashtra', 19, 'https://gr.maharashtra.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-05 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(6, 3, 'Government of Maharashtra Official State Portal', 'Central gateway for state ministries, district administration websites, and official public circulars.', 'The official portal of the Government of Maharashtra (maharashtra.gov.in) provides verified links to all state ministries, district collectorates, public advisories, and statutory notices.', 'Visit https://www.maharashtra.gov.in for verified state circulars.', 'Government of Maharashtra', 19, 'https://www.maharashtra.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-06 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(7, 4, 'NDMA SACHET National Disaster Alert & Preparedness Portal', 'Common Alerting Protocol (CAP) early warning portal plus official NDMA disaster safety video channel.', 'SACHET is operated by the National Disaster Management Authority (NDMA) in coordination with IMD, CWC, FSI, and Maharashtra SDMA to publish real-time multi-hazard warnings and official Aapda Ka Samna safety awareness videos.', 'Follow official preparedness Dos and Donts via https://sachet.ndma.gov.in and official NDMA India channel.', 'National Disaster Management Authority (NDMA)', 3, 'https://sachet.ndma.gov.in', NULL, NULL, 'https://www.youtube.com/@ndmaindiagoi', 'NDMA India Official Disaster Preparedness Videos', NULL, 'en', 1, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-07 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(8, 4, 'Maharashtra State Disaster Management Authority (MSDMA)', 'State Disaster Management guidelines, State Emergency Operations Centre (1070), and District Control Room (1077) info.', 'The Maharashtra State Disaster Management Authority coordinates state disaster mitigation, relief management, and preparedness instructions through the State Emergency Operations Centre (SEOC: 1070) and District EOCs (1077).', 'Refer to https://sdma.maharashtra.gov.in for official Maharashtra disaster relief resources.', 'Maharashtra State Disaster Management Authority (MSDMA)', 4, 'https://sdma.maharashtra.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-08 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(9, 5, 'National & Maharashtra Emergency Helplines (112, 100, 101, 1070, 1077, 1078)', 'Official statutory emergency helpline numbers across Maharashtra and India for immediate police, fire, and disaster support.', 'Official emergency helpline numbers verified via NDMA and MSDMA: 112 (National Unified Emergency ERSS), 100 (Maharashtra Police), 101 (Maharashtra Fire Services), 1070 (State Disaster Control Room SEOC), 1077 (District Disaster Control Room DEOC), and 1078 (NDMA Disaster Helpline).', 'Dial 112 in immediate life-threatening emergencies.', 'NDMA / Maharashtra SDMA / Maharashtra Police', 4, 'https://www.ndma.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-09 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(10, 5, 'NHAI 24x7 National Highway Helpline (1033)', 'Dedicated toll-free 24x7 emergency and traffic assistance helpline (1033) for National Highways across India.', 'The National Highways Authority of India (NHAI) operates the 24x7 toll-free helpline number 1033 to assist motorists with highway accidents, emergency medical dispatch, crane support, and highway blockage reporting.', 'Call 1033 for emergencies on National Highways or check https://nhai.gov.in.', 'National Highways Authority of India (NHAI)', 9, 'https://nhai.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-10 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(11, 6, 'Aaple Sarkar Right to Public Services Portal', 'Apply online for Maharashtra income, domicile, caste certificates, and notified citizen services.', 'Under the Maharashtra Right to Public Services Act, citizens can apply online for notified certificates and public utility services through the Aaple Sarkar portal and track time-bound processing.', 'Access citizen services securely at https://aaplesarkar.mahaonline.gov.in.', 'Maharashtra State Commission for Right to Services', 19, 'https://aaplesarkar.mahaonline.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-11 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(12, 6, 'Mahabhumi Official Land Records (Satbara 7/12 & 8A) Portal', 'Official Revenue Department portal of Maharashtra to view 7/12 extracts, 8A extracts, and property maps.', 'Mahabhumi is operated by the Department of Revenue and Registration, Government of Maharashtra, offering digital access to Satbara Utara (7/12), 8A extracts, and MahaBhunaksha land maps.', 'View land records exclusively on https://mahabhumi.gov.in.', 'Department of Revenue, Govt. of Maharashtra', 19, 'https://mahabhumi.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-12 10:00:00', '2026-12-19 12:09:26', '2026-12-19 12:09:26', '2026-12-19 12:09:26'),
(13, 1, 'myScheme – National Welfare Schemes Discovery Portal', 'Official one-stop Government of India platform to discover and check eligibility for central and state welfare schemes.', 'Operated by the National e-Governance Division (NeGD), MeitY, myScheme enables citizens to search across central and state government welfare programs in agriculture, education, health, housing, and social welfare based on personal eligibility criteria.', 'Check eligibility criteria and navigate only to verified scheme application links at https://www.myscheme.gov.in.', 'National e-Governance Division (NeGD), MeitY', 19, 'https://www.myscheme.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 1, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-13 09:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(14, 1, 'PM-KISAN – Pradhan Mantri Kisan Samman Nidhi Portal', 'Official Ministry of Agriculture portal for eligible farmer family income support, e-KYC, and installment status.', 'Under Pradhan Mantri Kisan Samman Nidhi (PM-KISAN), eligible landholding farmer families receive direct financial support of Rs. 6,000 per year in three installments. The official portal provides farmer self-registration, Aadhaar e-KYC, and beneficiary payment tracking.', 'Complete Aadhaar-based e-KYC and track beneficiary status exclusively on https://pmkisan.gov.in.', 'Ministry of Agriculture and Farmers Welfare, Govt. of India', 19, 'https://pmkisan.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-13 10:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(15, 1, 'Ayushman Bharat – Pradhan Mantri Jan Arogya Yojana (AB-PMJAY)', 'National health assurance portal providing health coverage up to Rs. 5 lakh per eligible family per year.', 'Administered by the National Health Authority (NHA), Ayushman Bharat PM-JAY provides cashless secondary and tertiary hospitalization cover up to Rs. 5 lakh per family per year across public and empaneled private hospitals.', 'Verify family eligibility and find empaneled hospitals only via https://pmjay.gov.in.', 'National Health Authority (NHA), Govt. of India', 19, 'https://pmjay.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-13 11:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(16, 1, 'National Scholarship Portal (NSP) – Student Scholarships', 'Unified Government of India portal for central, state, and UGC scholarship registration and disbursement tracking.', 'Managed by MeitY and the Department of Higher Education, the National Scholarship Portal streamlines student One Time Registration (OTR), online scholarship submission, institutional verification, and Direct Benefit Transfer tracking.', 'Submit scholarship applications and verify OTR details at https://scholarships.gov.in.', 'Ministry of Electronics & IT / Dept. of Higher Education', 19, 'https://scholarships.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-13 12:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(17, 2, 'Press Information Bureau (PIB) Official Government Releases', 'Nodal Government of India portal for verified Cabinet decisions, policy announcements, and official press releases.', 'The Press Information Bureau (PIB) is the nodal central agency disseminating authentic official press releases, Cabinet announcements, departmental clarifications, and fact-checked policy updates from Ministries of the Government of India.', 'Verify central government press announcements directly on https://pib.gov.in.', 'Press Information Bureau (PIB), Govt. of India', 19, 'https://pib.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 1, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-14 09:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(18, 2, 'DGIPR Maharashtra Official State Information & Releases', 'Directorate General of Information and Public Relations portal for Maharashtra Cabinet briefings and state updates.', 'Operated by the Directorate General of Information and Public Relations (DGIPR), Government of Maharashtra, this portal publishes official state cabinet decisions, public welfare announcements, and verified district press notes.', 'Read verified Maharashtra State announcements at https://dgipr.maharashtra.gov.in.', 'Directorate General of Information and Public Relations, Maharashtra', 19, 'https://dgipr.maharashtra.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-14 10:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(19, 2, 'MyGov India Official Citizen Updates & Public Campaigns', 'Official Government of India citizen engagement platform for national campaigns, consultations, and public updates.', 'MyGov India provides citizens direct access to official public consultations, national awareness drives, policy announcements, and verified government initiatives across union ministries.', 'Participate in official consultations and campaigns via https://mygov.in.', 'MyGov India, Ministry of Electronics & IT', 19, 'https://mygov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-14 11:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(20, 2, 'Ministry of Health & Family Welfare (MoHFW) Official Advisories', 'Official national portal for verified public health guidelines, seasonal disease advisories, and health programs.', 'The Ministry of Health and Family Welfare publishes official public health advisories, vaccination updates, monsoon and heatwave health preparedness guidelines, and National Health Mission updates.', 'Follow verified public health advisories on https://www.mohfw.gov.in.', 'Ministry of Health and Family Welfare, Govt. of India', 19, 'https://www.mohfw.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-14 12:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(21, 3, 'CERT-In Official Cybersecurity Advisories & Alerts', 'Indian Computer Emergency Response Team portal publishing verified digital security warnings and citizen cyber advisories.', 'CERT-In under MeitY issues official vulnerability notes, phishing warnings, malware alerts, and safe digital banking guidance to protect Indian citizens and organizations from cyber threats.', 'Review authentic cybersecurity bulletins at https://www.cert-in.org.in.', 'Indian Computer Emergency Response Team (CERT-In)', 19, 'https://www.cert-in.org.in', NULL, NULL, NULL, NULL, NULL, 'en', 1, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-15 09:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(22, 3, 'Sanchar Saathi – Telecom Fraud & Lost Mobile Portal', 'Department of Telecommunications citizen portal to block lost phones, check SIM connections, and report suspected fraud.', 'Developed by the Department of Telecommunications (DoT), Sanchar Saathi empowers mobile subscribers to block/trace lost or stolen handsets via CEIR, verify mobile numbers issued in their name (TAFCOP), and report fraudulent calls or SMS.', 'Report lost phones or unauthorized SIMs strictly via https://sancharsaathi.gov.in.', 'Department of Telecommunications (DoT), Govt. of India', 19, 'https://sancharsaathi.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-15 10:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(23, 3, 'Maharashtra Police Official Portal & Public Safety Notices', 'Official Maharashtra Police website publishing citizen safety guidelines, public circulars, and statutory notices.', 'The official Maharashtra Police portal provides verified law-and-order circulars, cyber awareness tips, citizen portal links, and statewide police unit contact directories.', 'Access official Maharashtra Police notices at https://www.mahapolice.gov.in.', 'Maharashtra Police, Home Department, Govt. of Maharashtra', 5, 'https://www.mahapolice.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-15 11:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(24, 3, 'National Cyber Crime Reporting Portal (I4C)', 'Official Ministry of Home Affairs portal for filing cybercrime complaints and reading public cyber-safety advisories.', 'Operated by the Indian Cyber Crime Coordination Centre (I4C), cybercrime.gov.in enables citizens across India to file online complaints regarding financial fraud, social media harassment, identity theft, and cyber incidents.', 'Lodge verified cybercrime complaints only on https://cybercrime.gov.in.', 'Indian Cyber Crime Coordination Centre (I4C), MHA', 19, 'https://cybercrime.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-15 12:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(25, 4, 'National Disaster Response Force (NDRF) Relief & Rescue', 'Official NDRF portal for specialized disaster response operations, flood rescue readiness, and community safety.', 'The National Disaster Response Force (NDRF) under the Ministry of Home Affairs conducts specialized search, rescue, and disaster relief operations across floods, cyclones, earthquakes, and structural collapses throughout India.', 'Refer to official NDRF readiness resources at https://www.ndrf.gov.in.', 'National Disaster Response Force (NDRF), MHA', 3, 'https://www.ndrf.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-16 09:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(26, 4, 'National Centre for Seismology (NCS) Earthquake Bulletins', 'Official Ministry of Earth Sciences agency providing real-time seismic monitoring and verified earthquake reports.', 'The National Centre for Seismology (NCS) operates the National Seismological Network to detect earthquakes in real time, publish verified magnitude/epicenter bulletins, and guide earthquake hazard preparedness.', 'Verify authentic earthquake bulletins via https://seismo.gov.in.', 'National Centre for Seismology (NCS), Ministry of Earth Sciences', 19, 'https://seismo.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-16 10:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(27, 4, 'INCOIS – Tsunami & Coastal Ocean Early Warning Portal', 'Official Indian National Centre for Ocean Information Services portal for tsunami bulletins and high-wave warnings.', 'INCOIS operates the Indian Tsunami Early Warning Centre (ITEWC) and issues verified storm surge, high-wave, and marine safety forecasts for coastal districts including Maharashtra Konkan coast.', 'Check official coastal warnings on https://incois.gov.in.', 'INCOIS, Ministry of Earth Sciences', 19, 'https://incois.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-16 11:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(28, 4, 'Maharashtra Fire & Emergency Services Safety Portal', 'Official Directorate of Maharashtra Fire Services portal covering fire safety norms, readiness, and emergency response.', 'The Directorate of Maharashtra Fire Services coordinates urban and industrial fire preparedness, safety inspections, public fire prevention guidance, and emergency fire station readiness across Maharashtra.', 'Dial 101 or 112 during fire emergencies and consult https://mahafireservice.gov.in.', 'Directorate of Maharashtra Fire Services', 6, 'https://mahafireservice.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-16 12:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(29, 5, 'National Cyber Crime Financial Fraud Helpline (1930)', 'Official MHA toll-free helpline 1930 for immediate reporting of online banking, UPI, and financial cyber fraud.', 'Managed by the Ministry of Home Affairs (I4C), dialing 1930 immediately after an online financial scam helps law enforcement alert banks and payment intermediaries to freeze suspected fraudulent fund transfers.', 'Call 1930 immediately for cyber financial fraud and file details on https://cybercrime.gov.in.', 'Ministry of Home Affairs (I4C)', 19, 'https://cybercrime.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 1, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-17 09:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(30, 5, 'Women Helpline (181) & Childline Emergency Helpline (1098)', '24x7 toll-free statutory helplines 181 (Women) and 1098 (Children) supported by Women & Child Development.', 'Supported by the Ministry of Women and Child Development, Helpline 181 delivers 24-hour emergency support, police/medical referral, and crisis aid for women, while Childline 1098 offers free 24-hour rescue and protection for children in distress.', 'Dial 181 for women in distress or 1098 for children needing urgent care and protection.', 'Ministry of Women and Child Development', 19, 'https://wcd.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-17 10:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(31, 5, 'Tele-MANAS 24x7 National Mental Health Helpline (14416)', 'Free round-the-clock Government of India mental health support service accessible via 14416 or 1800-891-4416.', 'Tele Mental Health Assistance and Networking Across States (Tele-MANAS) is a MoHFW initiative providing confidential 24x7 tele-counselling, crisis support, and mental health referrals across regional languages including Marathi, Hindi, and English.', 'Call 14416 or 1800-891-4416 anytime, or visit https://telemanas.mohfw.gov.in.', 'Ministry of Health and Family Welfare (MoHFW)', 19, 'https://telemanas.mohfw.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-17 11:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(32, 5, 'Indian Railways 24x7 RailMadad Helpline (139)', 'Unified 24x7 Indian Railways passenger helpline (139) for medical aid, security alerts, and travel assistance.', 'Operated by the Ministry of Railways, Helpline 139 and the RailMadad web portal provide passengers with single-point 24x7 support for medical emergencies onboard, railway security, lost items, and travel grievances.', 'Dial 139 while traveling by train or submit assistance requests on https://railmadad.indianrailways.gov.in.', 'Ministry of Railways, Govt. of India', 19, 'https://railmadad.indianrailways.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-17 12:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(33, 6, 'DigiLocker Official Digital Document Wallet', 'Government of India cloud wallet to access authentic digital Aadhaar, PAN, Driving Licence, and academic certificates.', 'DigiLocker under Digital India issues legally valid electronic documents directly from official issuers including UIDAI, CBSE, state boards, and transport departments, enabling paperless citizen verification.', 'Sign in securely via https://www.digilocker.gov.in to fetch authentic digital certificates.', 'National e-Governance Division (NeGD), MeitY', 19, 'https://www.digilocker.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 1, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-18 09:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(34, 6, 'UMANG Unified Government e-Services Platform', 'Single Government of India digital portal integrating EPFO, ESIC, ration, utility, and state citizen services.', 'Unified Mobile Application for New-age Governance (UMANG) brings hundreds of central and state government public services—such as EPFO passbook, pension tracking, PAN services, and citizen utilities—into one verified gateway.', 'Use official UMANG services at https://www.umang.gov.in.', 'Ministry of Electronics & Information Technology (MeitY)', 19, 'https://www.umang.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-18 10:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(35, 6, 'Parivahan Sewa – Driving Licence & Vehicle Services', 'Ministry of Road Transport & Highways official portal for Sarathi Driving Licence and Vahan RC online services.', 'Parivahan Sewa provides standardized national transport citizen services including learner/driving licence applications, vehicle registration (RC) status, fitness certificates, e-Challan verification, and road tax payments.', 'Use only https://parivahan.gov.in for Sarathi, Vahan, and e-Challan services.', 'Ministry of Road Transport and Highways (MoRTH)', 19, 'https://parivahan.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-18 11:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35'),
(36, 6, 'UIDAI myAadhaar Official Resident Services Portal', 'Official UIDAI self-service portal to download e-Aadhaar, verify Aadhaar status, and lock biometrics.', 'Operated by the Unique Identification Authority of India (UIDAI), myAadhaar allows residents to download masked/regular e-Aadhaar, locate Aadhaar Seva Kendras, check update status, and manage Aadhaar biometric lock security.', 'Manage Aadhaar self-services strictly on https://myaadhaar.uidai.gov.in.', 'Unique Identification Authority of India (UIDAI)', 19, 'https://myaadhaar.uidai.gov.in', NULL, NULL, NULL, NULL, NULL, 'en', 0, 'VERIFIED', 'PUBLISHED', NULL, NULL, NULL, NULL, NULL, '2026-12-18 12:00:00', '2026-12-19 12:29:35', '2026-12-19 12:29:35', '2026-12-19 12:29:35');

-- --------------------------------------------------------

--
-- Table structure for table `government_information_audit_logs`
--

CREATE TABLE `government_information_audit_logs` (
  `audit_id` int(11) NOT NULL,
  `information_id` int(11) NOT NULL,
  `action_type` enum('CREATE_DRAFT','SUBMIT_FOR_VERIFICATION','VERIFY_SOURCE','APPROVE','PUBLISH','REJECT','ARCHIVE') NOT NULL,
  `actor_user_id` int(11) DEFAULT NULL,
  `remarks` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `government_information_translations`
--

CREATE TABLE `government_information_translations` (
  `translation_id` int(11) NOT NULL,
  `information_id` int(11) NOT NULL,
  `language_code` varchar(10) NOT NULL,
  `translated_title` varchar(255) NOT NULL,
  `translated_short_description` text NOT NULL,
  `translated_full_description` longtext NOT NULL,
  `translated_instructions` text DEFAULT NULL,
  `translated_department_name` varchar(180) DEFAULT NULL,
  `verification_status` enum('PENDING','VERIFIED') NOT NULL DEFAULT 'PENDING',
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `government_information_translations`
--

INSERT INTO `government_information_translations` (`translation_id`, `information_id`, `language_code`, `translated_title`, `translated_short_description`, `translated_full_description`, `translated_instructions`, `translated_department_name`, `verification_status`, `updated_at`) VALUES
(1, 1, 'mr', 'आपले सरकार महाडीबीटी अधिकृत योजना पोर्टल', 'शिष्यवृत्ती, शेतकरी कल्याण व नागरिक लाभांसाठी महाराष्ट्र शासनाचे अधिकृत डीबीटी पोर्टल.', 'Aaple Sarkar MahaDBT is the official Direct Benefit Transfer platform operated by the Government of Maharashtra enabling eligible citizens, students, and farmers to check scheme eligibility, apply online, track status, and receive transparent Aadhaar-seeded benefits.', 'Verify eligibility criteria and required documents exclusively on https://mahadbt.maharashtra.gov.in.', 'Department of Information Technology, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(2, 2, 'mr', 'भारत राष्ट्रीय पोर्टल – शासकीय योजना आणि नागरिक मार्गदर्शिका', 'केंद्र आणि राज्य शासनाच्या योजना व नागरिक सेवांसाठी अधिकृत एक खिडकी पोर्टल.', 'Operated by the National Informatics Centre (NIC), india.gov.in serves as the National Portal of India offering authenticated access to government welfare schemes, forms, ministries, and official citizen services across India.', 'Always confirm central scheme notifications on https://india.gov.in.', 'National Informatics Centre (NIC), Govt. of India', 'VERIFIED', '2026-12-19 12:09:26'),
(3, 3, 'mr', 'भारतीय हवामान विभाग (IMD) अधिकृत हवामान अंदाज व जिल्हा इशारे', 'मान्सून अंदाज, मुसळधार पाऊस आणि जिल्हास्तरीय हवामान इशाऱ्यांचे अधिकृत IMD पोर्टल.', 'The India Meteorological Department (IMD) under the Ministry of Earth Sciences publishes official weather forecasts, regional meteorological bulletins, cyclone tracks, and color-coded district weather warnings.', 'Check official district warnings directly at https://mausam.imd.gov.in.', 'India Meteorological Department (IMD)', 'VERIFIED', '2026-12-19 12:09:26'),
(4, 4, 'mr', 'केंद्रीय जल आयोग (CWC) अधिकृत पूर पूर्वसूचना पोर्टल', 'प्रमुख नदी खोऱ्यांतील पाणी पातळी आणि अधिकृत पूर पूर्वसूचना बुलेटिन पोर्टल.', 'The Central Water Commission (CWC) operates flood forecasting stations across major river basins including Krishna, Godavari, and Tapi, publishing official danger-level monitoring bulletins at https://ffs.cwc.gov.in/.', 'Monitor official river water levels on https://ffs.cwc.gov.in/.', 'Central Water Commission (CWC)', 'VERIFIED', '2026-12-19 12:09:26'),
(5, 5, 'mr', 'महाराष्ट्र शासन निर्णय (GR) अधिकृत संग्रह पोर्टल', 'महाराष्ट्र शासनाचे अधिकृत शासन निर्णय (GR), आदेश आणि परिपत्रकांचा संग्रह.', 'gr.maharashtra.gov.in is the official repository maintained by the Government of Maharashtra where citizens can view and download authentic Government Resolutions (GRs), gazette notices, and administrative orders.', 'Verify authentic GR numbers and dates via https://gr.maharashtra.gov.in.', 'General Administration Department, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(6, 6, 'mr', 'महाराष्ट्र शासन अधिकृत राज्य पोर्टल', 'महाराष्ट्र शासनाचे सर्व विभाग, जिल्हा कार्यालये आणि अधिकृत परिपत्रकांचे पोर्टल.', 'The official portal of the Government of Maharashtra (maharashtra.gov.in) provides verified links to all state ministries, district collectorates, public advisories, and statutory notices.', 'Visit https://www.maharashtra.gov.in for verified state circulars.', 'Government of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(7, 7, 'mr', 'NDMA सचेत राष्ट्रीय आपत्ती इशारा व सज्जता पोर्टल', 'CAP आधारित आपत्ती पूर्वसूचना व NDMA चे अधिकृत आपत्ती सुरक्षा व्हिडिओ चॅनेल.', 'SACHET is operated by the National Disaster Management Authority (NDMA) in coordination with IMD, CWC, FSI, and Maharashtra SDMA to publish real-time multi-hazard warnings and official Aapda Ka Samna safety awareness videos.', 'Follow official preparedness Dos and Donts via https://sachet.ndma.gov.in and official NDMA India channel.', 'National Disaster Management Authority (NDMA)', 'VERIFIED', '2026-12-19 12:09:26'),
(8, 8, 'mr', 'महाराष्ट्र राज्य आपत्ती व्यवस्थापन प्राधिकरण (MSDMA)', 'राज्य आपत्ती व्यवस्थापन, राज्य नियंत्रण कक्ष (1070) आणि जिल्हा नियंत्रण कक्ष (1077) माहिती.', 'The Maharashtra State Disaster Management Authority coordinates state disaster mitigation, relief management, and preparedness instructions through the State Emergency Operations Centre (SEOC: 1070) and District EOCs (1077).', 'Refer to https://sdma.maharashtra.gov.in for official Maharashtra disaster relief resources.', 'Maharashtra State Disaster Management Authority (MSDMA)', 'VERIFIED', '2026-12-19 12:09:26'),
(9, 9, 'mr', 'राष्ट्रीय व महाराष्ट्र आपत्कालीन हेल्पलाइन (112, 100, 101, 1070, 1077, 1078)', 'पोलीस, अग्निशमन आणि आपत्ती मदतीसाठी महाराष्ट्र व भारतातील अधिकृत हेल्पलाइन क्रमांक.', 'Official emergency helpline numbers verified via NDMA and MSDMA: 112 (National Unified Emergency ERSS), 100 (Maharashtra Police), 101 (Maharashtra Fire Services), 1070 (State Disaster Control Room SEOC), 1077 (District Disaster Control Room DEOC), and 1078 (NDMA Disaster Helpline).', 'Dial 112 in immediate life-threatening emergencies.', 'NDMA / Maharashtra SDMA / Maharashtra Police', 'VERIFIED', '2026-12-19 12:09:26'),
(10, 10, 'mr', 'NHAI २४x७ राष्ट्रीय महामार्ग हेल्पलाइन (1033)', 'राष्ट्रीय महामार्गांवरील अपघात व तातडीच्या मदतीसाठी २४x७ टोल-फ्री हेल्पलाइन क्रमांक (1033).', 'The National Highways Authority of India (NHAI) operates the 24x7 toll-free helpline number 1033 to assist motorists with highway accidents, emergency medical dispatch, crane support, and highway blockage reporting.', 'Call 1033 for emergencies on National Highways or check https://nhai.gov.in.', 'National Highways Authority of India (NHAI)', 'VERIFIED', '2026-12-19 12:09:26'),
(11, 11, 'mr', 'आपले सरकार लोकसेवा हक्क ऑनलाइन सेवा पोर्टल', 'उत्पन्न, रहिवासी, जात प्रमाणपत्रे व अधिसूचित नागरी सेवांसाठी ऑनलाइन अर्ज पोर्टल.', 'Under the Maharashtra Right to Public Services Act, citizens can apply online for notified certificates and public utility services through the Aaple Sarkar portal and track time-bound processing.', 'Access citizen services securely at https://aaplesarkar.mahaonline.gov.in.', 'Maharashtra State Commission for Right to Services', 'VERIFIED', '2026-12-19 12:09:26'),
(12, 12, 'mr', 'महाभूमी अधिकृत सातबारा (७/१२) व ८अ भूमि अभिलेख पोर्टल', 'डिजिटल ७/१२ उतारा, ८अ उतारा आणि भू-नकाशांसाठी महसूल विभागाचे अधिकृत पोर्टल.', 'Mahabhumi is operated by the Department of Revenue and Registration, Government of Maharashtra, offering digital access to Satbara Utara (7/12), 8A extracts, and MahaBhunaksha land maps.', 'View land records exclusively on https://mahabhumi.gov.in.', 'Department of Revenue, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(16, 1, 'hi', 'आपले सरकार महाडीबीटी आधिकारिक योजना पोर्टल', 'छात्रवृत्ति, किसान कल्याण और नागरिक लाभ के लिए महाराष्ट्र सरकार का आधिकारिक डीबीटी पोर्टल।', 'Aaple Sarkar MahaDBT is the official Direct Benefit Transfer platform operated by the Government of Maharashtra enabling eligible citizens, students, and farmers to check scheme eligibility, apply online, track status, and receive transparent Aadhaar-seeded benefits.', 'Verify eligibility criteria and required documents exclusively on https://mahadbt.maharashtra.gov.in.', 'Department of Information Technology, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(17, 2, 'hi', 'भारत का राष्ट्रीय पोर्टल – सरकारी योजनाएं और नागरिक सेवाएं', 'केंद्र और राज्य सरकार की योजनाओं व नागरिक सेवाओं के लिए आधिकारिक सिंगल-विंडो पोर्टल।', 'Operated by the National Informatics Centre (NIC), india.gov.in serves as the National Portal of India offering authenticated access to government welfare schemes, forms, ministries, and official citizen services across India.', 'Always confirm central scheme notifications on https://india.gov.in.', 'National Informatics Centre (NIC), Govt. of India', 'VERIFIED', '2026-12-19 12:09:26'),
(18, 3, 'hi', 'भारतीय मौसम विज्ञान विभाग (IMD) आधिकारिक मौसम और चेतावनी पोर्टल', 'मानसून पूर्वानुमान, भारी वर्षा अलर्ट और जिला मौसम चेतावनियों के लिए आधिकारिक IMD पोर्टल।', 'The India Meteorological Department (IMD) under the Ministry of Earth Sciences publishes official weather forecasts, regional meteorological bulletins, cyclone tracks, and color-coded district weather warnings.', 'Check official district warnings directly at https://mausam.imd.gov.in.', 'India Meteorological Department (IMD)', 'VERIFIED', '2026-12-19 12:09:26'),
(19, 4, 'hi', 'केंद्रीय जल आयोग (CWC) आधिकारिक बाढ़ पूर्वानुमान पोर्टल', 'प्रमुख नदी बेसिनों के जल स्तर और आधिकारिक बाढ़ पूर्वानुमान बुलेटिन पोर्टल।', 'The Central Water Commission (CWC) operates flood forecasting stations across major river basins including Krishna, Godavari, and Tapi, publishing official danger-level monitoring bulletins at https://ffs.cwc.gov.in/.', 'Monitor official river water levels on https://ffs.cwc.gov.in/.', 'Central Water Commission (CWC)', 'VERIFIED', '2026-12-19 12:09:26'),
(20, 5, 'hi', 'महाराष्ट्र सरकारी प्रस्ताव (GR) आधिकारिक संग्रह पोर्टल', 'महाराष्ट्र सरकार के आधिकारिक सरकारी प्रस्ताव (GR), आदेश और परिपत्रों का संग्रह।', 'gr.maharashtra.gov.in is the official repository maintained by the Government of Maharashtra where citizens can view and download authentic Government Resolutions (GRs), gazette notices, and administrative orders.', 'Verify authentic GR numbers and dates via https://gr.maharashtra.gov.in.', 'General Administration Department, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(21, 6, 'hi', 'महाराष्ट्र सरकार का आधिकारिक राज्य पोर्टल', 'महाराष्ट्र सरकार के सभी विभागों, जिला कार्यालयों और आधिकारिक परिपत्रों का प्रमुख पोर्टल।', 'The official portal of the Government of Maharashtra (maharashtra.gov.in) provides verified links to all state ministries, district collectorates, public advisories, and statutory notices.', 'Visit https://www.maharashtra.gov.in for verified state circulars.', 'Government of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(22, 7, 'hi', 'NDMA सचेत राष्ट्रीय आपदा चेतावनी एवं तैयारी पोर्टल', 'CAP आधारित आपदा चेतावनी पोर्टल और NDMA का आधिकारिक आपदा सुरक्षा वीडियो चैनल।', 'SACHET is operated by the National Disaster Management Authority (NDMA) in coordination with IMD, CWC, FSI, and Maharashtra SDMA to publish real-time multi-hazard warnings and official Aapda Ka Samna safety awareness videos.', 'Follow official preparedness Dos and Donts via https://sachet.ndma.gov.in and official NDMA India channel.', 'National Disaster Management Authority (NDMA)', 'VERIFIED', '2026-12-19 12:09:26'),
(23, 8, 'hi', 'महाराष्ट्र राज्य आपदा प्रबंधन प्राधिकरण (MSDMA)', 'राज्य आपदा प्रबंधन, राज्य नियंत्रण कक्ष (1070) और जिला नियंत्रण कक्ष (1077) जानकारी।', 'The Maharashtra State Disaster Management Authority coordinates state disaster mitigation, relief management, and preparedness instructions through the State Emergency Operations Centre (SEOC: 1070) and District EOCs (1077).', 'Refer to https://sdma.maharashtra.gov.in for official Maharashtra disaster relief resources.', 'Maharashtra State Disaster Management Authority (MSDMA)', 'VERIFIED', '2026-12-19 12:09:26'),
(24, 9, 'hi', 'राष्ट्रीय एवं महाराष्ट्र आपातकालीन हेल्पलाइन (112, 100, 101, 1070, 1077, 1078)', 'पुलिस, अग्निशमन और आपदा सहायता के लिए भारत एवं महाराष्ट्र के सत्यापित हेल्पलाइन नंबर।', 'Official emergency helpline numbers verified via NDMA and MSDMA: 112 (National Unified Emergency ERSS), 100 (Maharashtra Police), 101 (Maharashtra Fire Services), 1070 (State Disaster Control Room SEOC), 1077 (District Disaster Control Room DEOC), and 1078 (NDMA Disaster Helpline).', 'Dial 112 in immediate life-threatening emergencies.', 'NDMA / Maharashtra SDMA / Maharashtra Police', 'VERIFIED', '2026-12-19 12:09:26'),
(25, 10, 'hi', 'NHAI 24x7 राष्ट्रीय राजमार्ग हेल्पलाइन (1033)', 'राष्ट्रीय राजमार्गों पर दुर्घटना एवं आपात सहायता के लिए 24x7 टोल-फ्री हेल्पलाइन (1033)।', 'The National Highways Authority of India (NHAI) operates the 24x7 toll-free helpline number 1033 to assist motorists with highway accidents, emergency medical dispatch, crane support, and highway blockage reporting.', 'Call 1033 for emergencies on National Highways or check https://nhai.gov.in.', 'National Highways Authority of India (NHAI)', 'VERIFIED', '2026-12-19 12:09:26'),
(26, 11, 'hi', 'आपले सरकार लोक सेवा अधिकार ऑनलाइन पोर्टल', 'आय, निवास, जाति प्रमाणपत्र और अधिसूचित नागरिक सेवाओं के लिए ऑनलाइन आवेदन पोर्टल।', 'Under the Maharashtra Right to Public Services Act, citizens can apply online for notified certificates and public utility services through the Aaple Sarkar portal and track time-bound processing.', 'Access citizen services securely at https://aaplesarkar.mahaonline.gov.in.', 'Maharashtra State Commission for Right to Services', 'VERIFIED', '2026-12-19 12:09:26'),
(27, 12, 'hi', 'महाभूमि आधिकारिक भूमि अभिलेख (7/12 एवं 8A) पोर्टल', 'डिजिटल 7/12 और 8A भूमि अभिलेख देखने के लिए राजस्व विभाग का आधिकारिक पोर्टल।', 'Mahabhumi is operated by the Department of Revenue and Registration, Government of Maharashtra, offering digital access to Satbara Utara (7/12), 8A extracts, and MahaBhunaksha land maps.', 'View land records exclusively on https://mahabhumi.gov.in.', 'Department of Revenue, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:09:26'),
(31, 13, 'mr', 'मायस्कीम (myScheme) – राष्ट्रीय कल्याणकारी योजना शोध पोर्टल', 'पात्रतेनुसार केंद्र आणि राज्य शासनाच्या कल्याणकारी योजना शोधण्याचे अधिकृत पोर्टल.', 'Operated by the National e-Governance Division (NeGD), MeitY, myScheme enables citizens to search across central and state government welfare programs in agriculture, education, health, housing, and social welfare based on personal eligibility criteria.', 'Check eligibility criteria and navigate only to verified scheme application links at https://www.myscheme.gov.in.', 'National e-Governance Division (NeGD), MeitY', 'VERIFIED', '2026-12-19 12:29:35'),
(32, 14, 'mr', 'पीएम-किसान – प्रधानमंत्री किसान सन्मान निधी अधिकृत पोर्टल', 'पात्र शेतकरी कुटुंबांसाठी पीएम-किसान निधी, ई-केवायसी व हप्ता स्थिती पोर्टल.', 'Under Pradhan Mantri Kisan Samman Nidhi (PM-KISAN), eligible landholding farmer families receive direct financial support of Rs. 6,000 per year in three installments. The official portal provides farmer self-registration, Aadhaar e-KYC, and beneficiary payment tracking.', 'Complete Aadhaar-based e-KYC and track beneficiary status exclusively on https://pmkisan.gov.in.', 'Ministry of Agriculture and Farmers Welfare, Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(33, 15, 'mr', 'आयुष्मान भारत – प्रधानमंत्री जन आरोग्य योजना (AB-PMJAY)', 'पात्र कुटुंबांना प्रति वर्ष ५ लाख रुपयांपर्यंत कॅशलेस आरोग्य विमा योजना पोर्टल.', 'Administered by the National Health Authority (NHA), Ayushman Bharat PM-JAY provides cashless secondary and tertiary hospitalization cover up to Rs. 5 lakh per family per year across public and empaneled private hospitals.', 'Verify family eligibility and find empaneled hospitals only via https://pmjay.gov.in.', 'National Health Authority (NHA), Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(34, 16, 'mr', 'राष्ट्रीय शिष्यवृत्ती पोर्टल (NSP) – विद्यार्थी शिष्यवृत्ती सेवा', 'विद्यार्थ्यांसाठी केंद्रीय, राज्य व यूजीसी शिष्यवृत्ती अर्ज व ट्रॅकिंग पोर्टल.', 'Managed by MeitY and the Department of Higher Education, the National Scholarship Portal streamlines student One Time Registration (OTR), online scholarship submission, institutional verification, and Direct Benefit Transfer tracking.', 'Submit scholarship applications and verify OTR details at https://scholarships.gov.in.', 'Ministry of Electronics & IT / Dept. of Higher Education', 'VERIFIED', '2026-12-19 12:29:35'),
(35, 17, 'mr', 'प्रेस इन्फॉर्मेशन ब्युरो (PIB) – अधिकृत केंद्र शासकीय घोषणा', 'केंद्रीय मंत्रिमंडळ निर्णय, धोरणे आणि भारत सरकारच्या अधिकृत प्रसिद्धीपत्रकांचे पोर्टल.', 'The Press Information Bureau (PIB) is the nodal central agency disseminating authentic official press releases, Cabinet announcements, departmental clarifications, and fact-checked policy updates from Ministries of the Government of India.', 'Verify central government press announcements directly on https://pib.gov.in.', 'Press Information Bureau (PIB), Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(36, 18, 'mr', 'DGIPR महाराष्ट्र – अधिकृत राज्य शासकीय माहिती व प्रसिद्धी', 'महाराष्ट्र राज्य मंत्रिमंडळ निर्णय आणि अधिकृत जिल्हा प्रसिद्धी माहिती पोर्टल.', 'Operated by the Directorate General of Information and Public Relations (DGIPR), Government of Maharashtra, this portal publishes official state cabinet decisions, public welfare announcements, and verified district press notes.', 'Read verified Maharashtra State announcements at https://dgipr.maharashtra.gov.in.', 'Directorate General of Information and Public Relations, Maharashtra', 'VERIFIED', '2026-12-19 12:29:35'),
(37, 19, 'mr', 'मायगव्ह इंडिया (MyGov) – अधिकृत नागरिक उपक्रम व घोषणा', 'भारत सरकारचे राष्ट्रीय उपक्रम, जनसहभाग आणि सार्वजनिक घोषणांचे अधिकृत पोर्टल.', 'MyGov India provides citizens direct access to official public consultations, national awareness drives, policy announcements, and verified government initiatives across union ministries.', 'Participate in official consultations and campaigns via https://mygov.in.', 'MyGov India, Ministry of Electronics & IT', 'VERIFIED', '2026-12-19 12:29:35'),
(38, 20, 'mr', 'केंद्रीय आरोग्य व कुटुंब कल्याण मंत्रालय – अधिकृत आरोग्य सूचना', 'हंगामी आजार, लसीकरण आणि सार्वजनिक आरोग्य मार्गदर्शक सूचनांचे केंद्रीय पोर्टल.', 'The Ministry of Health and Family Welfare publishes official public health advisories, vaccination updates, monsoon and heatwave health preparedness guidelines, and National Health Mission updates.', 'Follow verified public health advisories on https://www.mohfw.gov.in.', 'Ministry of Health and Family Welfare, Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(39, 21, 'mr', 'CERT-In अधिकृत सायबर सुरक्षा इशारे व तांत्रिक सूचना', 'ऑनलाइन फसवणूक, मालवेअर आणि डिजिटल सुरक्षेबाबत अधिकृत CERT-In इशारे.', 'CERT-In under MeitY issues official vulnerability notes, phishing warnings, malware alerts, and safe digital banking guidance to protect Indian citizens and organizations from cyber threats.', 'Review authentic cybersecurity bulletins at https://www.cert-in.org.in.', 'Indian Computer Emergency Response Team (CERT-In)', 'VERIFIED', '2026-12-19 12:29:35'),
(40, 22, 'mr', 'संचार साथी – हरवलेला मोबाईल व दूरसंचार फसवणूक तक्रार पोर्टल', 'हरवलेला मोबाईल ब्लॉक करणे, सिम तपासणी व संशयित कॉल तक्रारीसाठी DoT पोर्टल.', 'Developed by the Department of Telecommunications (DoT), Sanchar Saathi empowers mobile subscribers to block/trace lost or stolen handsets via CEIR, verify mobile numbers issued in their name (TAFCOP), and report fraudulent calls or SMS.', 'Report lost phones or unauthorized SIMs strictly via https://sancharsaathi.gov.in.', 'Department of Telecommunications (DoT), Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(41, 23, 'mr', 'महाराष्ट्र पोलीस अधिकृत पोर्टल व सार्वजनिक सुरक्षा सूचना', 'महाराष्ट्र पोलिसांचे अधिकृत परिपत्रके, नागरिक सुरक्षा सूचना आणि संपर्क माहिती.', 'The official Maharashtra Police portal provides verified law-and-order circulars, cyber awareness tips, citizen portal links, and statewide police unit contact directories.', 'Access official Maharashtra Police notices at https://www.mahapolice.gov.in.', 'Maharashtra Police, Home Department, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:29:35'),
(42, 24, 'mr', 'राष्ट्रीय सायबर गुन्हे तक्रार नोंदणी पोर्टल (I4C)', 'ऑनलाइन आर्थिक फसवणूक व सायबर गुन्ह्यांची तक्रार नोंदवण्याचे गृह मंत्रालयाचे पोर्टल.', 'Operated by the Indian Cyber Crime Coordination Centre (I4C), cybercrime.gov.in enables citizens across India to file online complaints regarding financial fraud, social media harassment, identity theft, and cyber incidents.', 'Lodge verified cybercrime complaints only on https://cybercrime.gov.in.', 'Indian Cyber Crime Coordination Centre (I4C), MHA', 'VERIFIED', '2026-12-19 12:29:35'),
(43, 25, 'mr', 'राष्ट्रीय आपत्ती प्रतिसाद दल (NDRF) मदत व बचाव कार्य माहिती', 'पूर, चक्रीवादळ व भूकंप आपत्तींमध्ये शोध आणि बचाव कार्याबाबत NDRF अधिकृत माहिती.', 'The National Disaster Response Force (NDRF) under the Ministry of Home Affairs conducts specialized search, rescue, and disaster relief operations across floods, cyclones, earthquakes, and structural collapses throughout India.', 'Refer to official NDRF readiness resources at https://www.ndrf.gov.in.', 'National Disaster Response Force (NDRF), MHA', 'VERIFIED', '2026-12-19 12:29:35'),
(44, 26, 'mr', 'राष्ट्रीय भूकंप विज्ञान केंद्र (NCS) अधिकृत भूकंप बुलेटिन', 'भारतातील भूकंप नोंदी, तीव्रता आणि अधिकृत भूकंप चेतावणी बुलेटिन पोर्टल.', 'The National Centre for Seismology (NCS) operates the National Seismological Network to detect earthquakes in real time, publish verified magnitude/epicenter bulletins, and guide earthquake hazard preparedness.', 'Verify authentic earthquake bulletins via https://seismo.gov.in.', 'National Centre for Seismology (NCS), Ministry of Earth Sciences', 'VERIFIED', '2026-12-19 12:29:35'),
(45, 27, 'mr', 'INCOIS – त्सुनामी व किनारपट्टी महासागर पूर्वसूचना पोर्टल', 'कोकण किनारपट्टीसह भारतासाठी त्सुनामी व उंच लाटांच्या अधिकृत पूर्वसूचना.', 'INCOIS operates the Indian Tsunami Early Warning Centre (ITEWC) and issues verified storm surge, high-wave, and marine safety forecasts for coastal districts including Maharashtra Konkan coast.', 'Check official coastal warnings on https://incois.gov.in.', 'INCOIS, Ministry of Earth Sciences', 'VERIFIED', '2026-12-19 12:29:35'),
(46, 28, 'mr', 'महाराष्ट्र अग्निशमन व आणीबाणी सेवा – अधिकृत सुरक्षा पोर्टल', 'महाराष्ट्रातील अग्निशमन सुरक्षा नियम, सज्जता आणि आणीबाणी मदतीचे अधिकृत पोर्टल.', 'The Directorate of Maharashtra Fire Services coordinates urban and industrial fire preparedness, safety inspections, public fire prevention guidance, and emergency fire station readiness across Maharashtra.', 'Dial 101 or 112 during fire emergencies and consult https://mahafireservice.gov.in.', 'Directorate of Maharashtra Fire Services', 'VERIFIED', '2026-12-19 12:29:35'),
(47, 29, 'mr', 'राष्ट्रीय सायबर आर्थिक फसवणूक हेल्पलाइन क्रमांक (1930)', 'ऑनलाइन बँकिंग किंवा UPI फसवणूक झाल्यास तातडीने तक्रारीसाठी हेल्पलाइन (1930).', 'Managed by the Ministry of Home Affairs (I4C), dialing 1930 immediately after an online financial scam helps law enforcement alert banks and payment intermediaries to freeze suspected fraudulent fund transfers.', 'Call 1930 immediately for cyber financial fraud and file details on https://cybercrime.gov.in.', 'Ministry of Home Affairs (I4C)', 'VERIFIED', '2026-12-19 12:29:35'),
(48, 30, 'mr', 'महिला हेल्पलाइन (181) व चाइल्डलाइन आपत्कालीन मदत (1098)', 'संकटातील महिलांसाठी २४x७ मदत (181) आणि बालकांच्या संरक्षणासाठी चाइल्डलाइन (1098).', 'Supported by the Ministry of Women and Child Development, Helpline 181 delivers 24-hour emergency support, police/medical referral, and crisis aid for women, while Childline 1098 offers free 24-hour rescue and protection for children in distress.', 'Dial 181 for women in distress or 1098 for children needing urgent care and protection.', 'Ministry of Women and Child Development', 'VERIFIED', '2026-12-19 12:29:35'),
(49, 31, 'mr', 'टेली-मानस २४x७ राष्ट्रीय मानसिक आरोग्य हेल्पलाइन (14416)', 'मराठी, हिंदी व इंग्रजीमध्ये मोफत २४x७ मानसिक आरोग्य समुपदेशन हेल्पलाइन (14416).', 'Tele Mental Health Assistance and Networking Across States (Tele-MANAS) is a MoHFW initiative providing confidential 24x7 tele-counselling, crisis support, and mental health referrals across regional languages including Marathi, Hindi, and English.', 'Call 14416 or 1800-891-4416 anytime, or visit https://telemanas.mohfw.gov.in.', 'Ministry of Health and Family Welfare (MoHFW)', 'VERIFIED', '2026-12-19 12:29:35'),
(50, 32, 'mr', 'भारतीय रेल्वे २४x७ रेलमदद प्रवासी हेल्पलाइन (139)', 'रेल्वे प्रवासादरम्यान वैद्यकीय, सुरक्षा आणि तक्रार निवारणासाठी हेल्पलाइन (139).', 'Operated by the Ministry of Railways, Helpline 139 and the RailMadad web portal provide passengers with single-point 24x7 support for medical emergencies onboard, railway security, lost items, and travel grievances.', 'Dial 139 while traveling by train or submit assistance requests on https://railmadad.indianrailways.gov.in.', 'Ministry of Railways, Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(51, 33, 'mr', 'डिजिलॉकर (DigiLocker) – अधिकृत डिजिटल कागदपत्र पोर्टल', 'आधार, पॅन, ड्रायव्हिंग लायसन्स व शैक्षणिक प्रमाणपत्रे सुरक्षित ठेवण्याचे अधिकृत डिजिटल लॉकर.', 'DigiLocker under Digital India issues legally valid electronic documents directly from official issuers including UIDAI, CBSE, state boards, and transport departments, enabling paperless citizen verification.', 'Sign in securely via https://www.digilocker.gov.in to fetch authentic digital certificates.', 'National e-Governance Division (NeGD), MeitY', 'VERIFIED', '2026-12-19 12:29:35'),
(52, 34, 'mr', 'उमंग (UMANG) – एकात्मिक सरकारी ई-सेवा प्लॅटफॉर्म', 'EPFO, रेशन, पेन्शन आणि विविध सरकारी ई-सेवा एकाच ठिकाणी उपलब्ध करून देणारे पोर्टल.', 'Unified Mobile Application for New-age Governance (UMANG) brings hundreds of central and state government public services—such as EPFO passbook, pension tracking, PAN services, and citizen utilities—into one verified gateway.', 'Use official UMANG services at https://www.umang.gov.in.', 'Ministry of Electronics & Information Technology (MeitY)', 'VERIFIED', '2026-12-19 12:29:35'),
(53, 35, 'mr', 'परिवहन सेवा – ड्रायव्हिंग लायसन्स व वाहन नोंदणी पोर्टल', 'ड्रायव्हिंग लायसन्स (सारथी), वाहन नोंदणी (वाहन) व ई-चलान सेवांचे अधिकृत पोर्टल.', 'Parivahan Sewa provides standardized national transport citizen services including learner/driving licence applications, vehicle registration (RC) status, fitness certificates, e-Challan verification, and road tax payments.', 'Use only https://parivahan.gov.in for Sarathi, Vahan, and e-Challan services.', 'Ministry of Road Transport and Highways (MoRTH)', 'VERIFIED', '2026-12-19 12:29:35'),
(54, 36, 'mr', 'UIDAI मायआधार (myAadhaar) अधिकृत नागरिक सेवा पोर्टल', 'ई-आधार डाउनलोड, अपडेट स्थिती आणि बायोमेट्रिक लॉक सुविधेसाठी अधिकृत पोर्टल.', 'Operated by the Unique Identification Authority of India (UIDAI), myAadhaar allows residents to download masked/regular e-Aadhaar, locate Aadhaar Seva Kendras, check update status, and manage Aadhaar biometric lock security.', 'Manage Aadhaar self-services strictly on https://myaadhaar.uidai.gov.in.', 'Unique Identification Authority of India (UIDAI)', 'VERIFIED', '2026-12-19 12:29:35'),
(62, 13, 'hi', 'मायस्कीम (myScheme) – राष्ट्रीय कल्याणकारी योजना पोर्टल', 'पात्रता के अनुसार केंद्र और राज्य सरकार की कल्याणकारी योजनाएं खोजने का आधिकारिक पोर्टल।', 'Operated by the National e-Governance Division (NeGD), MeitY, myScheme enables citizens to search across central and state government welfare programs in agriculture, education, health, housing, and social welfare based on personal eligibility criteria.', 'Check eligibility criteria and navigate only to verified scheme application links at https://www.myscheme.gov.in.', 'National e-Governance Division (NeGD), MeitY', 'VERIFIED', '2026-12-19 12:29:35'),
(63, 14, 'hi', 'पीएम-किसान – प्रधानमंत्री किसान सम्मान निधि पोर्टल', 'पात्र किसान परिवारों के लिए पीएम-किसान सम्मान निधि, ई-केवाईसी और भुगतान स्थिति पोर्टल।', 'Under Pradhan Mantri Kisan Samman Nidhi (PM-KISAN), eligible landholding farmer families receive direct financial support of Rs. 6,000 per year in three installments. The official portal provides farmer self-registration, Aadhaar e-KYC, and beneficiary payment tracking.', 'Complete Aadhaar-based e-KYC and track beneficiary status exclusively on https://pmkisan.gov.in.', 'Ministry of Agriculture and Farmers Welfare, Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(64, 15, 'hi', 'आयुष्मान भारत – प्रधानमंत्री जन आरोग्य योजना (AB-PMJAY)', 'पात्र परिवारों को प्रति वर्ष 5 लाख रुपये तक कैशलेस स्वास्थ्य बीमा प्रदान करने वाला पोर्टल।', 'Administered by the National Health Authority (NHA), Ayushman Bharat PM-JAY provides cashless secondary and tertiary hospitalization cover up to Rs. 5 lakh per family per year across public and empaneled private hospitals.', 'Verify family eligibility and find empaneled hospitals only via https://pmjay.gov.in.', 'National Health Authority (NHA), Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(65, 16, 'hi', 'राष्ट्रीय छात्रवृत्ति पोर्टल (NSP) – छात्रवृत्ति सेवाएं', 'छात्रों के लिए केंद्रीय, राज्य और यूजीसी छात्रवृत्ति आवेदन व ट्रैकिंग पोर्टल।', 'Managed by MeitY and the Department of Higher Education, the National Scholarship Portal streamlines student One Time Registration (OTR), online scholarship submission, institutional verification, and Direct Benefit Transfer tracking.', 'Submit scholarship applications and verify OTR details at https://scholarships.gov.in.', 'Ministry of Electronics & IT / Dept. of Higher Education', 'VERIFIED', '2026-12-19 12:29:35'),
(66, 17, 'hi', 'पत्र सूचना कार्यालय (PIB) – आधिकारिक सरकारी विज्ञप्तियां', 'केंद्रीय मंत्रिमंडल के निर्णय, नीतियों और भारत सरकार की आधिकारिक विज्ञप्तियों का पोर्टल।', 'The Press Information Bureau (PIB) is the nodal central agency disseminating authentic official press releases, Cabinet announcements, departmental clarifications, and fact-checked policy updates from Ministries of the Government of India.', 'Verify central government press announcements directly on https://pib.gov.in.', 'Press Information Bureau (PIB), Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(67, 18, 'hi', 'DGIPR महाराष्ट्र – आधिकारिक राज्य सूचना एवं विज्ञप्तियां', 'महाराष्ट्र मंत्रिमंडल के निर्णयों और राज्य सरकार की आधिकारिक सूचनाओं का पोर्टल।', 'Operated by the Directorate General of Information and Public Relations (DGIPR), Government of Maharashtra, this portal publishes official state cabinet decisions, public welfare announcements, and verified district press notes.', 'Read verified Maharashtra State announcements at https://dgipr.maharashtra.gov.in.', 'Directorate General of Information and Public Relations, Maharashtra', 'VERIFIED', '2026-12-19 12:29:35'),
(68, 19, 'hi', 'मायगव इंडिया (MyGov) – आधिकारिक नागरिक अपडेट एवं अभियान', 'भारत सरकार के राष्ट्रीय अभियानों, परामर्श और जन-भागीदारी का आधिकारिक प्लेटफॉर्म।', 'MyGov India provides citizens direct access to official public consultations, national awareness drives, policy announcements, and verified government initiatives across union ministries.', 'Participate in official consultations and campaigns via https://mygov.in.', 'MyGov India, Ministry of Electronics & IT', 'VERIFIED', '2026-12-19 12:29:35'),
(69, 20, 'hi', 'स्वास्थ्य एवं परिवार कल्याण मंत्रालय – आधिकारिक सलाह', 'मौसमी स्वास्थ्य सलाह, टीकाकरण और राष्ट्रीय स्वास्थ्य मिशन अपडेट का आधिकारिक पोर्टल।', 'The Ministry of Health and Family Welfare publishes official public health advisories, vaccination updates, monsoon and heatwave health preparedness guidelines, and National Health Mission updates.', 'Follow verified public health advisories on https://www.mohfw.gov.in.', 'Ministry of Health and Family Welfare, Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(70, 21, 'hi', 'CERT-In आधिकारिक साइबर सुरक्षा सलाह एवं अलर्ट', 'डिजिटल सुरक्षा, फ़िशिंग और साइबर खतरों से बचाव हेतु आधिकारिक CERT-In बुलेटिन।', 'CERT-In under MeitY issues official vulnerability notes, phishing warnings, malware alerts, and safe digital banking guidance to protect Indian citizens and organizations from cyber threats.', 'Review authentic cybersecurity bulletins at https://www.cert-in.org.in.', 'Indian Computer Emergency Response Team (CERT-In)', 'VERIFIED', '2026-12-19 12:29:35'),
(71, 22, 'hi', 'संचार साथी – गुम मोबाइल एवं दूरसंचार धोखाधड़ी पोर्टल', 'खोए मोबाइल ब्लॉक करने, सिम जांचने और धोखाधड़ी कॉल रिपोर्ट करने हेतु दूरसंचार पोर्टल।', 'Developed by the Department of Telecommunications (DoT), Sanchar Saathi empowers mobile subscribers to block/trace lost or stolen handsets via CEIR, verify mobile numbers issued in their name (TAFCOP), and report fraudulent calls or SMS.', 'Report lost phones or unauthorized SIMs strictly via https://sancharsaathi.gov.in.', 'Department of Telecommunications (DoT), Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(72, 23, 'hi', 'महाराष्ट्र पुलिस आधिकारिक पोर्टल एवं जन सुरक्षा सूचनाएं', 'महाराष्ट्र पुलिस के आधिकारिक परिपत्र, जन सुरक्षा सलाह और संपर्क विवरण।', 'The official Maharashtra Police portal provides verified law-and-order circulars, cyber awareness tips, citizen portal links, and statewide police unit contact directories.', 'Access official Maharashtra Police notices at https://www.mahapolice.gov.in.', 'Maharashtra Police, Home Department, Govt. of Maharashtra', 'VERIFIED', '2026-12-19 12:29:35'),
(73, 24, 'hi', 'राष्ट्रीय साइबर अपराध रिपोर्टिंग पोर्टल (I4C)', 'वित्तीय धोखाधड़ी और साइबर अपराध की ऑनलाइन शिकायत दर्ज करने का गृह मंत्रालय पोर्टल।', 'Operated by the Indian Cyber Crime Coordination Centre (I4C), cybercrime.gov.in enables citizens across India to file online complaints regarding financial fraud, social media harassment, identity theft, and cyber incidents.', 'Lodge verified cybercrime complaints only on https://cybercrime.gov.in.', 'Indian Cyber Crime Coordination Centre (I4C), MHA', 'VERIFIED', '2026-12-19 12:29:35'),
(74, 25, 'hi', 'राष्ट्रीय आपदा मोचन बल (NDRF) राहत एवं बचाव पोर्टल', 'बाढ़, चक्रवात और भूकंप आपदाओं में बचाव एवं राहत अभियान हेतु NDRF पोर्टल।', 'The National Disaster Response Force (NDRF) under the Ministry of Home Affairs conducts specialized search, rescue, and disaster relief operations across floods, cyclones, earthquakes, and structural collapses throughout India.', 'Refer to official NDRF readiness resources at https://www.ndrf.gov.in.', 'National Disaster Response Force (NDRF), MHA', 'VERIFIED', '2026-12-19 12:29:35'),
(75, 26, 'hi', 'राष्ट्रीय भूकंप विज्ञान केंद्र (NCS) भूकंप बुलेटिन', 'देश भर में भूकंप निगरानी और सत्यापित भूकंप बुलेटिन जारी करने वाली आधिकारिक एजेंसी।', 'The National Centre for Seismology (NCS) operates the National Seismological Network to detect earthquakes in real time, publish verified magnitude/epicenter bulletins, and guide earthquake hazard preparedness.', 'Verify authentic earthquake bulletins via https://seismo.gov.in.', 'National Centre for Seismology (NCS), Ministry of Earth Sciences', 'VERIFIED', '2026-12-19 12:29:35'),
(76, 27, 'hi', 'INCOIS – सुनामी एवं तटीय महासागर पूर्व चेतावनी पोर्टल', 'सुनामी चेतावनी, ऊंची लहरों और तटीय समुद्री पूर्वानुमान का आधिकारिक पोर्टल।', 'INCOIS operates the Indian Tsunami Early Warning Centre (ITEWC) and issues verified storm surge, high-wave, and marine safety forecasts for coastal districts including Maharashtra Konkan coast.', 'Check official coastal warnings on https://incois.gov.in.', 'INCOIS, Ministry of Earth Sciences', 'VERIFIED', '2026-12-19 12:29:35'),
(77, 28, 'hi', 'महाराष्ट्र अग्निशमन एवं आपातकालीन सेवा सुरक्षा पोर्टल', 'महाराष्ट्र अग्निशमन सुरक्षा मानकों, तैयारी और आपात सहायता का आधिकारिक पोर्टल।', 'The Directorate of Maharashtra Fire Services coordinates urban and industrial fire preparedness, safety inspections, public fire prevention guidance, and emergency fire station readiness across Maharashtra.', 'Dial 101 or 112 during fire emergencies and consult https://mahafireservice.gov.in.', 'Directorate of Maharashtra Fire Services', 'VERIFIED', '2026-12-19 12:29:35'),
(78, 29, 'hi', 'राष्ट्रीय साइबर वित्तीय धोखाधड़ी हेल्पलाइन (1930)', 'ऑनलाइन बैंकिंग या UPI धोखाधड़ी की तुरंत रिपोर्टिंग हेतु टोल-फ्री हेल्पलाइन (1930)।', 'Managed by the Ministry of Home Affairs (I4C), dialing 1930 immediately after an online financial scam helps law enforcement alert banks and payment intermediaries to freeze suspected fraudulent fund transfers.', 'Call 1930 immediately for cyber financial fraud and file details on https://cybercrime.gov.in.', 'Ministry of Home Affairs (I4C)', 'VERIFIED', '2026-12-19 12:29:35'),
(79, 30, 'hi', 'महिला हेल्पलाइन (181) एवं चाइल्डलाइन आपातकालीन सेवा (1098)', 'संकटग्रस्त महिलाओं के लिए 24x7 हेल्पलाइन (181) और बच्चों की सुरक्षा हेतु चाइल्डलाइन (1098)।', 'Supported by the Ministry of Women and Child Development, Helpline 181 delivers 24-hour emergency support, police/medical referral, and crisis aid for women, while Childline 1098 offers free 24-hour rescue and protection for children in distress.', 'Dial 181 for women in distress or 1098 for children needing urgent care and protection.', 'Ministry of Women and Child Development', 'VERIFIED', '2026-12-19 12:29:35'),
(80, 31, 'hi', 'टेली-मानस 24x7 राष्ट्रीय मानसिक स्वास्थ्य हेल्पलाइन (14416)', 'क्षेत्रीय भाषाओं में 24x7 निःशुल्क मानसिक स्वास्थ्य परामर्श हेल्पलाइन (14416)।', 'Tele Mental Health Assistance and Networking Across States (Tele-MANAS) is a MoHFW initiative providing confidential 24x7 tele-counselling, crisis support, and mental health referrals across regional languages including Marathi, Hindi, and English.', 'Call 14416 or 1800-891-4416 anytime, or visit https://telemanas.mohfw.gov.in.', 'Ministry of Health and Family Welfare (MoHFW)', 'VERIFIED', '2026-12-19 12:29:35'),
(81, 32, 'hi', 'भारतीय रेलवे 24x7 रेलमदद यात्री हेल्पलाइन (139)', 'रेल यात्रा के दौरान चिकित्सा, सुरक्षा और शिकायत सहायता के लिए हेल्पलाइन (139)।', 'Operated by the Ministry of Railways, Helpline 139 and the RailMadad web portal provide passengers with single-point 24x7 support for medical emergencies onboard, railway security, lost items, and travel grievances.', 'Dial 139 while traveling by train or submit assistance requests on https://railmadad.indianrailways.gov.in.', 'Ministry of Railways, Govt. of India', 'VERIFIED', '2026-12-19 12:29:35'),
(82, 33, 'hi', 'डिजिलॉकर (DigiLocker) – आधिकारिक डिजिटल दस्तावेज वॉलेट', 'आधार, पैन, ड्राइविंग लाइसेंस और शैक्षणिक प्रमाणपत्र रखने का आधिकारिक डिजिटल लॉकर।', 'DigiLocker under Digital India issues legally valid electronic documents directly from official issuers including UIDAI, CBSE, state boards, and transport departments, enabling paperless citizen verification.', 'Sign in securely via https://www.digilocker.gov.in to fetch authentic digital certificates.', 'National e-Governance Division (NeGD), MeitY', 'VERIFIED', '2026-12-19 12:29:35'),
(83, 34, 'hi', 'उमंग (UMANG) – एकीकृत सरकारी ई-सेवा प्लेटफॉर्म', 'ईपीएफओ, पेंशन, राशन और सरकारी नागरिक सेवाओं का एकीकृत आधिकारिक पोर्टल।', 'Unified Mobile Application for New-age Governance (UMANG) brings hundreds of central and state government public services—such as EPFO passbook, pension tracking, PAN services, and citizen utilities—into one verified gateway.', 'Use official UMANG services at https://www.umang.gov.in.', 'Ministry of Electronics & Information Technology (MeitY)', 'VERIFIED', '2026-12-19 12:29:35'),
(84, 35, 'hi', 'परिवहन सेवा – ड्राइविंग लाइसेंस एवं वाहन पंजीकरण पोर्टल', 'ड्राइविंग लाइसेंस (सारथी), वाहन पंजीकरण (वाहन) और ई-चालान का आधिकारिक पोर्टल।', 'Parivahan Sewa provides standardized national transport citizen services including learner/driving licence applications, vehicle registration (RC) status, fitness certificates, e-Challan verification, and road tax payments.', 'Use only https://parivahan.gov.in for Sarathi, Vahan, and e-Challan services.', 'Ministry of Road Transport and Highways (MoRTH)', 'VERIFIED', '2026-12-19 12:29:35'),
(85, 36, 'hi', 'UIDAI मायआधार आधिकारिक नागरिक सेवा पोर्टल', 'ई-आधार डाउनलोड, अपडेट स्थिति और बायोमेट्रिक लॉक सेवाओं का आधिकारिक पोर्टल।', 'Operated by the Unique Identification Authority of India (UIDAI), myAadhaar allows residents to download masked/regular e-Aadhaar, locate Aadhaar Seva Kendras, check update status, and manage Aadhaar biometric lock security.', 'Manage Aadhaar self-services strictly on https://myaadhaar.uidai.gov.in.', 'Unique Identification Authority of India (UIDAI)', 'VERIFIED', '2026-12-19 12:29:35');

-- --------------------------------------------------------

--
-- Table structure for table `image_analysis`
--

CREATE TABLE `image_analysis` (
  `analysis_id` int(11) NOT NULL,
  `report_id` int(11) NOT NULL,
  `evidence_id` int(11) DEFAULT NULL,
  `image_type` varchar(50) NOT NULL,
  `image_path` varchar(255) NOT NULL,
  `ai_generated_probability` decimal(10,8) DEFAULT NULL,
  `detection_status` varchar(100) NOT NULL,
  `model_name` varchar(150) DEFAULT NULL,
  `analyzed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `image_analysis`
--

INSERT INTO `image_analysis` (`analysis_id`, `report_id`, `evidence_id`, `image_type`, `image_path`, `ai_generated_probability`, `detection_status`, `model_name`, `analyzed_at`) VALUES
(1, 6, NULL, 'MAIN', 'uploads/fire.jpeg', 0.99854493, 'POSSIBLE_AI_GENERATED', 'Smart AI Image-Detector', '2026-12-21 06:01:54'),
(2, 7, 1, 'EVIDENCE', 'uploads/evidence/legacy_evidence_1.jpg', 0.99854493, 'POSSIBLE_AI_GENERATED', 'Smart AI Image-Detector', '2026-12-21 06:01:54'),
(3, 7, NULL, 'MAIN', 'uploads/chemical_leak.jpeg', 0.99975210, 'POSSIBLE_AI_GENERATED', 'Smaug-AI-Image-Detector', '2026-12-21 12:40:40'),
(4, 1, NULL, 'MAIN', 'uploads/overflow.jpeg', 0.99887818, 'POSSIBLE_AI_GENERATED', 'Smaug-AI-Image-Detector', '2026-12-21 12:49:04'),
(5, 2, NULL, 'MAIN', 'uploads/overflow.jpeg', 0.99887818, 'POSSIBLE_AI_GENERATED', 'Smaug-AI-Image-Detector', '2026-12-21 12:49:05'),
(6, 3, NULL, 'MAIN', 'uploads/earthquake.jpeg', 0.99992192, 'POSSIBLE_AI_GENERATED', 'Smaug-AI-Image-Detector', '2026-12-21 12:49:06'),
(7, 4, NULL, 'MAIN', 'uploads/overflow.jpeg', 0.99887818, 'POSSIBLE_AI_GENERATED', 'Smaug-AI-Image-Detector', '2026-12-21 12:49:06'),
(8, 5, NULL, 'MAIN', 'uploads/overflow.jpeg', 0.99887818, 'POSSIBLE_AI_GENERATED', 'Smaug-AI-Image-Detector', '2026-12-21 12:49:07'),
(9, 8, NULL, 'MAIN', 'uploads/building_collapse.jpeg', 0.01186912, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-21 12:49:08'),
(10, 7, 2, 'EVIDENCE', 'uploads/evidence/62845ed1c2ff1f215718e53b2dc04121.jpg', 0.00010445, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-21 13:08:52'),
(11, 6, 3, 'EVIDENCE', 'uploads/evidence/d96ffbad74df7530873c1bd5ffa0f761.jpg', 0.00020771, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-21 13:52:12'),
(12, 19, NULL, 'MAIN', 'uploads/main/f1f1c392d067d56be8cfa6a70f0bead4.jpg', 0.00007485, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-22 15:27:19'),
(13, 19, 4, 'EVIDENCE', 'uploads/evidence/5b2d699569976077bafe7a1b715c9f28.jpg', 0.00013982, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-22 15:27:21'),
(14, 20, NULL, 'MAIN', 'uploads/main/a55cc6752e3cc1e11061516b56c5868a.jpg', 0.00004265, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-22 15:30:46'),
(15, 20, 5, 'EVIDENCE', 'uploads/evidence/bac8cfa3a3ded0cb84d37ab2cf0fb555.jpg', 0.00013982, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-22 15:30:48'),
(16, 20, 6, 'EVIDENCE', 'uploads/evidence/48ee05db84346bf97ff6e3e857a96199.jpg', 0.00010665, 'LIKELY_REAL', 'Smaug-AI-Image-Detector', '2026-12-22 15:30:50');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `notification_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `report_id` int(11) DEFAULT NULL,
  `title` varchar(200) NOT NULL DEFAULT 'JAN_ALERT Update',
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `official_sources`
--

CREATE TABLE `official_sources` (
  `id` int(11) NOT NULL,
  `source_code` varchar(40) DEFAULT NULL,
  `short_code` varchar(32) DEFAULT NULL,
  `organization_name` varchar(180) NOT NULL,
  `organization_type` varchar(80) NOT NULL DEFAULT 'Government Authority',
  `official_website` varchar(255) DEFAULT NULL,
  `contact_information` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `verified_at` datetime DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `official_sources`
--

INSERT INTO `official_sources` (`id`, `source_code`, `short_code`, `organization_name`, `organization_type`, `official_website`, `contact_information`, `is_active`, `verified_at`, `updated_at`, `deleted_at`, `created_at`) VALUES
(2, 'SRC_IMD', 'IMD', 'India Meteorological Department (IMD)', 'Central Government Meteorological Agency', 'https://mausam.imd.gov.in', 'National Weather Queries: 011-24344599 / 011-47100160', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(3, 'SRC_NDMA', 'NDMA', 'National Disaster Management Authority (NDMA)', 'Central Disaster Management Authority', 'https://www.ndma.gov.in', 'Disaster Helpline: 1078 / 112 | Control Room: 011-26701700', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(4, 'SRC_MSDMA', 'MSDMA', 'Maharashtra State Disaster Management Authority (MSDMA)', 'State Disaster Management Authority', 'https://sdma.maharashtra.gov.in', 'SEOC: 1070 / 022-22027990 | DEOC: 1077', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(5, 'SRC_MAHA_POLICE', 'MH_POLICE', 'Maharashtra Police', 'State Law Enforcement Agency', 'https://www.mahapolice.gov.in', 'Unified Emergency: 112 | Police: 100', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(6, 'SRC_MAHA_FIRE', 'MH_FIRE', 'Directorate of Maharashtra Fire Services', 'State Fire & Emergency Services', 'https://mahafireservice.gov.in', 'Fire Emergency: 101 | Unified Emergency: 112', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(7, 'SRC_CWC', 'CWC', 'Central Water Commission (CWC)', 'Central Water & Flood Forecasting Agency', 'https://cwc.gov.in', 'Flood Forecasting Portal: https://ffs.cwc.gov.in/', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(8, 'SRC_GSI', 'GSI', 'Geological Survey of India (GSI)', 'Central Geological & Landslide Agency', 'https://www.gsi.gov.in', 'Landslide Portal (Bhusanket): https://bhusanket.gsi.gov.in/', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(9, 'SRC_NHAI', 'NHAI', 'National Highways Authority of India (NHAI)', 'Central Highway Infrastructure Authority', 'https://nhai.gov.in', '24x7 Highway Helpline: 1033', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 05:35:06'),
(18, 'SRC_DIST_ADMIN', 'DEOC', 'District Administration & District Emergency Operation Centres (Maharashtra)', 'District Administration', 'https://sdma.maharashtra.gov.in', 'District Control Room: 1077', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 07:29:36'),
(19, 'SRC_GOV_DEPT', 'GOV_DEPT', 'Authorized Government Departments (Government of Maharashtra / India)', 'Authorized Government Department', 'https://www.maharashtra.gov.in', 'State Portal & Helpline: 112 / 1070', 1, '2026-12-18 10:00:00', '2026-12-18 07:29:36', NULL, '2026-12-18 07:29:36'),
(28, 'SRC_FSI', 'FSI', 'Forest Survey of India (FSI)', 'Government Agency', 'https://fsi.nic.in', 'Official CAP Feed via https://sachet.ndma.gov.in', 1, '2026-12-18 21:05:10', '2026-12-18 15:35:10', NULL, '2026-12-18 15:35:10');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `reports`
--

CREATE TABLE `reports` (
  `report_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `title` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `category` varchar(100) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `incident_datetime` datetime DEFAULT NULL,
  `image_path` varchar(255) DEFAULT NULL,
  `status` enum('PENDING','APPROVED','REJECTED','RESOLVED') DEFAULT 'PENDING',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `verified_by` int(11) DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL,
  `rejection_reason` text DEFAULT NULL,
  `is_published` tinyint(1) DEFAULT 0,
  `published_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `reports`
--

INSERT INTO `reports` (`report_id`, `user_id`, `title`, `description`, `category`, `location`, `latitude`, `longitude`, `incident_datetime`, `image_path`, `status`, `created_at`, `updated_at`, `verified_by`, `verified_at`, `rejection_reason`, `is_published`, `published_at`) VALUES
(1, 1, 'Flood Alert', 'Heavy rainfall has caused waterlogging near the main area.', 'Flood', 'Sangli', 16.8503000, 74.5949000, '2026-12-16 11:30:00', 'uploads/overflow.jpeg', 'APPROVED', '2026-12-16 06:26:30', '2026-12-21 16:34:25', 2, '2026-12-16 19:40:07', NULL, 1, '2026-12-21 22:04:25'),
(2, 2, 'Heavy Rain Alert', 'Heavy rainfall reported in the area.', 'Flood', 'Sangali', 16.7050000, 74.5949000, '2026-12-16 12:00:00', 'uploads/overflow.jpeg', 'APPROVED', '2026-12-16 08:59:52', '2026-12-21 16:06:40', 1, '2026-12-16 19:40:07', NULL, 1, '2026-12-16 19:48:07'),
(3, 1, 'Road Damage Alert', 'Road damaged due to heavy rainfall.', 'Road Damage', 'Kolhapur', 16.4130000, 72.9970000, '2026-12-16 12:30:00', 'uploads/earthquake.jpeg', 'APPROVED', '2026-12-16 08:59:52', '2026-12-21 06:28:34', 1, '2026-12-16 19:40:07', NULL, 1, '2026-12-17 14:30:57'),
(4, 2, 'Waterlogging Alert', 'Waterlogging reported near residential area.', 'Flood', 'Satara', 17.9907000, 74.4312000, '2026-12-16 13:00:00', 'uploads/overflow.jpeg', 'REJECTED', '2026-11-02 08:59:52', '2026-12-21 06:28:34', 2, '2026-12-09 20:04:55', 'Insufficient evidence provided for the reported incident.', 0, NULL),
(5, 1, 'Automatic AI Test Report', 'Heavy rainfall caused waterlogging near the main area.', 'Flood', 'Kolhapur', 16.7760000, 74.5640000, '2026-12-16 14:30:00', 'uploads/overflow.jpeg', 'REJECTED', '2026-11-18 09:17:01', '2026-12-21 06:28:34', 1, '2026-12-01 20:05:09', 'This report was generated for testing purposes only.', 0, NULL),
(6, 1, 'Fire Alert', 'Fire incident reported in a residential area.', 'Fire', 'Chandgad', 15.9930000, 74.1900000, '2026-12-17 10:00:00', 'uploads/fire.jpeg', 'REJECTED', '2026-12-17 07:52:46', '2026-12-21 06:28:34', 1, '2025-12-17 14:19:18', 'Insufficient evidence.', 0, NULL),
(7, 1, 'Chemical Leak Alert', 'A possible chemical leak has been reported. The area needs attention.', 'Chemical Leak', 'Tasgaon', 17.0330000, 74.5900000, '2026-12-17 10:30:00', 'uploads/chemical_leak.jpeg', 'APPROVED', '2026-12-17 07:52:46', '2026-12-21 16:44:36', 1, '2026-12-21 22:13:33', '', 1, '2026-12-21 22:14:36'),
(8, 1, 'Building Collapse Alert', 'A building collapse incident has been reported. Emergency assistance may be required.', 'Building Collapse', 'Karad', 17.2754000, 74.1840000, '2026-12-17 11:00:00', 'uploads/building_collapse.jpeg', 'PENDING', '2026-12-17 07:52:46', '2026-12-21 06:28:34', NULL, NULL, NULL, 0, NULL),
(9, 1, 'Fire Alert', 'Fire incident reported in a residential area.', 'Fire', 'Chandgad', 16.0000000, 74.0000000, '2026-12-21 21:00:00', NULL, 'PENDING', '2026-12-21 16:08:59', '2026-12-21 16:08:59', NULL, NULL, NULL, 0, NULL),
(10, 1, 'Fire Alert', 'Fire incident reported in a residential area.', 'Fire', 'Chandgad', 16.0000000, 74.0000000, '2026-12-21 21:30:00', NULL, 'PENDING', '2026-12-21 16:12:30', '2026-12-21 16:12:30', NULL, NULL, NULL, 0, NULL),
(11, 17, 'Severe Cyclone Strom Nisarga', 'Cyclone Nisarga crossed the Maharashtra cost , roof damage', 'Emergency', 'Rajgad', NULL, NULL, NULL, NULL, 'PENDING', '2026-12-22 10:29:21', '2026-12-22 10:29:21', NULL, NULL, NULL, 0, NULL),
(12, 17, 'Earthquake', 'One of the India\'s deadliest intraplate earthquake', 'Emergency', 'Killari,Latur', NULL, NULL, NULL, NULL, 'PENDING', '2026-12-22 14:08:01', '2026-12-22 14:08:01', NULL, NULL, NULL, 0, NULL),
(13, 17, 'Abc', 'Kjhfff', 'Emergency', 'Bhopal', NULL, NULL, NULL, NULL, 'PENDING', '2026-12-22 14:22:46', '2026-12-22 14:22:46', NULL, NULL, NULL, 0, NULL),
(14, 17, 'Dfg', 'Ghj', 'Dfg', 'Dfg', NULL, NULL, NULL, NULL, 'REJECTED', '2026-12-22 14:24:25', '2026-12-22 17:54:09', 1, '2026-12-22 23:24:09', 'no main/evidence image uploaded', 0, NULL),
(15, 17, 'Xyz', 'Iuytrfcgh', 'Emergency', 'Pune', NULL, NULL, NULL, NULL, 'PENDING', '2026-12-22 14:41:39', '2026-12-22 14:41:39', NULL, NULL, NULL, 0, NULL),
(16, 17, 'Fghhh', 'Dthjkihgc', 'Emergency', 'Mumbai', NULL, NULL, NULL, NULL, 'PENDING', '2026-12-22 14:53:24', '2026-12-22 14:53:24', NULL, NULL, NULL, 0, NULL),
(17, 17, 'Fghhh', 'Dthjkihgc', 'Emergency', 'Mumbai', NULL, NULL, NULL, NULL, 'PENDING', '2026-12-22 14:53:54', '2026-12-22 14:53:54', NULL, NULL, NULL, 0, NULL),
(18, 17, 'Ffgh', 'Ftuoojh', 'Emergency', 'Kolhapur', NULL, NULL, NULL, NULL, 'PENDING', '2026-12-22 15:16:20', '2026-12-22 15:16:20', NULL, NULL, NULL, 0, NULL),
(19, 17, 'Dghh', 'Fgjvv', 'Emergency', 'Pune', NULL, NULL, NULL, 'uploads/main/f1f1c392d067d56be8cfa6a70f0bead4.jpg', 'PENDING', '2026-12-22 15:27:09', '2026-12-22 15:27:09', NULL, NULL, NULL, 0, NULL),
(20, 17, 'Water Crisis', 'Monsoon failure', 'Emergency', 'Latur', NULL, NULL, NULL, 'uploads/main/a55cc6752e3cc1e11061516b56c5868a.jpg', 'APPROVED', '2026-12-22 15:30:43', '2026-12-22 17:59:43', 1, '2026-12-22 23:28:26', '', 1, '2026-12-22 23:29:43');

-- --------------------------------------------------------

--
-- Table structure for table `report_evidence`
--

CREATE TABLE `report_evidence` (
  `evidence_id` int(10) UNSIGNED NOT NULL,
  `report_id` int(10) UNSIGNED NOT NULL,
  `uploaded_by` int(10) UNSIGNED NOT NULL,
  `evidence_type` varchar(50) NOT NULL,
  `file_path` varchar(255) NOT NULL,
  `uploaded_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `report_evidence`
--

INSERT INTO `report_evidence` (`evidence_id`, `report_id`, `uploaded_by`, `evidence_type`, `file_path`, `uploaded_at`) VALUES
(1, 7, 1, 'IMAGE', 'uploads/evidence/legacy_evidence_1.jpg', '2026-12-19 11:36:25'),
(2, 7, 1, 'IMAGE', 'uploads/evidence/62845ed1c2ff1f215718e53b2dc04121.jpg', '2026-12-21 18:38:51'),
(3, 6, 1, 'IMAGE', 'uploads/evidence/d96ffbad74df7530873c1bd5ffa0f761.jpg', '2026-12-21 19:22:11'),
(4, 19, 17, 'IMAGE', 'uploads/evidence/5b2d699569976077bafe7a1b715c9f28.jpg', '2026-12-22 20:57:20'),
(5, 20, 17, 'IMAGE', 'uploads/evidence/bac8cfa3a3ded0cb84d37ab2cf0fb555.jpg', '2026-12-22 21:00:47'),
(6, 20, 17, 'IMAGE', 'uploads/evidence/48ee05db84346bf97ff6e3e857a96199.jpg', '2026-12-22 21:00:48');

-- --------------------------------------------------------

--
-- Table structure for table `safety_articles`
--

CREATE TABLE `safety_articles` (
  `id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `title` varchar(220) NOT NULL,
  `title_mr` varchar(250) DEFAULT NULL,
  `title_hi` varchar(250) DEFAULT NULL,
  `slug` varchar(220) NOT NULL,
  `short_description` text NOT NULL,
  `short_description_mr` text DEFAULT NULL,
  `short_description_hi` text DEFAULT NULL,
  `introduction` text NOT NULL,
  `introduction_mr` text DEFAULT NULL,
  `introduction_hi` text DEFAULT NULL,
  `language` varchar(10) NOT NULL DEFAULT 'en',
  `cover_image` varchar(500) DEFAULT NULL,
  `reading_time` int(11) NOT NULL DEFAULT 3,
  `is_featured` tinyint(1) NOT NULL DEFAULT 0,
  `status` enum('DRAFT','PENDING_REVIEW','VERIFIED','APPROVED','PUBLISHED','REJECTED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  `created_by` int(11) DEFAULT NULL,
  `approved_by` int(11) DEFAULT NULL,
  `published_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `safety_articles`
--

INSERT INTO `safety_articles` (`id`, `category_id`, `title`, `title_mr`, `title_hi`, `slug`, `short_description`, `short_description_mr`, `short_description_hi`, `introduction`, `introduction_mr`, `introduction_hi`, `language`, `cover_image`, `reading_time`, `is_featured`, `status`, `created_by`, `approved_by`, `published_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'What to Do Before a Flood', 'पूर येण्यापूर्वी काय करावे', 'बाढ़ आने से पहले क्या करें', 'what-to-do-before-a-flood', 'Essential preparedness steps, drainage checks, and emergency kit readiness before monsoon flooding.', 'पावसाळी पुरापूर्वी करावयाची अत्यावश्यक तयारी, निचरा तपासणी आणि आपत्कालीन किटची माहिती.', 'मानसूनी बाढ़ से पहले आवश्यक तैयारी, जल निकासी जांच और आपातकालीन किट की जानकारी।', 'Advance preparation significantly reduces flood risk to life and property. Based on MSDMA and DGFSCDHG guidance, households in flood-prone zones should prepare documents, survival kits, and evacuation plans ahead of heavy rains.', 'पूरप्रवण भागातील नागरिकांनी वेळेआधी केलेली तयारी जीवित व वित्तहानी टाळू शकते. महाराष्ट्र राज्य आपत्ती व्यवस्थापन प्राधिकरण व राष्ट्रीय मार्गदर्शनानुसार खालील पूर्वतयारी आवश्यक आहे.', 'बाढ़ संभावित क्षेत्रों में समय से पहले की गई तैयारी जीवन और संपत्ति की क्षति को कम करती है। आधिकारिक दिशानिर्देशों के अनुसार निम्नलिखित पूर्व तैयारी आवश्यक है।', 'en', NULL, 4, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 09:00:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(2, 1, 'Flood Safety During an Emergency', 'पूर परिस्थितीत सुरक्षित कसे राहावे', 'बाढ़ के दौरान सुरक्षित कैसे रहें', 'flood-safety-during-an-emergency', 'Life-saving actions during active flooding, power shutoff steps, and moving to higher ground.', 'पूर आल्यावर करावयाच्या जीवनरक्षक कृती, वीज बंद करणे आणि उंच जागी स्थलांतर.', 'बाढ़ के दौरान जीवनरक्षक कदम, बिजली बंद करना और ऊंचे स्थान पर जाना।', 'During rising floodwaters, swift decisions protect families from drowning and electrocution. Follow verified evacuation orders immediately and avoid walking or driving through moving water.', 'पाण्याची पातळी वाढत असताना तात्काळ आणि योग्य निर्णय घेणे गरजेचे असते. अधिकृत सूचनांनुसार सुरक्षित उंच ठिकाणी जा आणि वाहत्या पाण्यात प्रवेश करू नका.', 'बढ़ते बाढ़ के पानी में त्वरित और सही निर्णय परिवार की सुरक्षा सुनिश्चित करते हैं। आधिकारिक निर्देशों का पालन करें और बहते पानी को पार न करें।', 'en', NULL, 4, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 09:10:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(3, 1, 'Safety Precautions After Floods', 'पूर ओसरल्यानंतर घ्यावयाची काळजी', 'बाढ़ के बाद बरती जाने वाली सावधानियां', 'safety-precautions-after-floods', 'Post-flood structural inspection, safe drinking water practices, and electrical safety.', 'पूर ओसरल्यानंतर घराची तपासणी, शुद्ध पिण्याचे पाणी आणि वीज सुरक्षा उपाय.', 'बाढ़ उतरने के बाद भवन निरीक्षण, सुरक्षित पेयजल और बिजली संबंधी सावधानियां।', 'Hazards remain even after floodwater recedes, including contaminated water, weakened foundations, and live electrical faults. Re-enter buildings only after authorities declare them safe.', 'पूर ओसरल्यानंतरही दूषित पाणी, कमकुवत भिंती आणि विजेचे धोके कायम असतात. प्रशासनाने सुरक्षित घोषित केल्यावरच घरात परत जा.', 'बाढ़ का पानी उतरने के बाद भी दूषित जल, कमजोर दीवारें और बिजली के खतरे बने रहते हैं। प्रशासन की मंजूरी के बाद ही घर लौटें।', 'en', NULL, 3, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 09:20:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(4, 2, 'General Fire Prevention Guidelines', 'सर्वसाधारण आग प्रतिबंधक मार्गदर्शक तत्त्वे', 'सामान्य अग्नि निवारण दिशानिर्देश', 'general-fire-prevention-guidelines', 'Home and workplace fire prevention: electrical load limits, LPG safety, and clear exits.', 'घर व कार्यालयात आग टाळण्यासाठी वीज भार, एलपीजी सुरक्षा आणि मोकळे निकास मार्ग.', 'घर और कार्यस्थल पर आग से बचाव हेतु बिजली लोड, एलपीजी सुरक्षा और स्पष्ट निकास मार्ग।', 'Most residential and commercial fires are preventable through routine electrical safety checks, safe LPG handling, and keeping stairwells unobstructed.', 'नियमित वीज तपासणी, सुरक्षित गॅस वापर आणि जिने मोकळे ठेवल्यास बहुतांश आगीच्या घटना टाळता येतात.', 'नियमित विद्युत जांच, सुरक्षित एलपीजी उपयोग और सीढ़ियों को खाली रखने से अधिकांश अग्निकांड रोके जा सकते हैं।', 'en', NULL, 4, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 09:30:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(5, 2, 'Fire Emergency Awareness', 'आग लागल्यास तातडीची सुरक्षा जागरूकता', 'अग्नि आपातकालीन जागरूकता', 'fire-emergency-awareness', 'Smoke survival techniques, staircase evacuation, and calling 101 / 112 immediately.', 'धुरापासून बचाव, जिन्याने सुरक्षित बाहेर पडणे आणि १०१ / ११२ वर संपर्क साधणे.', 'धुएं से बचाव के तरीके, सीढ़ियों से निकासी और तुरंत 101 / 112 पर कॉल करना।', 'In a building fire, smoke spreads faster than flames. Crawl low beneath smoke, never use elevators, and alert fire services immediately on 101 or 112.', 'इमारतीला आग लागल्यास आगीपेक्षा धूर वेगाने पसरतो. जमिनीलगत वाकून बाहेर पडा, लिफ्ट वापरू नका आणि १०१ किंवा ११२ वर कळवा.', 'इमारत में आग लगने पर धुआं लपटों से तेज फैलता है। धुएं के नीचे झुककर निकलें, लिफ्ट का उपयोग न करें और 101 या 112 पर कॉल करें।', 'en', NULL, 3, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 09:40:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(6, 3, 'Road Safety Rules', 'रस्ता सुरक्षा नियम', 'सड़क सुरक्षा नियम', 'road-safety-rules', 'Core traffic discipline: helmets, seatbelts, speed limits, and zero distracted driving.', 'हेल्मेट, सीटबेल्ट, वेग मर्यादा आणि लक्ष विचलित न करता वाहन चालवण्याचे नियम.', 'हेलमेट, सीटबेल्ट, गति सीमा और बिना ध्यान भटकाए वाहन चलाने के मुख्य नियम।', 'Adhering to Ministry of Road Transport and Highways (MoRTH) guidelines—wearing BIS-certified helmets, fastening seatbelts, and obeying speed limits—prevents severe road injuries.', 'रस्ते वाहतूक व महामार्ग मंत्रालयाच्या नियमांनुसार हेल्मेट, सीटबेल्ट आणि वेग मर्यादेचे पालन केल्यास गंभीर अपघात टाळता येतात.', 'सड़क परिवहन और राजमार्ग मंत्रालय के नियमों के अनुसार हेलमेट, सीटबेल्ट और गति सीमा का पालन गंभीर चोटों को रोकता है।', 'en', NULL, 4, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 09:50:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(7, 3, 'Pedestrian Safety', 'पादचारी सुरक्षा मार्गदर्शन', 'पैदल यात्री सुरक्षा', 'pedestrian-safety', 'Safe sidewalk usage, zebra crossings, night visibility, and school-zone awareness.', 'फुटपाथ वापर, झेब्रा क्रॉसिंग, रात्री दृश्यमानता आणि शाळा परिसरातील सुरक्षा.', 'फुटपाथ का उपयोग, जेब्रा क्रॉसिंग, रात में दृश्यता और स्कूल क्षेत्र सुरक्षा।', 'Pedestrians are among the most vulnerable road users. Using designated footpaths, crossing at zebra markings after checking traffic both ways, and staying visible at night keep walkers safe.', 'पादचारी हे रस्त्यावरील सर्वात असुरक्षित घटक असतात. नेहमी फुटपाथ व झेब्रा क्रॉसिंगचा वापर करा आणि रात्री फिकट किंवा परावर्तक कपडे वापरा.', 'पैदल यात्री सड़क पर सबसे संवेदनशील होते हैं। हमेशा फुटपाथ और जेब्रा क्रॉसिंग का उपयोग करें और रात में स्पष्ट दिखने वाले कपड़े पहनें।', 'en', NULL, 3, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 10:00:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(8, 3, 'Road Accident Awareness', 'रस्ते अपघात जनजागृती व मदत', 'सड़क दुर्घटना जागरूकता', 'road-accident-awareness', 'Golden-hour emergency response, Good Samaritan protection, and dialing 112 / 108 / 1033.', 'गोल्डन अवर मदत, गुड सॅमॅरिटन संरक्षण आणि ११२ / १०८ / १०३३ वर तातडीचा संपर्क.', 'गोल्डन आवर सहायता, गुड समैरिटन संरक्षण और 112 / 108 / 1033 पर त्वरित संपर्क।', 'Prompt medical care during the Golden Hour saves lives after road crashes. Under MoRTH Good Samaritan guidelines, citizens helping accident victims are legally protected.', 'अपघातानंतरच्या गोल्डन अवरमध्ये वेळेवर मदत मिळाल्यास प्राण वाचतात. गुड सॅमॅरिटन मार्गदर्शनाखाली मदत करणाऱ्या नागरिकांना कायदेशीर संरक्षण असते.', 'दुर्घटना के बाद गोल्डन आवर में त्वरित सहायता जीवन बचाती है। गुड समैरिटन दिशानिर्देशों के तहत मदद करने वाले नागरिकों को कानूनी सुरक्षा प्राप्त है।', 'en', NULL, 4, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 10:10:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(9, 4, 'Government Support and Helplines', 'महिलांसाठी शासकीय मदत व हेल्पलाइन', 'महिलाओं के लिए सरकारी सहायता और हेल्पलाइन', 'government-support-and-helplines', '24x7 Women Helpline 181, ERSS 112, and One Stop Centres (Sakhi) under Mission Shakti.', '२४ तास महिला हेल्पलाइन १८१, आपत्कालीन ११२ आणि मिशन शक्ती अंतर्गत सखी वन स्टॉप सेंटर.', '24x7 महिला हेल्पलाइन 181, ईआरएसएस 112 और मिशन शक्ति के अंतर्गत वन स्टॉप सेंटर।', 'The Ministry of Women and Child Development provides integrated emergency response through 181 Women Helpline, 112 ERSS, and One Stop Centres (OSCs) offering medical, legal, and shelter support.', 'महिला व बाल विकास मंत्रालयामार्फत १८१ महिला हेल्पलाइन, ११२ आपत्कालीन सेवा आणि वन स्टॉप सेंटरद्वारे वैद्यकीय, कायदेशीर व निवारा मदत दिली जाते.', 'महिला एवं बाल विकास मंत्रालय द्वारा 181 महिला हेल्पलाइन, 112 और वन स्टॉप सेंटर के माध्यम से चिकित्सा, कानूनी व आश्रय सहायता प्रदान की जाती है।', 'en', NULL, 4, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 10:20:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(10, 4, 'Emergency Assistance Information', 'तातडीच्या महिला सहाय्यता माहिती', 'आपातकालीन महिला सहायता जानकारी', 'women-emergency-assistance-information', 'How to access immediate police, medical, and counseling support during distress.', 'संकटप्रसंगी पोलिस, वैद्यकीय आणि समुपदेशन मदत तात्काळ कशी मिळवावी.', 'संकट की स्थिति में पुलिस, चिकित्सा और परामर्श सहायता तुरंत कैसे प्राप्त करें।', 'Quick access to emergency channels empowers women in public, workplace, and domestic environments. Save 112 and 181 on speed dial and share live location with trusted contacts when commuting.', 'सार्वजनिक ठिकाणी, कामाच्या जागी किंवा घरी संकटात असताना ११२ व १८१ हे क्रमांक त्वरित मदत मिळवून देतात.', 'सार्वजनिक, कार्यस्थल या घरेलू संकट के समय 112 और 181 तुरंत सहायता पहुंचाते हैं। यात्रा के दौरान विश्वसनीय संपर्कों से लोकेशन साझा करें।', 'en', NULL, 3, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 10:30:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(11, 5, 'Child Protection Awareness', 'बाल संरक्षण व सुरक्षितता जागरूकता', 'बाल संरक्षण जागरूकता', 'child-protection-awareness', 'Recognizing child vulnerability signs, safe spaces, and Mission Vatsalya protection mechanisms.', 'मुलांच्या सुरक्षिततेची काळजी, धोक्याची लक्षणे ओळखणे आणि मिशन वात्सल्य संरक्षण यंत्रणा.', 'बच्चों की सुरक्षा के संकेत पहचानना, सुरक्षित वातावरण और मिशन वात्सल्य संरक्षण प्रणाली।', 'Every child has the right to protection from neglect, abuse, and exploitation. Parents, teachers, and communities play a central role in ensuring safe environments for children.', 'प्रत्येक बालकाला दुर्लक्ष, हिंसाचार आणि शोषणापासून संरक्षणाचा अधिकार आहे. पालक, शिक्षक आणि समाजाने मुलांसाठी सुरक्षित वातावरण निर्माण केले पाहिजे.', 'प्रत्येक बच्चे को उपेक्षा, शोषण और दुर्व्यवहार से सुरक्षा का अधिकार है। अभिभावक, शिक्षक और समुदाय सुरक्षित परिवेश बनाने में महत्वपूर्ण भूमिका निभाते हैं।', 'en', NULL, 4, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 10:40:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(12, 5, 'Child Helpline Information', 'चाइल्ड हेल्पलाइन १०९८ माहिती', 'चाइल्ड हेल्पलाइन 1098 जानकारी', 'child-helpline-information', '24x7 toll-free 1098 Child Helpline integrated with ERSS 112 for children in distress.', 'संकटातील बालकांसाठी ११२ शी जोडलेली २४ तास मोफत १०९८ चाइल्ड हेल्पलाइन सेवा.', 'संकट में फंसे बच्चों के लिए ईआरएसएस 112 से जुड़ी 24x7 टोल-फ्री 1098 चाइल्ड हेल्पलाइन।', 'Child Helpline 1098 is a 24x7 toll-free national emergency service under the Ministry of Women and Child Development, connecting children in distress to rescue, shelter, and care.', '१०९८ ही महिला व बाल विकास मंत्रालयाची २४ तास मोफत राष्ट्रीय सेवा असून संकटातील मुलांना तात्काळ संरक्षण व निवारा मिळवून देते.', 'चाइल्ड हेल्पलाइन 1098 महिला एवं बाल विकास मंत्रालय की 24x7 टोल-फ्री सेवा है जो संकटग्रस्त बच्चों को तत्काल बचाव और संरक्षण प्रदान करती है।', 'en', NULL, 3, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 10:50:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(13, 6, 'Preparing an Emergency Kit', 'आपत्कालीन सुरक्षा किट कसे तयार करावे', 'आपातकालीन किट कैसे तैयार करें', 'preparing-an-emergency-kit', '72-hour household survival kit: water, dry food, first-aid, torch, documents, and medicines.', '७२ तासांचे आपत्कालीन किट: पिण्याचे पाणी, कोरडे अन्न, प्रथमोपचार, टॉर्च आणि महत्त्वाची कागदपत्रे.', '72 घंटे की जीवनरक्षक किट: पेयजल, सूखा भोजन, प्राथमिक चिकित्सा, टॉर्च और जरूरी दस्तावेज।', 'Disaster management authorities recommend every family keep a portable Go-Bag ready with at least 72 hours of essential supplies for sudden evacuations.', 'अचानक उद्भवणाऱ्या आपत्तीत स्थलांतर करावे लागल्यास प्रत्येक कुटुंबाकडे किमान ७२ तास पुरेल इतके अत्यावश्यक साहित्य असलेले गो-बॅग तयार असावे.', 'अचानक आपदा की स्थिति में त्वरित निकासी के लिए हर परिवार के पास कम से कम 72 घंटों की आवश्यक सामग्री वाला पोर्टेबल गो-बैग तैयार होना चाहिए।', 'en', NULL, 4, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 11:00:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(14, 6, 'Family Disaster Preparedness', 'कौटुंबिक आपत्ती सज्जता आराखडा', 'पारिवारिक आपदा तैयारी योजना', 'family-disaster-preparedness', 'Emergency contact cards, meeting points, utility shutoff knowledge, and elderly care planning.', 'आपत्कालीन संपर्क यादी, सुरक्षित भेटीचे ठिकाण, वीज-गॅस बंद करणे आणि ज्येष्ठांची काळजी.', 'आपातकालीन संपर्क कार्ड, सुरक्षित मिलन स्थल, बिजली-गैस बंद करना और बुजुर्गों की देखभाल।', 'A written family preparedness plan ensures every household member knows how to reconnect, where to evacuate, and how to assist children, elderly relatives, and persons with disabilities.', 'कौटुंबिक आपत्ती आराखड्यामुळे घरातील प्रत्येक सदस्याला संकटात कोठे जायचे, संपर्क कसा साधायचा आणि ज्येष्ठांना कशी मदत करायची हे स्पष्ट समजते.', 'लिखित पारिवारिक तैयारी योजना सुनिश्चित करती है कि परिवार का हर सदस्य आपदा के समय सुरक्षित स्थान, संपर्क विधि और बुजुर्गों की सहायता जानता हो।', 'en', NULL, 4, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 11:10:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(15, 7, 'Understanding Emergency Helplines', 'आपत्कालीन हेल्पलाइन क्रमांक समजून घ्या', 'आपातकालीन हेल्पलाइन नंबर समझें', 'understanding-emergency-helplines', 'When to dial 112, 100, 101, 108, 181, 1098, 1070, 1077, and 1033 across India and Maharashtra.', 'भारतात आणि महाराष्ट्रात ११२, १००, १०१, १०८, १८१, १०९८, १०७०, १०७७ आणि १०३३ कधी वापरावेत.', 'भारत और महाराष्ट्र में 112, 100, 101, 108, 181, 1098, 1070, 1077 और 1033 कब डायल करें।', 'Knowing the exact official helpline number saves critical seconds during crises. Dial 112 for unified police, fire, and medical dispatch anywhere in Maharashtra and India.', 'संकटप्रसंगी अचूक हेल्पलाइन क्रमांक माहिती असल्यास मोलाचे सेकंद वाचतात. पोलीस, अग्निशमन आणि रुग्णवाहिकेसाठी ११२ हा एकत्रित क्रमांक उपलब्ध आहे.', 'संकट के समय सही हेल्पलाइन नंबर जानना कीमती समय बचाता है। पुलिस, फायर और एम्बुलेंस के लिए पूरे देश में 112 एकीकृत नंबर उपलब्ध है।', 'en', NULL, 3, 1, 'PUBLISHED', NULL, NULL, '2026-12-18 11:20:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(16, 7, 'Government Emergency Assistance', 'शासकीय आपत्कालीन मदत व समन्वय', 'सरकारी आपातकालीन सहायता', 'government-emergency-assistance', 'How State (1070) and District (1077) Emergency Operation Centres coordinate relief and rescue.', 'राज्य (१०७०) आणि जिल्हा (१०७७) आपत्ती नियंत्रण कक्ष बचाव व मदतकार्य कसे समन्वयित करतात.', 'राज्य (1070) और जिला (1077) आपातकालीन संचालन केंद्र राहत व बचाव का समन्वय कैसे करते हैं।', 'During large-scale natural hazards, State and District Emergency Operation Centres (SEOC 1070 / DEOC 1077) coordinate rescue teams, shelters, and official citizen advisories.', 'मोठ्या नैसर्गिक आपत्तीदरम्यान राज्य (१०७०) व जिल्हा (१०७७) नियंत्रण कक्ष बचाव पथके, निवारा केंद्रे आणि अधिकृत सूचनांचे समन्वय करतात.', 'बड़ी प्राकृतिक आपदाओं के दौरान राज्य (1070) और जिला (1077) नियंत्रण कक्ष बचाव दलों, राहत शिविरों और आधिकारिक सूचनाओं का समन्वय करते हैं।', 'en', NULL, 3, 0, 'PUBLISHED', NULL, NULL, '2026-12-18 11:30:00', '2026-12-18 07:45:52', '2026-12-19 07:10:42'),
(17, 7, 'Draft Coastal Cyclone Readiness Note', 'चक्रवातासाठी किनारी तयारी मसुदा', 'तटीय चक्रवात तैयारी ड्राफ्ट', 'draft-coastal-cyclone-readiness', 'Unpublished draft educational note reserved for editorial review and official source verification.', 'प्रकाशनपूर्व मसुदा नोंद — संपादकीय व अधिकृत स्रोत पडताळणीसाठी राखीव.', 'अप्रकाशित ड्राफ्ट नोट — संपादकीय और आधिकारिक स्रोत समीक्षा के लिए आरक्षित।', 'This draft record is intentionally held in DRAFT status for workflow verification testing and must remain hidden from public citizen endpoints.', 'ही मसुदा नोंद केवळ पडताळणी प्रक्रियेसाठी DRAFT स्थितीत ठेवलेली आहे.', 'यह ड्राफ्ट रिकॉर्ड जानबूझकर DRAFT स्थिति में रखा गया है और सार्वजनिक ऐप में दिखाई नहीं देना चाहिए।', 'en', NULL, 2, 0, 'DRAFT', NULL, NULL, NULL, '2026-12-18 07:45:52', '2026-12-19 07:10:42');

-- --------------------------------------------------------

--
-- Table structure for table `safety_article_sections`
--

CREATE TABLE `safety_article_sections` (
  `id` int(11) NOT NULL,
  `article_id` int(11) NOT NULL,
  `section_title` varchar(200) NOT NULL,
  `section_title_mr` varchar(220) DEFAULT NULL,
  `section_title_hi` varchar(220) DEFAULT NULL,
  `section_type` enum('overview','before','during','after','guidelines','notice','contacts') NOT NULL DEFAULT 'overview',
  `content` text NOT NULL,
  `content_mr` text DEFAULT NULL,
  `content_hi` text DEFAULT NULL,
  `display_order` int(11) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `safety_article_sections`
--

INSERT INTO `safety_article_sections` (`id`, `article_id`, `section_title`, `section_title_mr`, `section_title_hi`, `section_type`, `content`, `content_mr`, `content_hi`, `display_order`, `created_at`) VALUES
(33, 1, 'Key Action Checklist', 'मुख्य सुरक्षा कार्यवाही', 'मुख्य सुरक्षा कार्यवाही', 'guidelines', 'Keep emergency supplies, waterproofed identity records, torch, and clean water ready. Disconnect main electricity if water enters premises and never cross flowing floodwater.', 'जलरोधक पिशवीत कागदपत्रे, टॉर्च, पिण्याचे पाणी तयार ठेवा. घरात पाणी शिरल्यास मुख्य वीज बंद करा आणि वाहत्या पाण्यात उतरू नका.', 'वॉटरप्रूफ बैग में दस्तावेज, टॉर्च और पेयजल तैयार रखें। घर में पानी भरने पर मुख्य बिजली बंद करें और बहते पानी को पार न करें।', 1, '2026-12-19 07:10:42'),
(34, 2, 'Key Action Checklist', 'मुख्य सुरक्षा कार्यवाही', 'मुख्य सुरक्षा कार्यवाही', 'guidelines', 'Keep emergency supplies, waterproofed identity records, torch, and clean water ready. Disconnect main electricity if water enters premises and never cross flowing floodwater.', 'जलरोधक पिशवीत कागदपत्रे, टॉर्च, पिण्याचे पाणी तयार ठेवा. घरात पाणी शिरल्यास मुख्य वीज बंद करा आणि वाहत्या पाण्यात उतरू नका.', 'वॉटरप्रूफ बैग में दस्तावेज, टॉर्च और पेयजल तैयार रखें। घर में पानी भरने पर मुख्य बिजली बंद करें और बहते पानी को पार न करें।', 1, '2026-12-19 07:10:42'),
(35, 3, 'Key Action Checklist', 'मुख्य सुरक्षा कार्यवाही', 'मुख्य सुरक्षा कार्यवाही', 'guidelines', 'Keep emergency supplies, waterproofed identity records, torch, and clean water ready. Disconnect main electricity if water enters premises and never cross flowing floodwater.', 'जलरोधक पिशवीत कागदपत्रे, टॉर्च, पिण्याचे पाणी तयार ठेवा. घरात पाणी शिरल्यास मुख्य वीज बंद करा आणि वाहत्या पाण्यात उतरू नका.', 'वॉटरप्रूफ बैग में दस्तावेज, टॉर्च और पेयजल तैयार रखें। घर में पानी भरने पर मुख्य बिजली बंद करें और बहते पानी को पार न करें।', 1, '2026-12-19 07:10:42'),
(36, 1, 'Official Contacts & Advisories', 'अधिकृत संपर्क व सूचना', 'आधिकारिक संपर्क व सलाह', 'contacts', 'Monitor IMD and local District Emergency Operation Centres (DEOC 1077 / SEOC 1070 / ERSS 112). Boil drinking water after floods recede.', 'हवामान विभाग व जिल्हा नियंत्रण कक्ष (१०७७ / १०७० / ११२) यांच्या अधिकृत सूचना पाळा. पूर ओसरल्यावर पाणी उकळून प्या.', 'मौसम विभाग व जिला नियंत्रण कक्ष (1077 / 1070 / 112) के निर्देशों का पालन करें। बाढ़ के बाद पानी उबालकर पिएं।', 2, '2026-12-19 07:10:42'),
(37, 2, 'Official Contacts & Advisories', 'अधिकृत संपर्क व सूचना', 'आधिकारिक संपर्क व सलाह', 'contacts', 'Monitor IMD and local District Emergency Operation Centres (DEOC 1077 / SEOC 1070 / ERSS 112). Boil drinking water after floods recede.', 'हवामान विभाग व जिल्हा नियंत्रण कक्ष (१०७७ / १०७० / ११२) यांच्या अधिकृत सूचना पाळा. पूर ओसरल्यावर पाणी उकळून प्या.', 'मौसम विभाग व जिला नियंत्रण कक्ष (1077 / 1070 / 112) के निर्देशों का पालन करें। बाढ़ के बाद पानी उबालकर पिएं।', 2, '2026-12-19 07:10:42'),
(38, 3, 'Official Contacts & Advisories', 'अधिकृत संपर्क व सूचना', 'आधिकारिक संपर्क व सलाह', 'contacts', 'Monitor IMD and local District Emergency Operation Centres (DEOC 1077 / SEOC 1070 / ERSS 112). Boil drinking water after floods recede.', 'हवामान विभाग व जिल्हा नियंत्रण कक्ष (१०७७ / १०७० / ११२) यांच्या अधिकृत सूचना पाळा. पूर ओसरल्यावर पाणी उकळून प्या.', 'मौसम विभाग व जिला नियंत्रण कक्ष (1077 / 1070 / 112) के निर्देशों का पालन करें। बाढ़ के बाद पानी उबालकर पिएं।', 2, '2026-12-19 07:10:42'),
(39, 4, 'Prevention & Evacuation Protocol', 'प्रतिबंध व बाहेर पडण्याची पद्धत', 'रोकथाम व निकासी नियम', 'guidelines', 'Keep corridors and staircases clear, test smoke alarms, switch off LPG regulators when idle, crawl low under smoke, and never use elevators during a fire.', 'जिने व मार्ग मोकळे ठेवा, काम झाल्यावर गॅस रेग्युलेटर बंद करा, धुराखाली वाकून बाहेर पडा आणि आगीत लिफ्ट वापरू नका.', 'सीढ़ियां खाली रखें, उपयोग के बाद गैस रेगुलेटर बंद करें, धुएं के नीचे झुककर निकलें और आग में लिफ्ट का उपयोग न करें।', 1, '2026-12-19 07:10:42'),
(40, 5, 'Prevention & Evacuation Protocol', 'प्रतिबंध व बाहेर पडण्याची पद्धत', 'रोकथाम व निकासी नियम', 'guidelines', 'Keep corridors and staircases clear, test smoke alarms, switch off LPG regulators when idle, crawl low under smoke, and never use elevators during a fire.', 'जिने व मार्ग मोकळे ठेवा, काम झाल्यावर गॅस रेग्युलेटर बंद करा, धुराखाली वाकून बाहेर पडा आणि आगीत लिफ्ट वापरू नका.', 'सीढ़ियां खाली रखें, उपयोग के बाद गैस रेगुलेटर बंद करें, धुएं के नीचे झुककर निकलें और आग में लिफ्ट का उपयोग न करें।', 1, '2026-12-19 07:10:42'),
(41, 4, 'Fire Emergency Contacts', 'अग्निशमन आपत्कालीन संपर्क', 'अग्नि आपातकालीन संपर्क', 'contacts', 'Dial 101 for Fire Services or 112 for unified emergency dispatch. Never throw water on oil or live electrical fires.', 'तात्काळ मदतीसाठी १०१ (अग्निशमन) किंवा ११२ डायल करा. तेल किंवा विजेच्या आगीवर पाणी टाकू नका.', 'तुरंत मदद के लिए 101 (फायर) या 112 डायल करें। तेल या चालू बिजली की आग पर पानी न डालें।', 2, '2026-12-19 07:10:42'),
(42, 5, 'Fire Emergency Contacts', 'अग्निशमन आपत्कालीन संपर्क', 'अग्नि आपातकालीन संपर्क', 'contacts', 'Dial 101 for Fire Services or 112 for unified emergency dispatch. Never throw water on oil or live electrical fires.', 'तात्काळ मदतीसाठी १०१ (अग्निशमन) किंवा ११२ डायल करा. तेल किंवा विजेच्या आगीवर पाणी टाकू नका.', 'तुरंत मदद के लिए 101 (फायर) या 112 डायल करें। तेल या चालू बिजली की आग पर पानी न डालें।', 2, '2026-12-19 07:10:42'),
(43, 6, 'Traffic & Pedestrian Discipline', 'वाहतूक व पादचारी शिस्त', 'यातायात व पैदल यात्री अनुशासन', 'guidelines', 'Wear BIS-certified helmets and seatbelts, obey speed limits, avoid mobile phones while driving, and use footpaths and zebra crossings.', 'हेल्मेट व सीटबेल्ट वापरा, वेग मर्यादा पाळा, गाडी चालवताना मोबाईल टाळा आणि पादचाऱ्यांनी झेब्रा क्रॉसिंग वापरावे.', 'हेलमेट व सीटबेल्ट पहनें, गति सीमा का पालन करें, ड्राइविंग के समय मोबाइल न चलाएं और जेब्रा क्रॉसिंग का उपयोग करें।', 1, '2026-12-19 07:10:42'),
(44, 7, 'Traffic & Pedestrian Discipline', 'वाहतूक व पादचारी शिस्त', 'यातायात व पैदल यात्री अनुशासन', 'guidelines', 'Wear BIS-certified helmets and seatbelts, obey speed limits, avoid mobile phones while driving, and use footpaths and zebra crossings.', 'हेल्मेट व सीटबेल्ट वापरा, वेग मर्यादा पाळा, गाडी चालवताना मोबाईल टाळा आणि पादचाऱ्यांनी झेब्रा क्रॉसिंग वापरावे.', 'हेलमेट व सीटबेल्ट पहनें, गति सीमा का पालन करें, ड्राइविंग के समय मोबाइल न चलाएं और जेब्रा क्रॉसिंग का उपयोग करें।', 1, '2026-12-19 07:10:42'),
(45, 8, 'Traffic & Pedestrian Discipline', 'वाहतूक व पादचारी शिस्त', 'यातायात व पैदल यात्री अनुशासन', 'guidelines', 'Wear BIS-certified helmets and seatbelts, obey speed limits, avoid mobile phones while driving, and use footpaths and zebra crossings.', 'हेल्मेट व सीटबेल्ट वापरा, वेग मर्यादा पाळा, गाडी चालवताना मोबाईल टाळा आणि पादचाऱ्यांनी झेब्रा क्रॉसिंग वापरावे.', 'हेलमेट व सीटबेल्ट पहनें, गति सीमा का पालन करें, ड्राइविंग के समय मोबाइल न चलाएं और जेब्रा क्रॉसिंग का उपयोग करें।', 1, '2026-12-19 07:10:42'),
(46, 6, 'Crash Response & Helplines', 'अपघात मदत व हेल्पलाइन', 'दुर्घटना सहायता व हेल्पलाइन', 'contacts', 'In road emergencies dial 112 (Emergency), 108 (Ambulance), or 1033 (National Highway Helpline). Good Samaritans assisting victims are legally protected.', 'रस्ते अपघातात ११२, १०८ (रुग्णवाहिका) किंवा १०३३ (महामार्ग हेल्पलाइन) वर संपर्क साधा.', 'सड़क दुर्घटना में 112, 108 (एम्बुलेंस) या 1033 (राजमार्ग हेल्पलाइन) पर कॉल करें। मददगार नागरिकों को कानूनी संरक्षण है।', 2, '2026-12-19 07:10:42'),
(47, 7, 'Crash Response & Helplines', 'अपघात मदत व हेल्पलाइन', 'दुर्घटना सहायता व हेल्पलाइन', 'contacts', 'In road emergencies dial 112 (Emergency), 108 (Ambulance), or 1033 (National Highway Helpline). Good Samaritans assisting victims are legally protected.', 'रस्ते अपघातात ११२, १०८ (रुग्णवाहिका) किंवा १०३३ (महामार्ग हेल्पलाइन) वर संपर्क साधा.', 'सड़क दुर्घटना में 112, 108 (एम्बुलेंस) या 1033 (राजमार्ग हेल्पलाइन) पर कॉल करें। मददगार नागरिकों को कानूनी संरक्षण है।', 2, '2026-12-19 07:10:42'),
(48, 8, 'Crash Response & Helplines', 'अपघात मदत व हेल्पलाइन', 'दुर्घटना सहायता व हेल्पलाइन', 'contacts', 'In road emergencies dial 112 (Emergency), 108 (Ambulance), or 1033 (National Highway Helpline). Good Samaritans assisting victims are legally protected.', 'रस्ते अपघातात ११२, १०८ (रुग्णवाहिका) किंवा १०३३ (महामार्ग हेल्पलाइन) वर संपर्क साधा.', 'सड़क दुर्घटना में 112, 108 (एम्बुलेंस) या 1033 (राजमार्ग हेल्पलाइन) पर कॉल करें। मददगार नागरिकों को कानूनी संरक्षण है।', 2, '2026-12-19 07:10:42'),
(49, 9, 'Government Support Mechanisms', 'शासकीय मदत यंत्रणा', 'सरकारी सहायता तंत्र', 'guidelines', 'Mission Shakti integrates One Stop Centres (OSCs) and the 24x7 Women Helpline 181 with ERSS 112 to provide medical, police, legal, and shelter assistance.', 'मिशन शक्ती अंतर्गत सखी वन स्टॉप सेंटर आणि २४ तास १८१ महिला हेल्पलाइनद्वारे वैद्यकीय, पोलीस, कायदेशीर व निवारा मदत मिळते.', 'मिशन शक्ति के अंतर्गत वन स्टॉप सेंटर और 24x7 महिला हेल्पलाइन 181 द्वारा चिकित्सा, पुलिस, कानूनी व आश्रय सहायता दी जाती है।', 1, '2026-12-19 07:10:42'),
(50, 10, 'Government Support Mechanisms', 'शासकीय मदत यंत्रणा', 'सरकारी सहायता तंत्र', 'guidelines', 'Mission Shakti integrates One Stop Centres (OSCs) and the 24x7 Women Helpline 181 with ERSS 112 to provide medical, police, legal, and shelter assistance.', 'मिशन शक्ती अंतर्गत सखी वन स्टॉप सेंटर आणि २४ तास १८१ महिला हेल्पलाइनद्वारे वैद्यकीय, पोलीस, कायदेशीर व निवारा मदत मिळते.', 'मिशन शक्ति के अंतर्गत वन स्टॉप सेंटर और 24x7 महिला हेल्पलाइन 181 द्वारा चिकित्सा, पुलिस, कानूनी व आश्रय सहायता दी जाती है।', 1, '2026-12-19 07:10:42'),
(51, 9, 'Verified Women Helplines', 'अधिकृत महिला हेल्पलाइन', 'सत्यापित महिला हेल्पलाइन', 'contacts', 'Dial 181 (24x7 Women Helpline) or 112 (Emergency Response Support System) for immediate help.', 'तातडीच्या मदतीसाठी १८१ (महिला हेल्पलाइन) किंवा ११२ डायल करा.', 'तत्काल सहायता के लिए 181 (महिला हेल्पलाइन) या 112 डायल करें।', 2, '2026-12-19 07:10:42'),
(52, 10, 'Verified Women Helplines', 'अधिकृत महिला हेल्पलाइन', 'सत्यापित महिला हेल्पलाइन', 'contacts', 'Dial 181 (24x7 Women Helpline) or 112 (Emergency Response Support System) for immediate help.', 'तातडीच्या मदतीसाठी १८१ (महिला हेल्पलाइन) किंवा ११२ डायल करा.', 'तत्काल सहायता के लिए 181 (महिला हेल्पलाइन) या 112 डायल करें।', 2, '2026-12-19 07:10:42'),
(53, 11, 'Child Protection Guidance', 'बाल संरक्षण मार्गदर्शन', 'बाल संरक्षण मार्गदर्शन', 'guidelines', 'Report child distress, missing children, abandonment, or abuse immediately; ensure safe supervision at home, school, and transit.', 'संकटातील, हरवलेल्या किंवा शोषणाचा धोका असलेल्या बालकांची माहिती तात्काळ द्या; घर व शाळेत सुरक्षित वातावरण जपा.', 'संकटग्रस्त, गुमशुदा या शोषण के शिकार बच्चों की सूचना तुरंत दें; घर और स्कूल में सुरक्षित वातावरण सुनिश्चित करें।', 1, '2026-12-19 07:10:42'),
(54, 12, 'Child Protection Guidance', 'बाल संरक्षण मार्गदर्शन', 'बाल संरक्षण मार्गदर्शन', 'guidelines', 'Report child distress, missing children, abandonment, or abuse immediately; ensure safe supervision at home, school, and transit.', 'संकटातील, हरवलेल्या किंवा शोषणाचा धोका असलेल्या बालकांची माहिती तात्काळ द्या; घर व शाळेत सुरक्षित वातावरण जपा.', 'संकटग्रस्त, गुमशुदा या शोषण के शिकार बच्चों की सूचना तुरंत दें; घर और स्कूल में सुरक्षित वातावरण सुनिश्चित करें।', 1, '2026-12-19 07:10:42'),
(55, 11, '24x7 Child Helpline', '२४ तास चाइल्ड हेल्पलाइन', '24x7 चाइल्ड हेल्पलाइन', 'contacts', 'Dial 1098 (24x7 Toll-Free Child Helpline) or 112 (ERSS) for immediate rescue, shelter, and care coordination.', 'तात्काळ मदतीसाठी १०९८ (मोफत चाइल्ड हेल्पलाइन) किंवा ११२ वर संपर्क साधा.', 'तुरंत बचाव और सहायता के लिए 1098 (चाइल्ड हेल्पलाइन) या 112 डायल करें।', 2, '2026-12-19 07:10:42'),
(56, 12, '24x7 Child Helpline', '२४ तास चाइल्ड हेल्पलाइन', '24x7 चाइल्ड हेल्पलाइन', 'contacts', 'Dial 1098 (24x7 Toll-Free Child Helpline) or 112 (ERSS) for immediate rescue, shelter, and care coordination.', 'तात्काळ मदतीसाठी १०९८ (मोफत चाइल्ड हेल्पलाइन) किंवा ११२ वर संपर्क साधा.', 'तुरंत बचाव और सहायता के लिए 1098 (चाइल्ड हेल्पलाइन) या 112 डायल करें।', 2, '2026-12-19 07:10:42'),
(57, 13, '72-Hour Emergency Kit & Family Plan', '७२ तासांचे किट व कौटुंबिक आराखडा', '72 घंटे की किट व पारिवारिक योजना', 'guidelines', 'Pack drinking water, non-perishable food, medicines, first-aid, torch, spare batteries, power bank, cash, and copies of IDs. Agree on two family meeting points.', 'पिण्याचे पाणी, कोरडे अन्न, औषधे, प्रथमोपचार, टॉर्च, पॉवर बँक आणि कागदपत्रांच्या प्रती तयार ठेवा. सुरक्षित भेटीची दोन ठिकाणे ठरवा.', 'पेयजल, सूखा भोजन, दवाइयां, प्राथमिक चिकित्सा, टॉर्च, पावर बैंक व दस्तावेजों की प्रतियां रखें। परिवार के दो सुरक्षित मिलन स्थल तय करें।', 1, '2026-12-19 07:10:42'),
(58, 14, '72-Hour Emergency Kit & Family Plan', '७२ तासांचे किट व कौटुंबिक आराखडा', '72 घंटे की किट व पारिवारिक योजना', 'guidelines', 'Pack drinking water, non-perishable food, medicines, first-aid, torch, spare batteries, power bank, cash, and copies of IDs. Agree on two family meeting points.', 'पिण्याचे पाणी, कोरडे अन्न, औषधे, प्रथमोपचार, टॉर्च, पॉवर बँक आणि कागदपत्रांच्या प्रती तयार ठेवा. सुरक्षित भेटीची दोन ठिकाणे ठरवा.', 'पेयजल, सूखा भोजन, दवाइयां, प्राथमिक चिकित्सा, टॉर्च, पावर बैंक व दस्तावेजों की प्रतियां रखें। परिवार के दो सुरक्षित मिलन स्थल तय करें।', 1, '2026-12-19 07:10:42'),
(59, 13, 'Preparedness Notice', 'सज्जता सूचना', 'तैयारी सूचना', 'notice', 'Review your family kit every six months, rotate water and medicines before expiry, and verify local shelter routes.', 'दर सहा महिन्यांनी आपत्कालीन किटची तपासणी करा व मुदत संपण्यापूर्वी औषधे व पाणी बदला.', 'हर छह महीने में किट की जांच करें, समय से पहले दवाइयां व पानी बदलें और निकटतम राहत शिविर मार्ग जानें।', 2, '2026-12-19 07:10:42'),
(60, 14, 'Preparedness Notice', 'सज्जता सूचना', 'तैयारी सूचना', 'notice', 'Review your family kit every six months, rotate water and medicines before expiry, and verify local shelter routes.', 'दर सहा महिन्यांनी आपत्कालीन किटची तपासणी करा व मुदत संपण्यापूर्वी औषधे व पाणी बदला.', 'हर छह महीने में किट की जांच करें, समय से पहले दवाइयां व पानी बदलें और निकटतम राहत शिविर मार्ग जानें।', 2, '2026-12-19 07:10:42'),
(61, 15, 'Official National & State Helplines', 'अधिकृत राष्ट्रीय व राज्य हेल्पलाइन', 'आधिकारिक राष्ट्रीय व राज्य हेल्पलाइन', 'contacts', '112: Unified Emergency | 100: Police | 101: Fire | 108: Ambulance | 181: Women Helpline | 1098: Child Helpline | 1070: State Disaster Control | 1077: District Control | 1033: Highway Helpline.', '११२: एकत्रित मदत | १००: पोलीस | १०१: अग्निशमन | १०८: रुग्णवाहिका | १८१: महिला | १०९८: बालक | १०७०: राज्य नियंत्रण | १०७७: जिल्हा नियंत्रण | १०३३: महामार्ग.', '112: एकीकृत आपात | 100: पुलिस | 101: फायर | 108: एम्बुलेंस | 181: महिला | 1098: चाइल्ड | 1070: राज्य नियंत्रण | 1077: जिला नियंत्रण | 1033: राजमार्ग।', 1, '2026-12-19 07:10:42'),
(62, 16, 'Official National & State Helplines', 'अधिकृत राष्ट्रीय व राज्य हेल्पलाइन', 'आधिकारिक राष्ट्रीय व राज्य हेल्पलाइन', 'contacts', '112: Unified Emergency | 100: Police | 101: Fire | 108: Ambulance | 181: Women Helpline | 1098: Child Helpline | 1070: State Disaster Control | 1077: District Control | 1033: Highway Helpline.', '११२: एकत्रित मदत | १००: पोलीस | १०१: अग्निशमन | १०८: रुग्णवाहिका | १८१: महिला | १०९८: बालक | १०७०: राज्य नियंत्रण | १०७७: जिल्हा नियंत्रण | १०३३: महामार्ग.', '112: एकीकृत आपात | 100: पुलिस | 101: फायर | 108: एम्बुलेंस | 181: महिला | 1098: चाइल्ड | 1070: राज्य नियंत्रण | 1077: जिला नियंत्रण | 1033: राजमार्ग।', 1, '2026-12-19 07:10:42'),
(63, 15, 'Responsible Calling Etiquette', 'जबाबदार संपर्क सूचना', 'जिम्मेदार कॉलिंग दिशानिर्देश', 'notice', 'State your exact location, landmark, nature of emergency, and number of affected people clearly; keep lines free from non-emergency calls.', 'कॉल करताना अचूक ठिकाण, खूण, आपत्तीचे स्वरूप आणि बाधित व्यक्तींची संख्या स्पष्ट सांगा; अनावश्यक कॉल टाळा.', 'कॉल करते समय सटीक स्थान, पहचान चिन्ह, घटना का प्रकार और प्रभावित लोगों की संख्या स्पष्ट बताएं; अनावश्यक कॉल न करें।', 2, '2026-12-19 07:10:42'),
(64, 16, 'Responsible Calling Etiquette', 'जबाबदार संपर्क सूचना', 'जिम्मेदार कॉलिंग दिशानिर्देश', 'notice', 'State your exact location, landmark, nature of emergency, and number of affected people clearly; keep lines free from non-emergency calls.', 'कॉल करताना अचूक ठिकाण, खूण, आपत्तीचे स्वरूप आणि बाधित व्यक्तींची संख्या स्पष्ट सांगा; अनावश्यक कॉल टाळा.', 'कॉल करते समय सटीक स्थान, पहचान चिन्ह, घटना का प्रकार और प्रभावित लोगों की संख्या स्पष्ट बताएं; अनावश्यक कॉल न करें।', 2, '2026-12-19 07:10:42');

-- --------------------------------------------------------

--
-- Table structure for table `safety_article_sources`
--

CREATE TABLE `safety_article_sources` (
  `id` int(11) NOT NULL,
  `article_id` int(11) NOT NULL,
  `source_id` int(11) NOT NULL,
  `reference_url` varchar(500) NOT NULL,
  `reference_title` varchar(220) NOT NULL,
  `reference_date` date DEFAULT NULL,
  `verification_status` enum('PENDING','VERIFIED','REJECTED') NOT NULL DEFAULT 'PENDING',
  `verified_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `safety_article_sources`
--

INSERT INTO `safety_article_sources` (`id`, `article_id`, `source_id`, `reference_url`, `reference_title`, `reference_date`, `verification_status`, `verified_by`, `created_at`) VALUES
(1, 1, 1, 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'Maharashtra SDMA Flood Preparedness Do\'s & Don\'ts', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(2, 2, 1, 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'Maharashtra SDMA Flood Preparedness Do\'s & Don\'ts', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(3, 3, 1, 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'Maharashtra SDMA Flood Preparedness Do\'s & Don\'ts', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(4, 1, 2, 'https://dgfscdhg.gov.in/floods', 'DGFSCDHG Official Flood Safety Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(5, 2, 2, 'https://dgfscdhg.gov.in/floods', 'DGFSCDHG Official Flood Safety Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(6, 3, 2, 'https://dgfscdhg.gov.in/floods', 'DGFSCDHG Official Flood Safety Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(7, 4, 2, 'https://dgfscdhg.gov.in/floods', 'Directorate General Fire Services Public Safety Portal', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(8, 5, 2, 'https://dgfscdhg.gov.in/floods', 'Directorate General Fire Services Public Safety Portal', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(9, 4, 7, 'https://nidm.gov.in/', 'NIDM Fire & Disaster Risk Reduction Resources', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(10, 5, 7, 'https://nidm.gov.in/', 'NIDM Fire & Disaster Risk Reduction Resources', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(11, 6, 3, 'https://morth.gov.in/road-safety-guidelines', 'Ministry of Road Transport & Highways Road Safety Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(12, 7, 3, 'https://morth.gov.in/road-safety-guidelines', 'Ministry of Road Transport & Highways Road Safety Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(13, 8, 3, 'https://morth.gov.in/road-safety-guidelines', 'Ministry of Road Transport & Highways Road Safety Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(14, 9, 4, 'https://www.wcd.gov.in/public/women/help', 'MWCD Women Help & 181 Helpline Information', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(15, 10, 4, 'https://www.wcd.gov.in/public/women/help', 'MWCD Women Help & 181 Helpline Information', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(16, 9, 6, 'https://missionshakti.wcd.gov.in/', 'Mission Shakti (Sambal / One Stop Centre) Portal', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(17, 10, 6, 'https://missionshakti.wcd.gov.in/', 'Mission Shakti (Sambal / One Stop Centre) Portal', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(18, 11, 5, 'https://www.wcd.gov.in/child/child-helpline', 'MWCD 24x7 Child Helpline 1098 Portal', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(19, 12, 5, 'https://www.wcd.gov.in/child/child-helpline', 'MWCD 24x7 Child Helpline 1098 Portal', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(20, 13, 7, 'https://nidm.gov.in/', 'NIDM National Disaster Preparedness Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(21, 14, 7, 'https://nidm.gov.in/', 'NIDM National Disaster Preparedness Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(22, 13, 1, 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'Maharashtra SDMA Household Preparedness Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(23, 14, 1, 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'Maharashtra SDMA Household Preparedness Guidelines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(24, 15, 1, 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'Maharashtra SDMA State & District Helplines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(25, 16, 1, 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'Maharashtra SDMA State & District Helplines', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(26, 15, 4, 'https://www.wcd.gov.in/public/women/help', 'MWCD Emergency Helpline Directory', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52'),
(27, 16, 4, 'https://www.wcd.gov.in/public/women/help', 'MWCD Emergency Helpline Directory', '2026-12-18', 'VERIFIED', NULL, '2026-12-18 07:45:52');

-- --------------------------------------------------------

--
-- Table structure for table `safety_article_views`
--

CREATE TABLE `safety_article_views` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `guest_session_id` varchar(80) DEFAULT NULL,
  `article_id` int(11) NOT NULL,
  `viewed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `safety_article_views`
--

INSERT INTO `safety_article_views` (`id`, `user_id`, `guest_session_id`, `article_id`, `viewed_at`) VALUES
(2, 17, NULL, 13, '2026-12-19 06:51:30'),
(4, 17, NULL, 3, '2026-12-19 07:22:49'),
(5, 17, NULL, 15, '2026-12-19 07:26:21'),
(6, 17, NULL, 12, '2026-12-19 07:26:39'),
(7, 17, NULL, 15, '2026-12-19 07:26:47'),
(8, 17, NULL, 3, '2026-12-19 07:27:16'),
(9, 17, NULL, 3, '2026-12-19 07:59:52'),
(10, 17, NULL, 3, '2026-12-19 07:59:56'),
(11, 17, NULL, 14, '2026-12-19 08:00:09'),
(12, 17, NULL, 3, '2026-12-19 08:03:06'),
(13, 17, NULL, 6, '2026-12-19 13:35:56'),
(14, 17, NULL, 16, '2026-12-20 14:14:43'),
(15, 18, NULL, 3, '2026-12-21 04:05:49');

-- --------------------------------------------------------

--
-- Table structure for table `safety_bookmarks`
--

CREATE TABLE `safety_bookmarks` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `article_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `safety_categories`
--

CREATE TABLE `safety_categories` (
  `id` int(11) NOT NULL,
  `name` varchar(120) NOT NULL,
  `name_mr` varchar(140) DEFAULT NULL,
  `name_hi` varchar(140) DEFAULT NULL,
  `slug` varchar(80) NOT NULL,
  `description` text DEFAULT NULL,
  `description_mr` text DEFAULT NULL,
  `description_hi` text DEFAULT NULL,
  `icon` varchar(64) NOT NULL,
  `display_order` int(11) NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `safety_categories`
--

INSERT INTO `safety_categories` (`id`, `name`, `name_mr`, `name_hi`, `slug`, `description`, `description_mr`, `description_hi`, `icon`, `display_order`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Flood Safety', 'पूर सुरक्षा', 'बाढ़ सुरक्षा', 'flood-safety', 'Preparedness, evacuation, and post-flood health & electrical safety guidance.', 'पूरपूर्व तयारी, स्थलांतर आणि पूरानंतरची आरोग्य व वीज सुरक्षा मार्गदर्शन.', 'बाढ़ से पहले तैयारी, निकासी और बाढ़ के बाद स्वास्थ्य व बिजली सुरक्षा मार्गदर्शन।', 'waves', 1, 1, '2026-12-18 07:45:51', '2026-12-19 07:10:42'),
(2, 'Fire Safety', 'अग्नि सुरक्षा', 'अग्नि सुरक्षा', 'fire-safety', 'Fire prevention practices, smoke evacuation steps, and emergency response rules.', 'आग प्रतिबंधक उपाय, धुरातून बाहेर पडण्याची पद्धत आणि तातडीची सुरक्षा नियम.', 'आग से बचाव के उपाय, धुएं से निकासी और आपातकालीन प्रतिक्रिया नियम।', 'flame', 2, 1, '2026-12-18 07:45:51', '2026-12-19 07:10:42'),
(3, 'Road Safety', 'रस्ता सुरक्षा', 'सड़क सुरक्षा', 'road-safety', 'Traffic rules, pedestrian protection, and road accident emergency awareness.', 'वाहतूक नियम, पादचारी सुरक्षा आणि रस्ते अपघात प्रतिबंधक जागरूकता.', 'यातायात नियम, पैदल यात्री सुरक्षा और सड़क दुर्घटना जागरूकता।', 'road', 3, 1, '2026-12-18 07:45:51', '2026-12-19 07:10:42'),
(4, 'Women Safety', 'महिला सुरक्षा', 'महिला सुरक्षा', 'women-safety', 'Official women support services, 181 helpline, One Stop Centres, and safety rights.', 'शासकीय महिला मदत सेवा, १८१ हेल्पलाइन, सखी वन स्टॉप सेंटर आणि सुरक्षा हक्क.', 'सरकारी महिला सहायता सेवाएं, 181 हेल्पलाइन, वन स्टॉप सेंटर और सुरक्षा अधिकार।', 'shield_women', 4, 1, '2026-12-18 07:45:51', '2026-12-19 07:10:42'),
(5, 'Child Safety', 'बाल सुरक्षा', 'बाल सुरक्षा', 'child-safety', 'Child protection awareness, 1098 Child Helpline, and safe environment guidance.', 'बाल संरक्षण जागरूकता, १०९८ चाइल्ड हेल्पलाइन आणि सुरक्षित बालपण मार्गदर्शन.', 'बाल संरक्षण जागरूकता, 1098 चाइल्ड हेल्पलाइन और सुरक्षित परिवेश मार्गदर्शन।', 'child_care', 5, 1, '2026-12-18 07:45:51', '2026-12-19 07:10:42'),
(6, 'Disaster Preparedness', 'आपत्ती सज्जता', 'आपदा तैयारी', 'disaster-preparedness', 'Emergency survival kits, family communication plans, and community readiness.', 'आपत्कालीन किट तयारी, कौटुंबिक संपर्क आराखडा आणि समुदाय सज्जता.', 'आपातकालीन किट तैयारी, पारिवारिक संपर्क योजना और सामुदायिक तैयारी।', 'kit_medical', 6, 1, '2026-12-18 07:45:51', '2026-12-19 07:10:42'),
(7, 'Emergency Guidelines', 'आपत्कालीन मार्गदर्शक सूचना', 'आपातकालीन दिशानिर्देश', 'emergency-guidelines', 'How to use verified national and state emergency helplines like 112, 101, 108, 1070.', '११२, १०१, १०८, १०७० यांसारख्या अधिकृत आपत्कालीन हेल्पलाइनचा योग्य वापर.', '112, 101, 108, 1070 जैसी सत्यापित राष्ट्रीय और राज्य हेल्पलाइन का सही उपयोग।', 'phone_emergency', 7, 1, '2026-12-18 07:45:51', '2026-12-19 07:10:42');

-- --------------------------------------------------------

--
-- Table structure for table `safety_guidelines`
--

CREATE TABLE `safety_guidelines` (
  `id` int(11) NOT NULL,
  `article_id` int(11) NOT NULL,
  `section_id` int(11) DEFAULT NULL,
  `guideline_text` text NOT NULL,
  `guideline_text_mr` text DEFAULT NULL,
  `guideline_text_hi` text DEFAULT NULL,
  `guideline_type` enum('do','dont','precaution','notice','contact') NOT NULL DEFAULT 'do',
  `display_order` int(11) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `safety_guidelines`
--

INSERT INTO `safety_guidelines` (`id`, `article_id`, `section_id`, `guideline_text`, `guideline_text_mr`, `guideline_text_hi`, `guideline_type`, `display_order`, `created_at`) VALUES
(33, 1, NULL, 'Move valuables, grains, and vital documents to higher shelves or upper floors.', 'महत्त्वाची कागदपत्रे व साहित्य उंच जागी सुरक्षित ठेवा.', 'जरूरी दस्तावेज व सामान ऊपरी स्थान पर सुरक्षित रखें।', 'do', 1, '2026-12-19 07:10:42'),
(34, 2, NULL, 'Move valuables, grains, and vital documents to higher shelves or upper floors.', 'महत्त्वाची कागदपत्रे व साहित्य उंच जागी सुरक्षित ठेवा.', 'जरूरी दस्तावेज व सामान ऊपरी स्थान पर सुरक्षित रखें।', 'do', 1, '2026-12-19 07:10:42'),
(35, 3, NULL, 'Move valuables, grains, and vital documents to higher shelves or upper floors.', 'महत्त्वाची कागदपत्रे व साहित्य उंच जागी सुरक्षित ठेवा.', 'जरूरी दस्तावेज व सामान ऊपरी स्थान पर सुरक्षित रखें।', 'do', 1, '2026-12-19 07:10:42'),
(36, 1, NULL, 'Never walk, swim, or drive through fast-moving or unknown floodwater.', 'वेगाने वाहणाऱ्या पाण्यात पायी चालू किंवा वाहन नेऊ नका.', 'तेज बहते पानी में पैदल न चलें और न ही वाहन चलाएं।', 'dont', 2, '2026-12-19 07:10:42'),
(37, 2, NULL, 'Never walk, swim, or drive through fast-moving or unknown floodwater.', 'वेगाने वाहणाऱ्या पाण्यात पायी चालू किंवा वाहन नेऊ नका.', 'तेज बहते पानी में पैदल न चलें और न ही वाहन चलाएं।', 'dont', 2, '2026-12-19 07:10:42'),
(38, 3, NULL, 'Never walk, swim, or drive through fast-moving or unknown floodwater.', 'वेगाने वाहणाऱ्या पाण्यात पायी चालू किंवा वाहन नेऊ नका.', 'तेज बहते पानी में पैदल न चलें और न ही वाहन चलाएं।', 'dont', 2, '2026-12-19 07:10:42'),
(39, 4, NULL, 'Crawl low under smoke and evacuate via enclosed staircases.', 'धुराखाली वाकून चाला आणि जिन्यानेच बाहेर पडा.', 'धुएं के नीचे झुककर चलें और सीढ़ियों से बाहर निकलें।', 'do', 1, '2026-12-19 07:10:42'),
(40, 5, NULL, 'Crawl low under smoke and evacuate via enclosed staircases.', 'धुराखाली वाकून चाला आणि जिन्यानेच बाहेर पडा.', 'धुएं के नीचे झुककर चलें और सीढ़ियों से बाहर निकलें।', 'do', 1, '2026-12-19 07:10:42'),
(41, 4, NULL, 'Never use elevators or throw water on oil or live electrical fires.', 'आगीत लिफ्ट वापरू नका आणि तेल किंवा विजेच्या आगीवर पाणी टाकू नका.', 'आग में लिफ्ट न लें और तेल या बिजली की आग पर पानी न डालें।', 'dont', 2, '2026-12-19 07:10:42'),
(42, 5, NULL, 'Never use elevators or throw water on oil or live electrical fires.', 'आगीत लिफ्ट वापरू नका आणि तेल किंवा विजेच्या आगीवर पाणी टाकू नका.', 'आग में लिफ्ट न लें और तेल या बिजली की आग पर पानी न डालें।', 'dont', 2, '2026-12-19 07:10:42'),
(43, 6, NULL, 'Always wear a helmet or seatbelt and use pedestrian zebra crossings.', 'नेहमी हेल्मेट किंवा सीटबेल्ट वापरा आणि झेब्रा क्रॉसिंगवरून रस्ता ओलांडा.', 'हमेशा हेलमेट या सीटबेल्ट पहनें और जेब्रा क्रॉसिंग का उपयोग करें।', 'do', 1, '2026-12-19 07:10:42'),
(44, 7, NULL, 'Always wear a helmet or seatbelt and use pedestrian zebra crossings.', 'नेहमी हेल्मेट किंवा सीटबेल्ट वापरा आणि झेब्रा क्रॉसिंगवरून रस्ता ओलांडा.', 'हमेशा हेलमेट या सीटबेल्ट पहनें और जेब्रा क्रॉसिंग का उपयोग करें।', 'do', 1, '2026-12-19 07:10:42'),
(45, 8, NULL, 'Always wear a helmet or seatbelt and use pedestrian zebra crossings.', 'नेहमी हेल्मेट किंवा सीटबेल्ट वापरा आणि झेब्रा क्रॉसिंगवरून रस्ता ओलांडा.', 'हमेशा हेलमेट या सीटबेल्ट पहनें और जेब्रा क्रॉसिंग का उपयोग करें।', 'do', 1, '2026-12-19 07:10:42'),
(46, 6, NULL, 'Never drive distracted, overspeed, or drive wrong-way on highways.', 'गाडी चालवताना मोबाईल वापरू नका किंवा उलट्या दिशेने जाऊ नका.', 'वाहन चलाते समय मोबाइल न चलाएं, तेज गति या गलत दिशा से बचें।', 'dont', 2, '2026-12-19 07:10:42'),
(47, 7, NULL, 'Never drive distracted, overspeed, or drive wrong-way on highways.', 'गाडी चालवताना मोबाईल वापरू नका किंवा उलट्या दिशेने जाऊ नका.', 'वाहन चलाते समय मोबाइल न चलाएं, तेज गति या गलत दिशा से बचें।', 'dont', 2, '2026-12-19 07:10:42'),
(48, 8, NULL, 'Never drive distracted, overspeed, or drive wrong-way on highways.', 'गाडी चालवताना मोबाईल वापरू नका किंवा उलट्या दिशेने जाऊ नका.', 'वाहन चलाते समय मोबाइल न चलाएं, तेज गति या गलत दिशा से बचें।', 'dont', 2, '2026-12-19 07:10:42'),
(49, 9, NULL, 'Dial 181 (Women Helpline) or 112 (Emergency) for immediate assistance and One Stop Centre referral.', 'तातडीच्या मदतीसाठी १८१ (महिला हेल्पलाइन) किंवा ११२ वर संपर्क साधा.', 'तत्काल सहायता के लिए 181 (महिला हेल्पलाइन) या 112 पर कॉल करें।', 'contact', 1, '2026-12-19 07:10:42'),
(50, 10, NULL, 'Dial 181 (Women Helpline) or 112 (Emergency) for immediate assistance and One Stop Centre referral.', 'तातडीच्या मदतीसाठी १८१ (महिला हेल्पलाइन) किंवा ११२ वर संपर्क साधा.', 'तत्काल सहायता के लिए 181 (महिला हेल्पलाइन) या 112 पर कॉल करें।', 'contact', 1, '2026-12-19 07:10:42'),
(51, 9, NULL, 'Keep emergency numbers on speed dial and share live transit updates with trusted contacts.', 'आपत्कालीन क्रमांक स्पीड डायलवर ठेवा आणि प्रवासाची माहिती विश्वासू व्यक्तींना कळवा.', 'आपातकालीन नंबर स्पीड डायल में रखें और विश्वसनीय लोगों से यात्रा जानकारी साझा करें।', 'do', 2, '2026-12-19 07:10:42'),
(52, 10, NULL, 'Keep emergency numbers on speed dial and share live transit updates with trusted contacts.', 'आपत्कालीन क्रमांक स्पीड डायलवर ठेवा आणि प्रवासाची माहिती विश्वासू व्यक्तींना कळवा.', 'आपातकालीन नंबर स्पीड डायल में रखें और विश्वसनीय लोगों से यात्रा जानकारी साझा करें।', 'do', 2, '2026-12-19 07:10:42'),
(53, 11, NULL, 'Dial 1098 (24x7 Toll-Free Child Helpline) or 112 to report any child in distress.', 'संकटातील बालकांच्या मदतीसाठी १०९८ (चाइल्ड हेल्पलाइन) किंवा ११२ डायल करा.', 'संकट में फंसे बच्चे की मदद हेतु 1098 (चाइल्ड हेल्पलाइन) या 112 डायल करें।', 'contact', 1, '2026-12-19 07:10:42'),
(54, 12, NULL, 'Dial 1098 (24x7 Toll-Free Child Helpline) or 112 to report any child in distress.', 'संकटातील बालकांच्या मदतीसाठी १०९८ (चाइल्ड हेल्पलाइन) किंवा ११२ डायल करा.', 'संकट में फंसे बच्चे की मदद हेतु 1098 (चाइल्ड हेल्पलाइन) या 112 डायल करें।', 'contact', 1, '2026-12-19 07:10:42'),
(55, 11, NULL, 'Teach children their full name, parents\' phone numbers, and how to seek help from uniformed officials.', 'मुलांना त्यांचे पूर्ण नाव, पालकांचा क्रमांक आणि अधिकृत मदतीबाबत शिकवा.', 'बच्चों को उनका पूरा नाम, माता-पिता का नंबर और सुरक्षित मदद लेना सिखाएं।', 'do', 2, '2026-12-19 07:10:42'),
(56, 12, NULL, 'Teach children their full name, parents\' phone numbers, and how to seek help from uniformed officials.', 'मुलांना त्यांचे पूर्ण नाव, पालकांचा क्रमांक आणि अधिकृत मदतीबाबत शिकवा.', 'बच्चों को उनका पूरा नाम, माता-पिता का नंबर और सुरक्षित मदद लेना सिखाएं।', 'do', 2, '2026-12-19 07:10:42'),
(57, 13, NULL, 'Maintain a 72-hour Go-Bag with water, dry food, medicines, torch, and ID copies.', 'पाणी, कोरडे अन्न, औषधे, टॉर्च आणि कागदपत्रांसह ७२ तासांचे किट तयार ठेवा.', 'पानी, सूखा भोजन, दवाइयां, टॉर्च व दस्तावेजों की 72 घंटे की किट तैयार रखें।', 'do', 1, '2026-12-19 07:10:42'),
(58, 14, NULL, 'Maintain a 72-hour Go-Bag with water, dry food, medicines, torch, and ID copies.', 'पाणी, कोरडे अन्न, औषधे, टॉर्च आणि कागदपत्रांसह ७२ तासांचे किट तयार ठेवा.', 'पानी, सूखा भोजन, दवाइयां, टॉर्च व दस्तावेजों की 72 घंटे की किट तैयार रखें।', 'do', 1, '2026-12-19 07:10:42'),
(59, 13, NULL, 'Know how to shut off your home\'s main electrical breaker and LPG gas valve safely.', 'घरातील मुख्य वीज स्विच व गॅस व्हॉल्व्ह सुरक्षितपणे बंद करण्याची पद्धत जाणून घ्या.', 'घर का मुख्य बिजली स्विच और गैस वाल्व सुरक्षित रूप से बंद करना सीखें।', 'precaution', 2, '2026-12-19 07:10:42'),
(60, 14, NULL, 'Know how to shut off your home\'s main electrical breaker and LPG gas valve safely.', 'घरातील मुख्य वीज स्विच व गॅस व्हॉल्व्ह सुरक्षितपणे बंद करण्याची पद्धत जाणून घ्या.', 'घर का मुख्य बिजली स्विच और गैस वाल्व सुरक्षित रूप से बंद करना सीखें।', 'precaution', 2, '2026-12-19 07:10:42'),
(61, 15, NULL, 'Dial 112 for unified Police, Fire, and Ambulance dispatch; 1070 / 1077 for Disaster Control Rooms.', 'एकत्रित मदतीसाठी ११२ आणि आपत्ती नियंत्रण कक्षासाठी १०७० / १०७७ डायल करा.', 'एकीकृत सहायता के लिए 112 और आपदा नियंत्रण कक्ष के लिए 1070 / 1077 डायल करें।', 'contact', 1, '2026-12-19 07:10:42'),
(62, 16, NULL, 'Dial 112 for unified Police, Fire, and Ambulance dispatch; 1070 / 1077 for Disaster Control Rooms.', 'एकत्रित मदतीसाठी ११२ आणि आपत्ती नियंत्रण कक्षासाठी १०७० / १०७७ डायल करा.', 'एकीकृत सहायता के लिए 112 और आपदा नियंत्रण कक्ष के लिए 1070 / 1077 डायल करें।', 'contact', 1, '2026-12-19 07:10:42'),
(63, 15, NULL, 'Do not forward unverified rumors or crowd emergency access routes.', 'खात्री नसलेल्या अफवा पसरवू नका आणि मदत मार्गांवर गर्दी करू नका.', 'असत्यापित अफवाहें न फैलाएं और राहत मार्गों पर भीड़ न लगाएं।', 'dont', 2, '2026-12-19 07:10:42'),
(64, 16, NULL, 'Do not forward unverified rumors or crowd emergency access routes.', 'खात्री नसलेल्या अफवा पसरवू नका आणि मदत मार्गांवर गर्दी करू नका.', 'असत्यापित अफवाहें न फैलाएं और राहत मार्गों पर भीड़ न लगाएं।', 'dont', 2, '2026-12-19 07:10:42');

-- --------------------------------------------------------

--
-- Table structure for table `safety_media`
--

CREATE TABLE `safety_media` (
  `id` int(11) NOT NULL,
  `article_id` int(11) NOT NULL,
  `media_url` varchar(500) NOT NULL,
  `media_type` enum('image','infographic','document','video') NOT NULL DEFAULT 'image',
  `caption` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `safety_publication_logs`
--

CREATE TABLE `safety_publication_logs` (
  `id` int(11) NOT NULL,
  `article_id` int(11) NOT NULL,
  `action` varchar(64) NOT NULL,
  `performed_by` int(11) DEFAULT NULL,
  `previous_status` varchar(32) DEFAULT NULL,
  `new_status` varchar(32) NOT NULL,
  `remarks` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `safety_sources`
--

CREATE TABLE `safety_sources` (
  `id` int(11) NOT NULL,
  `source_name` varchar(180) NOT NULL,
  `organization` varchar(200) NOT NULL,
  `source_url` varchar(500) NOT NULL,
  `source_type` enum('GOVERNMENT_OFFICIAL','VERIFIED_REFERENCE','EDITORIAL_EDUCATIONAL') NOT NULL DEFAULT 'GOVERNMENT_OFFICIAL',
  `is_official` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `safety_sources`
--

INSERT INTO `safety_sources` (`id`, `source_name`, `organization`, `source_url`, `source_type`, `is_official`, `created_at`) VALUES
(1, 'MSDMA Do\'s and Don\'ts Portal', 'Maharashtra State Disaster Management Authority (MSDMA)', 'https://sdma.maharashtra.gov.in/en/dos-and-donts/', 'GOVERNMENT_OFFICIAL', 1, '2026-12-18 07:45:52'),
(2, 'DGFSCDHG Floods & Fire Guidelines', 'Directorate General Fire Services, Civil Defence & Home Guards (MHA)', 'https://dgfscdhg.gov.in/floods', 'GOVERNMENT_OFFICIAL', 1, '2026-12-18 07:45:52'),
(3, 'MoRTH Road Safety Guidelines', 'Ministry of Road Transport and Highways (MoRTH)', 'https://morth.gov.in/road-safety-guidelines', 'GOVERNMENT_OFFICIAL', 1, '2026-12-18 07:45:52'),
(4, 'MWCD Women Help & Support', 'Ministry of Women and Child Development (MWCD)', 'https://www.wcd.gov.in/public/women/help', 'GOVERNMENT_OFFICIAL', 1, '2026-12-18 07:45:52'),
(5, 'MWCD Child Helpline 1098', 'Ministry of Women and Child Development (MWCD)', 'https://www.wcd.gov.in/child/child-helpline', 'GOVERNMENT_OFFICIAL', 1, '2026-12-18 07:45:52'),
(6, 'Mission Shakti Official Portal', 'Ministry of Women and Child Development – Mission Shakti', 'https://missionshakti.wcd.gov.in/', 'GOVERNMENT_OFFICIAL', 1, '2026-12-18 07:45:52'),
(7, 'NIDM Disaster Preparedness Portal', 'National Institute of Disaster Management (NIDM)', 'https://nidm.gov.in/', 'GOVERNMENT_OFFICIAL', 1, '2026-12-18 07:45:52');

-- --------------------------------------------------------

--
-- Table structure for table `saved_emergency_alerts`
--

CREATE TABLE `saved_emergency_alerts` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `alert_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `saved_government_information`
--

CREATE TABLE `saved_government_information` (
  `saved_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `information_id` int(11) NOT NULL,
  `saved_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `supported_languages`
--

CREATE TABLE `supported_languages` (
  `id` int(11) NOT NULL,
  `code` varchar(10) NOT NULL,
  `name` varchar(50) NOT NULL,
  `native_name` varchar(50) NOT NULL,
  `display_order` int(11) NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `supported_languages`
--

INSERT INTO `supported_languages` (`id`, `code`, `name`, `native_name`, `display_order`, `is_active`) VALUES
(1, 'en', 'English', 'English', 1, 1),
(2, 'mr', 'Marathi', '├á┬ñ┬«├á┬ñ┬░├á┬ñ┬¥├á┬ñ┬á├á┬ÑÔé¼', 2, 1),
(3, 'hi', 'Hindi', '├á┬ñ┬╣├á┬ñ┬┐├á┬ñÔÇÜ├á┬ñ┬ª├á┬ÑÔé¼', 3, 1);

-- --------------------------------------------------------

--
-- Table structure for table `support_categories`
--

CREATE TABLE `support_categories` (
  `id` int(11) NOT NULL,
  `slug` varchar(60) NOT NULL,
  `name` varchar(80) NOT NULL,
  `name_mr` varchar(100) DEFAULT NULL,
  `name_hi` varchar(100) DEFAULT NULL,
  `display_order` int(11) NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `support_categories`
--

INSERT INTO `support_categories` (`id`, `slug`, `name`, `name_mr`, `name_hi`, `display_order`, `is_active`) VALUES
(1, 'account-issue', 'Account Issue', '├á┬ñÔÇô├á┬ñ┬¥├á┬ñ┬ñ├á┬ÑÔÇí ├á┬ñ┬©├á┬ñ┬«├á┬ñ┬©├á┬Ñ┬ì├á┬ñ┬»├á┬ñ┬¥', '├á┬ñÔÇô├á┬ñ┬¥├á┬ñ┬ñ├á┬ñ┬¥ ├á┬ñ┬©├á┬ñ┬«├á┬ñ┬©├á┬Ñ┬ì├á┬ñ┬»├á┬ñ┬¥', 1, 1),
(2, 'login-problem', 'Login Problem', '├á┬ñ┬▓├á┬ÑÔÇ░├á┬ñÔÇö├á┬ñ┬┐├á┬ñ┬¿ ├á┬ñÔÇª├á┬ñ┬í├á┬ñ┼í├á┬ñ┬ú', '├á┬ñ┬▓├á┬ÑÔÇ░├á┬ñÔÇö├á┬ñ┬┐├á┬ñ┬¿ ├á┬ñ┬©├á┬ñ┬«├á┬ñ┬©├á┬Ñ┬ì├á┬ñ┬»├á┬ñ┬¥', 2, 1),
(3, 'app-technical-issue', 'App Technical Issue', '├á┬ñ┬ñ├á┬ñ┬¥├á┬ñÔÇÜ├á┬ñ┬ñ├á┬Ñ┬ì├á┬ñ┬░├á┬ñ┬┐├á┬ñÔÇó ├á┬ñÔÇª├á┬ñ┬í├á┬ñ┼í├á┬ñ┬ú', '├á┬ñ┬ñ├á┬ñÔÇó├á┬ñ┬¿├á┬ÑÔé¼├á┬ñÔÇó├á┬ÑÔé¼ ├á┬ñ┬©├á┬ñ┬«├á┬ñ┬©├á┬Ñ┬ì├á┬ñ┬»├á┬ñ┬¥', 3, 1),
(4, 'notification-problem', 'Notification Problem', '├á┬ñ┬©├á┬ÑÔÇÜ├á┬ñ┼í├á┬ñ┬¿├á┬ñ┬¥ ├á┬ñÔÇª├á┬ñ┬í├á┬ñ┼í├á┬ñ┬ú', '├á┬ñ┬©├á┬ÑÔÇÜ├á┬ñ┼í├á┬ñ┬¿├á┬ñ┬¥ ├á┬ñ┬©├á┬ñ┬«├á┬ñ┬©├á┬Ñ┬ì├á┬ñ┬»├á┬ñ┬¥', 4, 1),
(5, 'other', 'Other', '├á┬ñÔÇí├á┬ñ┬ñ├á┬ñ┬░', '├á┬ñÔÇª├á┬ñ┬¿├á┬Ñ┬ì├á┬ñ┬»', 5, 1);

-- --------------------------------------------------------

--
-- Table structure for table `support_tickets`
--

CREATE TABLE `support_tickets` (
  `id` int(11) NOT NULL,
  `ticket_number` varchar(32) NOT NULL,
  `user_id` int(11) NOT NULL,
  `subject` varchar(180) NOT NULL,
  `category` varchar(60) NOT NULL,
  `message` text NOT NULL,
  `status` enum('OPEN','IN_PROGRESS','RESOLVED','CLOSED') NOT NULL DEFAULT 'OPEN',
  `admin_response` text DEFAULT NULL,
  `responded_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `support_tickets`
--

INSERT INTO `support_tickets` (`id`, `ticket_number`, `user_id`, `subject`, `category`, `message`, `status`, `admin_response`, `responded_by`, `created_at`, `updated_at`) VALUES
(2, 'JAT-20261218-163429', 12, 'Hii', 'Login Problem', 'Fghvghukm cfyuikknb', 'OPEN', NULL, NULL, '2026-12-18 09:45:30', '2026-12-18 09:45:30');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `mobile` varchar(15) GENERATED ALWAYS AS (`phone`) VIRTUAL,
  `phone` varchar(15) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `password_hash` varchar(255) GENERATED ALWAYS AS (`password`) VIRTUAL,
  `role` enum('USER','CITIZEN','ADMIN','VERIFIER') NOT NULL DEFAULT 'CITIZEN',
  `preferred_language` varchar(20) NOT NULL DEFAULT 'en',
  `profile_photo` varchar(500) DEFAULT NULL,
  `profile_picture` varchar(255) DEFAULT NULL,
  `account_status` enum('active','suspended','disabled') NOT NULL DEFAULT 'active',
  `email_verified` tinyint(1) NOT NULL DEFAULT 0,
  `mobile_verified` tinyint(1) NOT NULL DEFAULT 0,
  `terms_accepted_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `last_login` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `full_name`, `email`, `phone`, `password`, `role`, `preferred_language`, `profile_photo`, `profile_picture`, `account_status`, `email_verified`, `mobile_verified`, `terms_accepted_at`, `created_at`, `updated_at`, `last_login`) VALUES
(1, 'Test User', 'testuser@gmail.com', '9876543210', '$2y$10$jFw.aAx/a7iUREjlmcb/OO36hpEvaWcC/s8rzQvggO69MTwCZ4jo2', 'ADMIN', 'en', NULL, NULL, 'active', 0, 0, NULL, '2026-12-16 06:02:12', '2026-12-21 09:55:47', NULL),
(2, 'Radha Sharma', 'r@gmail.com', '7350543210', '$2y$10$27x/9C4VzAHNwHNE.dBioemtRNurSMB4M6/hq83jxzMHNU/T0ZQsS', 'USER', 'en', NULL, NULL, 'active', 0, 0, NULL, '2026-12-16 06:15:09', '2026-12-19 08:23:36', NULL),
(9, 'Riya Mane', 'riya@gmail.com', '8596859685', '$2y$10$rtmSy9rRvze.mEEDdSt8YOqHjQo/oe8ITSsWNkEZeukz4w3LxJBzq', 'USER', 'en', NULL, NULL, 'active', 0, 0, '2026-12-16 17:01:45', '2026-12-16 17:01:45', '2026-12-16 17:02:17', '2026-12-16 17:02:17'),
(11, 'Sanvi Naik', 's@gmail.com', '8585857474', '$2y$10$mUJPvbrE7zjup5F0VQvg4u9qJDFYER.uSdAVVJKCTLE/NiUtpiNMe', 'USER', 'en', NULL, NULL, 'active', 0, 0, '2026-12-17 11:08:52', '2026-12-17 11:08:52', '2026-12-17 11:09:10', '2026-12-17 11:09:10'),
(12, 'Era Rane', 'e@gmail.com', '7474858596', '$2y$10$/xxAJ0ZUhog0V6c95YmU0eS0i.COICBT8JvAZt4rrguWn/Sdm6k4K', 'USER', 'mr', 'uploads/profile_photos/avatar_12_70c69a6b370812ddc39ffee2.jpg', 'uploads/profile_photos/avatar_12_70c69a6b370812ddc39ffee2.jpg', 'active', 0, 0, '2026-12-17 14:17:30', '2026-12-17 14:17:30', '2026-12-19 09:52:57', '2026-12-17 14:17:38'),
(17, 'Gargi Sane', 'g@gmail.com', '8585525252', '$2y$10$KyXNZXjfvlZlCd6rPdhDUOCt4lyvPZFwaQ7P5Qj3QlA5giZYTDwmS', 'CITIZEN', 'en', 'uploads/profile/profile_17_48422a5e159cd4c9ae9c7c6a.jpg', 'uploads/profile/profile_17_48422a5e159cd4c9ae9c7c6a.jpg', 'active', 0, 0, '2026-12-18 14:38:14', '2026-12-18 14:38:14', '2026-12-22 18:54:30', '2026-12-22 18:54:30'),
(18, 'Tanvi Patil', 't@gmail.com', '7474525263', '$2y$10$fbCbIFFVZnQt6wEdeEQEV.fpQhEdnsiynDhgcSfnmgsNCVadYM86.', 'CITIZEN', 'en', NULL, NULL, 'active', 0, 0, '2026-12-21 03:54:02', '2026-12-21 03:54:02', '2026-12-21 03:54:09', '2026-12-21 03:54:09'),
(19, 'Urfi Javed', 'u@gmail.com', '8563635252', '$2y$10$Rn/UU6EVKoqDwSAlQjblY.MtKZQGi0QCvK5CZQBgfyf.JUl0UYGzK', 'CITIZEN', 'mr', NULL, NULL, 'active', 0, 0, '2026-12-21 07:05:14', '2026-12-21 07:05:14', '2026-12-21 07:06:02', '2026-12-21 07:05:26'),
(23, 'MLA Admin Name', 'admin@example.com', '9876474747', '$2y$10$PASTE_REAL_HASH_HERE', 'ADMIN', 'mr', NULL, NULL, 'active', 1, 0, '2026-12-21 14:02:25', '2026-12-21 08:32:25', '2026-12-21 08:32:41', NULL),
(24, 'Siya Jadhav', 'siya@gmail.com', '7422222210', '$2y$10$nAAaauL5APiJppPWpfcgb.BobzkvneFSoII3w.KtKuPgXpPzl2UTO', 'CITIZEN', 'mr', NULL, NULL, 'active', 0, 0, '2026-12-21 08:49:32', '2026-12-21 08:49:32', '2026-12-21 08:49:38', '2026-12-21 08:49:38');

-- --------------------------------------------------------

--
-- Table structure for table `user_alert_reads`
--

CREATE TABLE `user_alert_reads` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `alert_id` int(11) NOT NULL,
  `read_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user_devices`
--

CREATE TABLE `user_devices` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `device_token` varchar(255) NOT NULL,
  `device_platform` varchar(30) NOT NULL DEFAULT 'android',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_seen_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user_notification_settings`
--

CREATE TABLE `user_notification_settings` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `emergency_alerts` tinyint(1) NOT NULL DEFAULT 1,
  `critical_alerts` tinyint(1) NOT NULL DEFAULT 1,
  `public_safety_updates` tinyint(1) NOT NULL DEFAULT 1,
  `nearby_notifications` tinyint(1) NOT NULL DEFAULT 1,
  `general_announcements` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_notification_settings`
--

INSERT INTO `user_notification_settings` (`id`, `user_id`, `emergency_alerts`, `critical_alerts`, `public_safety_updates`, `nearby_notifications`, `general_announcements`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 1, 1, 0, '2026-12-18 09:31:24', '2026-12-18 09:31:24'),
(2, 2, 1, 1, 1, 1, 0, '2026-12-18 09:31:24', '2026-12-19 08:24:33'),
(3, 9, 1, 1, 1, 1, 0, '2026-12-18 09:31:24', '2026-12-18 09:31:24'),
(4, 11, 1, 1, 1, 1, 0, '2026-12-18 09:31:24', '2026-12-18 09:31:24'),
(5, 12, 1, 1, 1, 1, 0, '2026-12-18 09:31:24', '2026-12-18 09:31:24'),
(71, 17, 1, 1, 1, 1, 0, '2026-12-18 14:38:14', '2026-12-19 09:45:59'),
(223, 18, 1, 1, 1, 1, 0, '2026-12-21 03:54:02', '2026-12-21 03:54:02'),
(224, 19, 1, 1, 1, 1, 0, '2026-12-21 07:05:14', '2026-12-21 07:05:14'),
(229, 24, 1, 1, 1, 1, 0, '2026-12-21 08:49:32', '2026-12-21 08:49:32');

-- --------------------------------------------------------

--
-- Table structure for table `user_preferences`
--

CREATE TABLE `user_preferences` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `language` varchar(10) NOT NULL DEFAULT 'en',
  `location_enabled` tinyint(1) NOT NULL DEFAULT 0,
  `selected_district` varchar(120) DEFAULT NULL,
  `selected_taluka` varchar(120) DEFAULT NULL,
  `selected_village` varchar(120) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_preferences`
--

INSERT INTO `user_preferences` (`id`, `user_id`, `language`, `location_enabled`, `selected_district`, `selected_taluka`, `selected_village`, `created_at`, `updated_at`) VALUES
(1, 1, 'en', 0, NULL, NULL, NULL, '2026-12-18 09:31:24', '2026-12-18 09:31:24'),
(2, 2, 'en', 0, NULL, NULL, NULL, '2026-12-18 09:31:24', '2026-12-19 08:24:33'),
(3, 9, 'en', 0, NULL, NULL, NULL, '2026-12-18 09:31:24', '2026-12-18 09:31:24'),
(4, 11, 'en', 0, NULL, NULL, NULL, '2026-12-18 09:31:24', '2026-12-18 09:31:24'),
(5, 12, 'mr', 0, NULL, NULL, NULL, '2026-12-18 09:31:24', '2026-12-18 09:51:02'),
(71, 17, 'en', 0, '4 districts of Maharashtra', 'karaveer', 'balinga', '2026-12-18 14:38:14', '2026-12-19 10:39:23'),
(223, 18, 'en', 0, NULL, NULL, NULL, '2026-12-21 03:54:02', '2026-12-21 03:54:02'),
(224, 19, 'mr', 0, NULL, NULL, NULL, '2026-12-21 07:05:14', '2026-12-21 07:06:02'),
(229, 24, 'mr', 0, NULL, NULL, NULL, '2026-12-21 08:49:32', '2026-12-21 08:49:32');

-- --------------------------------------------------------

--
-- Table structure for table `user_sessions`
--

CREATE TABLE `user_sessions` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_used_at` datetime DEFAULT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `device_info` varchar(150) DEFAULT NULL,
  `remember_me` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_sessions`
--

INSERT INTO `user_sessions` (`id`, `user_id`, `token_hash`, `expires_at`, `created_at`, `last_used_at`, `revoked_at`, `device_info`, `remember_me`) VALUES
(3, 9, 'c9b6437a7c14a553a992ae3f2e12a47df3dbaade6292263276a9bbb94791caaf', '2027-01-15 17:02:17', '2026-12-16 17:02:17', '2026-12-16 17:02:25', '2026-12-16 17:02:25', 'Android', 1),
(5, 11, '758470c8250f6f562ae1730a0c91f888090a5a0a7ed02571165706bb1b5a5396', '2027-01-16 11:09:10', '2026-12-17 11:09:10', '2026-12-17 11:21:32', '2026-12-17 11:21:32', 'Android', 1),
(6, 12, 'aade12f79ad46562d02fd0ad7c73589baed4d75dcc8076a2e30d7bbcec9f1d5e', '2027-01-16 14:17:38', '2026-12-17 14:17:38', '2026-12-18 09:51:29', NULL, 'Android', 1),
(11, 17, 'f6a0772f24cdf4510ad815ef26cd6aa30f4a8686da4d395f2782136e42e548be', '2027-01-17 14:38:27', '2026-12-18 14:38:27', '2026-12-18 15:55:24', '2026-12-18 15:55:24', 'Android', 1),
(12, 17, '5fabdf2f9bed64fd75043321e064262d4d73288e44efc4e4968ad6edad160d92', '2027-01-17 15:55:50', '2026-12-18 15:55:50', '2026-12-18 16:02:08', NULL, 'Android', 1),
(16, 17, '56bbac840fde43bd10b6da837f1b9941ad388338ebe9be4ab7ab5970abfa420d', '2027-01-18 04:22:11', '2026-12-19 04:22:11', '2026-12-19 09:52:47', '2026-12-19 09:52:47', 'Android', 1),
(19, 17, '9baac3edde1b4d850ca80b289a90d8bf24efe74ddea077a2c1f32df13e86138a', '2027-01-18 10:10:52', '2026-12-19 10:10:52', '2026-12-19 10:44:22', NULL, 'Android', 1),
(21, 17, '0ba794716c010b03e1166d5402c29f7ac0a99b09e48f041796b426b2d6648be9', '2027-01-18 11:09:38', '2026-12-19 11:09:38', '2026-12-21 03:52:10', '2026-12-21 03:52:10', 'Android', 1),
(22, 18, '29c6b0504bd625db3b65e888976574584c7258179321a26c9f960c818a804456', '2027-01-20 03:54:09', '2026-12-21 03:54:09', '2026-12-21 07:04:14', '2026-12-21 07:04:14', 'Android', 1),
(23, 19, '1b0452234c68146cba3b8a848e6e6511aef34f0557309049d9239bfcaed1e2a1', '2027-01-20 07:05:26', '2026-12-21 07:05:26', '2026-12-21 08:27:51', '2026-12-21 08:27:51', 'Android', 1),
(24, 24, '9064168caa527e1a4d3d600c20179870ce34873bad41dc700711bcc77d1126f5', '2027-01-20 08:49:38', '2026-12-21 08:49:38', '2026-12-21 08:49:39', NULL, 'Android', 1),
(25, 17, '7fe7db34a2f8babf4277b1a3e9ddea771aec1e7f574dbd47bf9d9a758c6df8b5', '2027-01-21 06:19:17', '2026-12-22 06:19:17', NULL, NULL, 'Android', 1),
(26, 17, 'cf5c036dd2d421f1a6d8ca47bf986ec9ee650d105c3348007f234b47660f0c67', '2027-01-21 06:49:38', '2026-12-22 06:49:38', '2026-12-22 06:51:15', NULL, 'Android', 1),
(27, 17, 'c614752c300ad9ea1893484d251956f01889bfae6729cf7fc53075c64addfa2f', '2026-12-22 21:36:28', '2026-12-22 09:36:28', '2026-12-22 10:06:47', NULL, 'Android', 0),
(28, 17, '4cefdfe75e627ce4fec71a38cbfded7be70fbc00ee1c1af02cc550a12a7650d6', '2026-12-22 22:07:26', '2026-12-22 10:07:26', '2026-12-22 10:07:27', NULL, 'Android', 0),
(29, 17, 'c9cace73cf63d33a762121d4f26927800d2283a73cd7f331988cb5790ff33f1b', '2026-12-22 22:25:25', '2026-12-22 10:25:25', '2026-12-22 10:38:47', NULL, 'Android', 0),
(30, 17, '0a437e6e77a55369fa22124c61e9a2a4268cc5e12064d1e962dddde913776911', '2026-12-22 22:39:02', '2026-12-22 10:39:02', '2026-12-22 10:39:08', NULL, 'Android', 0),
(31, 17, '6b1dbf39acdd4b502cf56e4dca1c11196e5deded1e0248010ffc3f39ce983ec2', '2026-12-22 22:45:55', '2026-12-22 10:45:55', '2026-12-22 10:56:43', NULL, 'Android', 0),
(32, 17, '36d6ed8e09925bb7287b558c9e9ab2de535597a4ce82440de385abc6e1df04e2', '2026-12-22 22:57:25', '2026-12-22 10:57:25', '2026-12-22 10:59:48', NULL, 'Android', 0),
(33, 17, 'feeb789de5c7a2612430e8fac9fe1b51d82d9ff2a320df93b377c1f5bca2fe1c', '2026-12-22 23:13:21', '2026-12-22 11:13:21', '2026-12-22 11:19:41', NULL, 'Android', 0),
(34, 17, '099e0cfbb39c6bc927eb4565d930a213de072c1ee0db013e698124ff2a5881d0', '2026-12-22 23:21:31', '2026-12-22 11:21:31', '2026-12-22 11:21:32', NULL, 'Android', 0),
(35, 17, 'd44d544abad07d491c924852c1c44fc4b2bee9a03d224a5a6ae1a62398da615f', '2026-12-23 02:02:34', '2026-12-22 14:02:34', '2026-12-22 14:02:42', NULL, 'Android', 0),
(36, 17, 'a596687105de4076bca8a803f5a9076ef76ac07f2daeff50b2c298728297dd1f', '2026-12-23 02:05:11', '2026-12-22 14:05:11', '2026-12-22 14:21:20', NULL, 'Android', 0),
(37, 17, 'dc8071a299ae07a2d3dce1e85d27b6a10773e22d37a2df80a03e7e3970e17565', '2026-12-23 02:21:59', '2026-12-22 14:21:59', '2026-12-22 14:34:55', NULL, 'Android', 0),
(38, 17, 'f228938c34b2992284b22b6d54e29dfbf8a99f96b1501ef7e02b61d2bb1d697b', '2026-12-23 02:36:13', '2026-12-22 14:36:13', '2026-12-22 14:36:14', NULL, 'Android', 0),
(39, 17, 'a06ef3cff16344f3a7899c68128b79cc909715c32b2f69c00842848acdb456a2', '2026-12-23 02:40:45', '2026-12-22 14:40:45', '2026-12-22 14:52:03', NULL, 'Android', 0),
(40, 17, '894ed31d46ec42a640aca9dc4d77216a8b770bdb57daf9d1e5599b4d8f54bea2', '2026-12-23 02:52:41', '2026-12-22 14:52:41', '2026-12-22 15:07:00', NULL, 'Android', 0),
(41, 17, 'f90435ebd03c40061090ade6b4ec6ef9793fffddb27a1f1c50240353057492ff', '2026-12-23 03:15:46', '2026-12-22 15:15:46', '2026-12-22 15:26:08', NULL, 'Android', 0),
(42, 17, '5210f7d7f0833a378ad1ae034f5c20a39e8cd88c3298ad0246391fcd9d719996', '2026-12-23 03:26:42', '2026-12-22 15:26:42', '2026-12-22 15:30:50', NULL, 'Android', 0),
(43, 17, 'afe3be0d0052a4ba866a2753455d8f01a9374e83c07105dd019d78922cedbf73', '2026-12-23 05:27:53', '2026-12-22 17:27:53', '2026-12-22 17:52:33', NULL, 'Android', 0),
(44, 17, '474128603af8ae7e48be6dbebb33598ebbcdcbc61cee9a5fc48c2b710feebf75', '2026-12-23 05:39:45', '2026-12-22 17:39:45', '2026-12-22 17:42:08', NULL, 'Android', 0),
(45, 17, 'aee2693e1bd57e2ecb88589139a7cb38995b086d947fec6303a3238ee3cedb48', '2026-12-23 05:53:11', '2026-12-22 17:53:11', '2026-12-22 17:57:09', NULL, 'Android', 0),
(46, 17, 'ead392a48a0ef250a6e76dfec19f08dd93379a48fe4679f6d93df3e78005f7e4', '2026-12-23 05:57:43', '2026-12-22 17:57:43', '2026-12-22 18:11:15', NULL, 'Android', 0),
(47, 17, '8275cdcf2f600528db8e037c48d3fe7073617c4fe2806b86af856507100746ac', '2026-12-23 06:11:40', '2026-12-22 18:11:40', '2026-12-22 18:11:41', NULL, 'Android', 0),
(48, 17, '3c8e77b5c6d8fdb38abd9d35f2887fc568601933ad5bf6756b60300e882c6012', '2026-12-23 06:34:02', '2026-12-22 18:34:02', '2026-12-22 18:54:01', NULL, 'Android', 0),
(49, 17, 'd791f9416ee93cc9d582d17019465ca950ca9acd49cf762d4c670efae4ebb14b', '2026-12-23 06:54:30', '2026-12-22 18:54:30', '2026-12-22 18:55:09', NULL, 'Android', 0);

-- --------------------------------------------------------

--
-- Table structure for table `user_tokens`
--

CREATE TABLE `user_tokens` (
  `token_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_used_at` datetime DEFAULT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `device_info` varchar(150) DEFAULT NULL,
  `remember_me` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `verification_records`
--

CREATE TABLE `verification_records` (
  `verification_id` int(10) UNSIGNED NOT NULL,
  `report_id` int(10) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL,
  `decision` varchar(50) NOT NULL,
  `notes` text NOT NULL,
  `rejection_reason` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `verification_records`
--

INSERT INTO `verification_records` (`verification_id`, `report_id`, `admin_id`, `decision`, `notes`, `rejection_reason`, `created_at`) VALUES
(1, 6, 1, 'REJECTED', 'Report rejected by admin.', 'Insufficient evidence', '2026-12-17 14:19:18'),
(2, 7, 1, 'APPROVED', 'Report verified and approved by admin.', '', '2026-12-21 22:13:33'),
(3, 14, 1, 'REJECTED', 'Report rejected by admin.', 'no main/evidence image uploaded', '2026-12-22 23:24:09'),
(4, 20, 1, 'APPROVED', 'Report verified and approved by admin.', '', '2026-12-22 23:28:26');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `ai_analysis`
--
ALTER TABLE `ai_analysis`
  ADD PRIMARY KEY (`analysis_id`),
  ADD KEY `report_id` (`report_id`);

--
-- Indexes for table `alerts`
--
ALTER TABLE `alerts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `source_report_id` (`source_report_id`),
  ADD KEY `idx_alerts_public_feed` (`status`,`verification_status`,`is_active`,`published_at`),
  ADD KEY `idx_alerts_category` (`category`),
  ADD KEY `idx_alerts_coords` (`latitude`,`longitude`);

--
-- Indexes for table `alert_approval_logs`
--
ALTER TABLE `alert_approval_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_aal_alert_id` (`alert_id`),
  ADD KEY `idx_aal_approved_by` (`approved_by`),
  ADD KEY `idx_aal_approved_at` (`approved_at`);

--
-- Indexes for table `alert_instructions`
--
ALTER TABLE `alert_instructions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ai_instruction_code` (`instruction_code`),
  ADD KEY `idx_ai_alert_approved` (`alert_id`,`is_approved`,`language_code`,`display_order`),
  ADD KEY `idx_ai_category_approved` (`category_id`,`is_approved`,`language_code`,`display_order`);

--
-- Indexes for table `alert_notifications`
--
ALTER TABLE `alert_notifications`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_an_notification_code` (`notification_code`),
  ADD KEY `idx_an_alert_id` (`alert_id`),
  ADD KEY `idx_an_category_id` (`category_id`),
  ADD KEY `idx_an_demo_active` (`is_demo`,`is_active`,`created_at`);

--
-- Indexes for table `alert_source_references`
--
ALTER TABLE `alert_source_references`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_asr_reference_code` (`reference_code`),
  ADD KEY `idx_asr_alert_id` (`alert_id`),
  ADD KEY `idx_asr_source_id` (`source_id`),
  ADD KEY `fk_asr_verified_by` (`verified_by`);

--
-- Indexes for table `alert_verification_logs`
--
ALTER TABLE `alert_verification_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_avl_alert_id` (`alert_id`),
  ADD KEY `idx_avl_verified_by` (`verified_by`),
  ADD KEY `idx_avl_verified_at` (`verified_at`),
  ADD KEY `fk_avl_source_reference` (`source_reference_id`);

--
-- Indexes for table `app_content_pages`
--
ALTER TABLE `app_content_pages`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_content_slug_lang` (`slug`,`language`),
  ADD KEY `idx_content_status` (`status`),
  ADD KEY `fk_content_updated_by` (`updated_by`);

--
-- Indexes for table `auth_rate_limits`
--
ALTER TABLE `auth_rate_limits`
  ADD PRIMARY KEY (`rate_id`),
  ADD UNIQUE KEY `uniq_ip_endpoint` (`ip_address`,`endpoint`);

--
-- Indexes for table `crime_alerts`
--
ALTER TABLE `crime_alerts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_category` (`category`),
  ADD KEY `idx_status` (`verification_status`),
  ADD KEY `idx_expiry` (`expiry_date`),
  ADD KEY `idx_crime_status` (`status`),
  ADD KEY `idx_crime_public_lookup` (`status`,`verification_status`,`expiry_date`),
  ADD KEY `idx_crime_alerts_category_id` (`category_id`),
  ADD KEY `idx_crime_alerts_pub_filter` (`verification_status`,`status`,`expiry_date`);

--
-- Indexes for table `crime_categories`
--
ALTER TABLE `crime_categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `uq_crime_category_en` (`category_name_en`),
  ADD KEY `idx_crime_category_active` (`is_active`);

--
-- Indexes for table `emergency_alerts`
--
ALTER TABLE `emergency_alerts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_emergency_alerts_code` (`alert_code`),
  ADD UNIQUE KEY `uq_emergency_alerts_slug` (`slug`),
  ADD KEY `idx_ea_public_query` (`verification_status`,`publication_status`,`is_active`,`published_at`),
  ADD KEY `idx_ea_category_severity` (`category_id`,`severity`),
  ADD KEY `idx_ea_valid_until` (`valid_until`),
  ADD KEY `idx_ea_location_id` (`location_id`),
  ADD KEY `idx_ea_source_id` (`source_id`),
  ADD KEY `idx_ea_verified_by` (`verified_by`),
  ADD KEY `idx_ea_created_by` (`created_by`),
  ADD KEY `idx_ea_category_id` (`category_id`),
  ADD KEY `idx_ea_severity` (`severity`),
  ADD KEY `idx_ea_verification_status` (`verification_status`),
  ADD KEY `idx_ea_publication_status` (`publication_status`),
  ADD KEY `idx_ea_published_at` (`published_at`),
  ADD KEY `idx_ea_expires_at` (`expires_at`),
  ADD KEY `idx_ea_created_at` (`created_at`),
  ADD KEY `idx_ea_is_demo` (`is_demo`),
  ADD KEY `idx_ea_public_demo_query` (`verification_status`,`publication_status`,`is_active`,`is_demo`,`published_at`),
  ADD KEY `idx_ea_approval_status` (`approval_status`),
  ADD KEY `idx_ea_approved_by` (`approved_by`),
  ADD KEY `idx_ea_closed_at` (`closed_at`),
  ADD KEY `idx_ea_deleted_at` (`deleted_at`),
  ADD KEY `idx_ea_workflow_public` (`verification_status`,`approval_status`,`publication_status`,`is_active`,`is_demo`,`deleted_at`,`published_at`),
  ADD KEY `fk_ea_closed_by` (`closed_by`);

--
-- Indexes for table `emergency_alert_audit_logs`
--
ALTER TABLE `emergency_alert_audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_eaal_audit_code` (`audit_code`),
  ADD KEY `idx_eaal_alert_id` (`alert_id`),
  ADD KEY `idx_eaal_performed_by` (`performed_by`),
  ADD KEY `idx_eaal_action_created` (`action`,`created_at`);

--
-- Indexes for table `emergency_alert_media`
--
ALTER TABLE `emergency_alert_media`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_eam_alert_id` (`alert_id`);

--
-- Indexes for table `emergency_categories`
--
ALTER TABLE `emergency_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_emergency_categories_slug` (`category_slug`),
  ADD KEY `idx_emergency_categories_active` (`is_active`);

--
-- Indexes for table `emergency_locations`
--
ALTER TABLE `emergency_locations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_emergency_locations_code` (`location_code`),
  ADD KEY `idx_emergency_loc_region` (`state`,`district`,`city`),
  ADD KEY `idx_emergency_loc_coords` (`latitude`,`longitude`),
  ADD KEY `idx_emergency_loc_demo` (`is_demo`);

--
-- Indexes for table `emergency_services`
--
ALTER TABLE `emergency_services`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_services_active_type` (`is_active`,`service_type`),
  ADD KEY `idx_services_coords` (`latitude`,`longitude`);

--
-- Indexes for table `government_categories`
--
ALTER TABLE `government_categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `uq_gov_cat_code` (`category_code`),
  ADD KEY `idx_gov_cat_active_order` (`is_active`,`display_order`);

--
-- Indexes for table `government_information`
--
ALTER TABLE `government_information`
  ADD PRIMARY KEY (`information_id`),
  ADD KEY `idx_gov_info_category` (`category_id`),
  ADD KEY `idx_gov_info_pub_status` (`status`,`verification_status`,`published_date`),
  ADD KEY `idx_gov_info_featured` (`is_featured`,`status`,`verification_status`),
  ADD KEY `idx_gov_info_department` (`department_name`),
  ADD KEY `idx_gov_info_source` (`source_id`),
  ADD KEY `fk_gov_info_created_by` (`created_by`),
  ADD KEY `fk_gov_info_verified_by` (`verified_by`),
  ADD KEY `fk_gov_info_approved_by` (`approved_by`);

--
-- Indexes for table `government_information_audit_logs`
--
ALTER TABLE `government_information_audit_logs`
  ADD PRIMARY KEY (`audit_id`),
  ADD KEY `idx_gov_audit_info` (`information_id`,`created_at`),
  ADD KEY `fk_gov_audit_actor` (`actor_user_id`);

--
-- Indexes for table `government_information_translations`
--
ALTER TABLE `government_information_translations`
  ADD PRIMARY KEY (`translation_id`),
  ADD UNIQUE KEY `uq_gov_trans_info_lang` (`information_id`,`language_code`);

--
-- Indexes for table `image_analysis`
--
ALTER TABLE `image_analysis`
  ADD PRIMARY KEY (`analysis_id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`notification_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `report_id` (`report_id`),
  ADD KEY `idx_notifications_user_read` (`user_id`,`is_read`,`created_at`);

--
-- Indexes for table `official_sources`
--
ALTER TABLE `official_sources`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_official_sources_name` (`organization_name`),
  ADD UNIQUE KEY `uq_official_sources_code` (`source_code`),
  ADD KEY `idx_official_sources_active` (`is_active`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_prt_token_hash` (`token_hash`),
  ADD KEY `idx_prt_user_id` (`user_id`),
  ADD KEY `idx_prt_expires_at` (`expires_at`);

--
-- Indexes for table `reports`
--
ALTER TABLE `reports`
  ADD PRIMARY KEY (`report_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `idx_reports_user_created` (`user_id`,`created_at`),
  ADD KEY `idx_reports_status_created` (`status`,`created_at`);

--
-- Indexes for table `report_evidence`
--
ALTER TABLE `report_evidence`
  ADD PRIMARY KEY (`evidence_id`);

--
-- Indexes for table `safety_articles`
--
ALTER TABLE `safety_articles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_safety_articles_slug` (`slug`),
  ADD KEY `idx_sa_category_status` (`category_id`,`status`,`published_at`),
  ADD KEY `idx_sa_featured_status` (`is_featured`,`status`,`published_at`),
  ADD KEY `idx_sa_updated` (`status`,`updated_at`),
  ADD KEY `idx_sa_created_by` (`created_by`),
  ADD KEY `idx_sa_approved_by` (`approved_by`);
ALTER TABLE `safety_articles` ADD FULLTEXT KEY `ft_sa_search` (`title`,`short_description`,`introduction`);

--
-- Indexes for table `safety_article_sections`
--
ALTER TABLE `safety_article_sections`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sas_article_order` (`article_id`,`display_order`);

--
-- Indexes for table `safety_article_sources`
--
ALTER TABLE `safety_article_sources`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_sasrc_article_source` (`article_id`,`source_id`,`reference_url`(190)),
  ADD KEY `idx_sasrc_article_id` (`article_id`),
  ADD KEY `idx_sasrc_source_id` (`source_id`),
  ADD KEY `idx_sasrc_verified_by` (`verified_by`);

--
-- Indexes for table `safety_article_views`
--
ALTER TABLE `safety_article_views`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sav_article_viewed` (`article_id`,`viewed_at`),
  ADD KEY `idx_sav_user_id` (`user_id`);

--
-- Indexes for table `safety_bookmarks`
--
ALTER TABLE `safety_bookmarks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_safety_bookmark_user_article` (`user_id`,`article_id`),
  ADD KEY `idx_sb_article_id` (`article_id`);

--
-- Indexes for table `safety_categories`
--
ALTER TABLE `safety_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_safety_categories_slug` (`slug`),
  ADD KEY `idx_safety_categories_active_order` (`is_active`,`display_order`);

--
-- Indexes for table `safety_guidelines`
--
ALTER TABLE `safety_guidelines`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sg_article_order` (`article_id`,`display_order`),
  ADD KEY `idx_sg_section_id` (`section_id`);

--
-- Indexes for table `safety_media`
--
ALTER TABLE `safety_media`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sm_article_id` (`article_id`);

--
-- Indexes for table `safety_publication_logs`
--
ALTER TABLE `safety_publication_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_spl_article_id` (`article_id`),
  ADD KEY `idx_spl_performed_by` (`performed_by`);

--
-- Indexes for table `safety_sources`
--
ALTER TABLE `safety_sources`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_safety_sources_name` (`source_name`),
  ADD KEY `idx_safety_sources_type` (`source_type`,`is_official`);

--
-- Indexes for table `saved_emergency_alerts`
--
ALTER TABLE `saved_emergency_alerts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_saved_user_alert` (`user_id`,`alert_id`),
  ADD KEY `idx_sea_alert_id` (`alert_id`);

--
-- Indexes for table `saved_government_information`
--
ALTER TABLE `saved_government_information`
  ADD PRIMARY KEY (`saved_id`),
  ADD UNIQUE KEY `uq_saved_gov_user_info` (`user_id`,`information_id`),
  ADD KEY `idx_saved_gov_user` (`user_id`,`saved_at`),
  ADD KEY `fk_saved_gov_info` (`information_id`);

--
-- Indexes for table `supported_languages`
--
ALTER TABLE `supported_languages`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_lang_code` (`code`);

--
-- Indexes for table `support_categories`
--
ALTER TABLE `support_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_support_cat_slug` (`slug`);

--
-- Indexes for table `support_tickets`
--
ALTER TABLE `support_tickets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_support_ticket_number` (`ticket_number`),
  ADD KEY `idx_support_user_created` (`user_id`,`created_at`),
  ADD KEY `idx_support_status` (`status`),
  ADD KEY `fk_support_ticket_admin` (`responded_by`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `uq_users_phone` (`phone`),
  ADD KEY `idx_users_account_status` (`account_status`);

--
-- Indexes for table `user_alert_reads`
--
ALTER TABLE `user_alert_reads`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_user_alert_read` (`user_id`,`alert_id`),
  ADD KEY `idx_uar_alert_id` (`alert_id`);

--
-- Indexes for table `user_devices`
--
ALTER TABLE `user_devices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_user_device_token` (`user_id`,`device_token`),
  ADD KEY `idx_device_active_platform` (`is_active`,`device_platform`);

--
-- Indexes for table `user_notification_settings`
--
ALTER TABLE `user_notification_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_notif_user_id` (`user_id`);

--
-- Indexes for table `user_preferences`
--
ALTER TABLE `user_preferences`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_pref_user_id` (`user_id`),
  ADD KEY `idx_pref_location` (`location_enabled`,`selected_district`);

--
-- Indexes for table `user_sessions`
--
ALTER TABLE `user_sessions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_user_sessions_token_hash` (`token_hash`),
  ADD KEY `idx_user_sessions_user_id` (`user_id`),
  ADD KEY `idx_user_sessions_expires_at` (`expires_at`);

--
-- Indexes for table `user_tokens`
--
ALTER TABLE `user_tokens`
  ADD PRIMARY KEY (`token_id`),
  ADD UNIQUE KEY `token_hash` (`token_hash`),
  ADD KEY `idx_user_tokens_user_id` (`user_id`),
  ADD KEY `idx_user_tokens_expires_at` (`expires_at`);

--
-- Indexes for table `verification_records`
--
ALTER TABLE `verification_records`
  ADD PRIMARY KEY (`verification_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `ai_analysis`
--
ALTER TABLE `ai_analysis`
  MODIFY `analysis_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `alerts`
--
ALTER TABLE `alerts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `alert_approval_logs`
--
ALTER TABLE `alert_approval_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `alert_instructions`
--
ALTER TABLE `alert_instructions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1446;

--
-- AUTO_INCREMENT for table `alert_notifications`
--
ALTER TABLE `alert_notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=65;

--
-- AUTO_INCREMENT for table `alert_source_references`
--
ALTER TABLE `alert_source_references`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=76;

--
-- AUTO_INCREMENT for table `alert_verification_logs`
--
ALTER TABLE `alert_verification_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `app_content_pages`
--
ALTER TABLE `app_content_pages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `auth_rate_limits`
--
ALTER TABLE `auth_rate_limits`
  MODIFY `rate_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=48;

--
-- AUTO_INCREMENT for table `crime_alerts`
--
ALTER TABLE `crime_alerts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=113;

--
-- AUTO_INCREMENT for table `crime_categories`
--
ALTER TABLE `crime_categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `emergency_alerts`
--
ALTER TABLE `emergency_alerts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=411;

--
-- AUTO_INCREMENT for table `emergency_alert_audit_logs`
--
ALTER TABLE `emergency_alert_audit_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=139;

--
-- AUTO_INCREMENT for table `emergency_alert_media`
--
ALTER TABLE `emergency_alert_media`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `emergency_categories`
--
ALTER TABLE `emergency_categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `emergency_locations`
--
ALTER TABLE `emergency_locations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=146;

--
-- AUTO_INCREMENT for table `emergency_services`
--
ALTER TABLE `emergency_services`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `government_categories`
--
ALTER TABLE `government_categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `government_information`
--
ALTER TABLE `government_information`
  MODIFY `information_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=37;

--
-- AUTO_INCREMENT for table `government_information_audit_logs`
--
ALTER TABLE `government_information_audit_logs`
  MODIFY `audit_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `government_information_translations`
--
ALTER TABLE `government_information_translations`
  MODIFY `translation_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=95;

--
-- AUTO_INCREMENT for table `image_analysis`
--
ALTER TABLE `image_analysis`
  MODIFY `analysis_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `notification_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `official_sources`
--
ALTER TABLE `official_sources`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reports`
--
ALTER TABLE `reports`
  MODIFY `report_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `report_evidence`
--
ALTER TABLE `report_evidence`
  MODIFY `evidence_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `safety_articles`
--
ALTER TABLE `safety_articles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `safety_article_sections`
--
ALTER TABLE `safety_article_sections`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=65;

--
-- AUTO_INCREMENT for table `safety_article_sources`
--
ALTER TABLE `safety_article_sources`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `safety_article_views`
--
ALTER TABLE `safety_article_views`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `safety_bookmarks`
--
ALTER TABLE `safety_bookmarks`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `safety_categories`
--
ALTER TABLE `safety_categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `safety_guidelines`
--
ALTER TABLE `safety_guidelines`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=65;

--
-- AUTO_INCREMENT for table `safety_media`
--
ALTER TABLE `safety_media`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `safety_publication_logs`
--
ALTER TABLE `safety_publication_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `safety_sources`
--
ALTER TABLE `safety_sources`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `saved_emergency_alerts`
--
ALTER TABLE `saved_emergency_alerts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `saved_government_information`
--
ALTER TABLE `saved_government_information`
  MODIFY `saved_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `supported_languages`
--
ALTER TABLE `supported_languages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `support_categories`
--
ALTER TABLE `support_categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `support_tickets`
--
ALTER TABLE `support_tickets`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `user_alert_reads`
--
ALTER TABLE `user_alert_reads`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `user_devices`
--
ALTER TABLE `user_devices`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `user_notification_settings`
--
ALTER TABLE `user_notification_settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=230;

--
-- AUTO_INCREMENT for table `user_preferences`
--
ALTER TABLE `user_preferences`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=230;

--
-- AUTO_INCREMENT for table `user_sessions`
--
ALTER TABLE `user_sessions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=50;

--
-- AUTO_INCREMENT for table `user_tokens`
--
ALTER TABLE `user_tokens`
  MODIFY `token_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `verification_records`
--
ALTER TABLE `verification_records`
  MODIFY `verification_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `ai_analysis`
--
ALTER TABLE `ai_analysis`
  ADD CONSTRAINT `ai_analysis_ibfk_1` FOREIGN KEY (`report_id`) REFERENCES `reports` (`report_id`) ON DELETE CASCADE;

--
-- Constraints for table `alert_approval_logs`
--
ALTER TABLE `alert_approval_logs`
  ADD CONSTRAINT `fk_aal_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_aal_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `alert_instructions`
--
ALTER TABLE `alert_instructions`
  ADD CONSTRAINT `fk_ai_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ai_category` FOREIGN KEY (`category_id`) REFERENCES `emergency_categories` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `alert_notifications`
--
ALTER TABLE `alert_notifications`
  ADD CONSTRAINT `fk_an_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_an_category` FOREIGN KEY (`category_id`) REFERENCES `emergency_categories` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `alert_source_references`
--
ALTER TABLE `alert_source_references`
  ADD CONSTRAINT `fk_asr_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_asr_source` FOREIGN KEY (`source_id`) REFERENCES `official_sources` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_asr_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `alert_verification_logs`
--
ALTER TABLE `alert_verification_logs`
  ADD CONSTRAINT `fk_avl_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_avl_source_reference` FOREIGN KEY (`source_reference_id`) REFERENCES `alert_source_references` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_avl_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `app_content_pages`
--
ALTER TABLE `app_content_pages`
  ADD CONSTRAINT `fk_content_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `crime_alerts`
--
ALTER TABLE `crime_alerts`
  ADD CONSTRAINT `fk_crime_alerts_category` FOREIGN KEY (`category_id`) REFERENCES `crime_categories` (`category_id`) ON UPDATE CASCADE;

--
-- Constraints for table `emergency_alerts`
--
ALTER TABLE `emergency_alerts`
  ADD CONSTRAINT `fk_ea_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ea_category` FOREIGN KEY (`category_id`) REFERENCES `emergency_categories` (`id`),
  ADD CONSTRAINT `fk_ea_closed_by` FOREIGN KEY (`closed_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ea_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ea_location` FOREIGN KEY (`location_id`) REFERENCES `emergency_locations` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ea_source` FOREIGN KEY (`source_id`) REFERENCES `official_sources` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ea_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `emergency_alert_audit_logs`
--
ALTER TABLE `emergency_alert_audit_logs`
  ADD CONSTRAINT `fk_eaal_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_eaal_performed_by` FOREIGN KEY (`performed_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `emergency_alert_media`
--
ALTER TABLE `emergency_alert_media`
  ADD CONSTRAINT `fk_eam_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `government_information`
--
ALTER TABLE `government_information`
  ADD CONSTRAINT `fk_gov_info_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_gov_info_category` FOREIGN KEY (`category_id`) REFERENCES `government_categories` (`category_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_gov_info_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_gov_info_source` FOREIGN KEY (`source_id`) REFERENCES `official_sources` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_gov_info_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `government_information_audit_logs`
--
ALTER TABLE `government_information_audit_logs`
  ADD CONSTRAINT `fk_gov_audit_actor` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_gov_audit_info` FOREIGN KEY (`information_id`) REFERENCES `government_information` (`information_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `government_information_translations`
--
ALTER TABLE `government_information_translations`
  ADD CONSTRAINT `fk_gov_trans_info` FOREIGN KEY (`information_id`) REFERENCES `government_information` (`information_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_ibfk_2` FOREIGN KEY (`report_id`) REFERENCES `reports` (`report_id`) ON DELETE SET NULL;

--
-- Constraints for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD CONSTRAINT `fk_prt_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `reports`
--
ALTER TABLE `reports`
  ADD CONSTRAINT `reports_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `safety_articles`
--
ALTER TABLE `safety_articles`
  ADD CONSTRAINT `fk_sa_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_sa_category` FOREIGN KEY (`category_id`) REFERENCES `safety_categories` (`id`),
  ADD CONSTRAINT `fk_sa_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `safety_article_sections`
--
ALTER TABLE `safety_article_sections`
  ADD CONSTRAINT `fk_sas_article` FOREIGN KEY (`article_id`) REFERENCES `safety_articles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `safety_article_sources`
--
ALTER TABLE `safety_article_sources`
  ADD CONSTRAINT `fk_sasrc_article` FOREIGN KEY (`article_id`) REFERENCES `safety_articles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sasrc_source` FOREIGN KEY (`source_id`) REFERENCES `safety_sources` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sasrc_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `safety_article_views`
--
ALTER TABLE `safety_article_views`
  ADD CONSTRAINT `fk_sav_article` FOREIGN KEY (`article_id`) REFERENCES `safety_articles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sav_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `safety_bookmarks`
--
ALTER TABLE `safety_bookmarks`
  ADD CONSTRAINT `fk_sb_article` FOREIGN KEY (`article_id`) REFERENCES `safety_articles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sb_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `safety_guidelines`
--
ALTER TABLE `safety_guidelines`
  ADD CONSTRAINT `fk_sg_article` FOREIGN KEY (`article_id`) REFERENCES `safety_articles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sg_section` FOREIGN KEY (`section_id`) REFERENCES `safety_article_sections` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `safety_media`
--
ALTER TABLE `safety_media`
  ADD CONSTRAINT `fk_sm_article` FOREIGN KEY (`article_id`) REFERENCES `safety_articles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `safety_publication_logs`
--
ALTER TABLE `safety_publication_logs`
  ADD CONSTRAINT `fk_spl_article` FOREIGN KEY (`article_id`) REFERENCES `safety_articles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_spl_performed_by` FOREIGN KEY (`performed_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;

--
-- Constraints for table `saved_emergency_alerts`
--
ALTER TABLE `saved_emergency_alerts`
  ADD CONSTRAINT `fk_sea_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sea_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `saved_government_information`
--
ALTER TABLE `saved_government_information`
  ADD CONSTRAINT `fk_saved_gov_info` FOREIGN KEY (`information_id`) REFERENCES `government_information` (`information_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_saved_gov_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `support_tickets`
--
ALTER TABLE `support_tickets`
  ADD CONSTRAINT `fk_support_ticket_admin` FOREIGN KEY (`responded_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_support_ticket_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `user_alert_reads`
--
ALTER TABLE `user_alert_reads`
  ADD CONSTRAINT `fk_uar_alert` FOREIGN KEY (`alert_id`) REFERENCES `emergency_alerts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_uar_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `user_devices`
--
ALTER TABLE `user_devices`
  ADD CONSTRAINT `fk_user_device_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `user_notification_settings`
--
ALTER TABLE `user_notification_settings`
  ADD CONSTRAINT `fk_user_notif_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `user_preferences`
--
ALTER TABLE `user_preferences`
  ADD CONSTRAINT `fk_user_pref_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `user_sessions`
--
ALTER TABLE `user_sessions`
  ADD CONSTRAINT `fk_user_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `user_tokens`
--
ALTER TABLE `user_tokens`
  ADD CONSTRAINT `fk_user_tokens_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
