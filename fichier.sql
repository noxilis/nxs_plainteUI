CREATE TABLE IF NOT EXISTS bcso_lspd_plaintes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    department VARCHAR(16) NOT NULL, -- police ou sheriff
    victim_name VARCHAR(64),
    victim_dob VARCHAR(32),
    victim_gender VARCHAR(16),
    victim_phone VARCHAR(64),
    target_name VARCHAR(64),
    description LONGTEXT,
    reason LONGTEXT,
    image_url LONGTEXT,
    incident_date VARCHAR(32),
    status VARCHAR(16) DEFAULT 'open',
    date_submitted TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_closed TIMESTAMP NULL
);
ALTER TABLE `plaintes`
ADD COLUMN `date_closed` TIMESTAMP NULL DEFAULT NULL AFTER `date_submitted`;
