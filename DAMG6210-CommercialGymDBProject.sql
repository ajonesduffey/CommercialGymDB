/* =====================================================================
   COMMERCIAL GYM DATABASE - FULL BUILD SCRIPT
   ===================================================================== */
IF DB_ID('CommercialGymDB') IS NULL
    CREATE DATABASE CommercialGymDB;
GO
USE CommercialGymDB;
GO

/* =====================================================================
   SECTION 1: CLEANUP (children first, parents last)
   ===================================================================== */
DROP TABLE IF EXISTS dbo.InvoiceTransaction;
DROP TABLE IF EXISTS dbo.[Transaction];
DROP TABLE IF EXISTS dbo.PaymentMethod;
DROP TABLE IF EXISTS dbo.CustomerTrainingPackage;
DROP TABLE IF EXISTS dbo.InvoiceLineItem;
DROP TABLE IF EXISTS dbo.Invoice;
DROP TABLE IF EXISTS dbo.classBooking;
DROP TABLE IF EXISTS dbo.CheckIn;
DROP TABLE IF EXISTS dbo.TimeCard;
DROP TABLE IF EXISTS dbo.PayRate;
DROP TABLE IF EXISTS dbo.operationalExpense;
DROP TABLE IF EXISTS dbo.LocationAmenity;
DROP TABLE IF EXISTS dbo.classSchedule;
DROP TABLE IF EXISTS dbo.Membership;
DROP TABLE IF EXISTS dbo.Maintenance;
DROP TABLE IF EXISTS dbo.vendorContract;
DROP TABLE IF EXISTS dbo.Assets;
DROP TABLE IF EXISTS dbo.ExpenseType;
DROP TABLE IF EXISTS dbo.TransactionStatus;
DROP TABLE IF EXISTS dbo.PaymentVendor;
DROP TABLE IF EXISTS dbo.Location;
DROP TABLE IF EXISTS dbo.Employee;
DROP TABLE IF EXISTS dbo.TrainingPackage;
DROP TABLE IF EXISTS dbo.Promotion;
DROP TABLE IF EXISTS dbo.MembershipPlan;
DROP TABLE IF EXISTS dbo.Vendor;
DROP TABLE IF EXISTS dbo.Customer;
DROP TABLE IF EXISTS dbo.FitnessClass;
DROP TABLE IF EXISTS dbo.MaintenanceClosure;
DROP TABLE IF EXISTS dbo.Person;
DROP TABLE IF EXISTS dbo.EmployeeRole;
DROP TABLE IF EXISTS dbo.Amenity;
DROP TABLE IF EXISTS dbo.Region;
DROP TABLE IF EXISTS dbo.InvoiceTransaction;
DROP TABLE IF EXISTS dbo.[Transaction];
-- Dropped after classSchedule, because classSchedule's CHECK constraint uses it
DROP FUNCTION IF EXISTS dbo.fn_ClassCapacityValid;
DROP FUNCTION IF EXISTS dbo.fn_PackageExpirationDate;
GO


/* =====================================================================
   SECTION 2: LOOKUP / REFERENCE TABLES (no foreign keys)
   ===================================================================== */

/* ------------------------------------
				Region
-------------------------------------*/
CREATE TABLE dbo.Region
(regionNumber INT NOT NULL PRIMARY KEY,         
regionName VARCHAR(25) NOT NULL);

INSERT INTO dbo.Region (regionNumber, regionName)
VALUES	(101, 'Midwest/Great Lakes'),
		(102, 'North Central'),
		(103, 'New England'),
		(104, 'West Coast'),
		(105, 'Southwest'),
		(106, 'East Coast'),
		(107, 'Central/South Texas'),
		(108, 'Gulf States'),
		(109, 'Mid-Atlantic'),
		(110, 'Great Plains');

/* ------------------------------------
				Amenity
-------------------------------------*/

CREATE TABLE dbo.Amenity
(amenityID INT NOT NULL PRIMARY KEY,
amenityName VARCHAR(25) NOT NULL);

INSERT INTO dbo.Amenity (amenityID, amenityName)
VALUES	(90031, 'Recreational Pool'),
		(90032, 'Lap Pool'),
		(90005, 'Hot Tub'),
		(90023, 'Steam Room'),
		(90026, 'Dry Sauna'),
		(88025, 'Basketball Court'),
		(88030, 'Racquetball Court'),
		(60000, 'Cafe');

/* ------------------------------------
			Employee Role
-------------------------------------*/

CREATE TABLE dbo.EmployeeRole
(employeeRoleID INT NOT NULL PRIMARY KEY,
employeeRoleName VARCHAR(50) NOT NULL,
employeeRoleDescription VARCHAR(255));

INSERT INTO dbo.EmployeeRole (employeeRoleID, employeeRoleName, employeeRoleDescription)
VALUES	(1, 'Regional Manager', 'Manager of regional clubs'),
		(2, 'General Manager', 'General manager'),
		(3, 'Personal Trainer', 'Personal trainer'),
		(4, 'Group Fitness Instructor', 'Leads group fitness classes'),
		(5, 'Front Desk Associate', 'Member check-in and front desk support'),
		(6, 'Maintenance Staff', 'Maintenance staff member'),
		(7, 'Finance and Billing', 'Billing, invoicing, and club finance'),
		(8, 'Sales Associate', 'Membership sales associate'),
		(9, 'Senior Sales Associate', 'Senior-level membership sales associate'),
		(10, 'Sales Manager', 'Manager of membership sales associates'),
		(11, 'Master Trainer', 'Master-level personal trainer'),
		(12, 'Manager - Personal Training', 'Manager of personal trainers'),
		(13, 'Assistant GM', 'Assistant general manager'),
		(14, 'Operations Manager', 'Manager of club operations'),
		(15, 'Custodial Staff', 'Custodial staff member');

/* ------------------------------------
		Maintenance Closure
-------------------------------------*/

CREATE TABLE dbo.MaintenanceClosure            -- aka Closure Reason
(closureCd INT NOT NULL PRIMARY KEY,
cdDescription VARCHAR(50) NOT NULL);

INSERT INTO dbo.MaintenanceClosure (closureCd, cdDescription)
VALUES	(1, 'Fixed - Repaired by employee'),
		(2, 'Fixed - Repaired by vendor'),
		(3, 'Could not fix'),
		(4, 'Could not reproduce issue'),
		(5, 'Replaced by vendor'),
		(6, 'Other');

/* ------------------------------------
			Fitness Class
-------------------------------------*/

CREATE TABLE dbo.FitnessClass
(classID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
className VARCHAR(50) NOT NULL,
description VARCHAR(100),
level VARCHAR(15),
durationMinutes INT NOT NULL,
maxCapacity INT NOT NULL,
durationHours AS CAST(durationMinutes / 60.0 AS DECIMAL(4,2)),  -- computed column
CONSTRAINT CK_FitnessClass_level CHECK (level IS NULL OR level IN ('Beginner', 'Intermediate', 'Advanced')),
CONSTRAINT CK_FitnessClass_duration CHECK (durationMinutes > 0),
CONSTRAINT CK_FitnessClass_capacity CHECK (maxCapacity > 0));

INSERT INTO dbo.FitnessClass (className, description, level, durationMinutes, maxCapacity)
VALUES	('Yoga Basics', 'Intro to poses, breathing, and flexibility', 'Beginner', 60, 25),
		('Vinyasa Flow', 'Flowing yoga linking breath to movement', 'Intermediate', 60, 20),
		('HIIT Blast', 'High-intensity interval circuit training', 'Advanced', 45, 18),
		('Spin Cycle', 'Indoor cycling with rhythm and hill intervals', 'Intermediate', 45, 30),
		('Zumba Party', 'Latin-inspired dance cardio', 'Beginner', 50, 35),
		('Power Pilates', 'Core-focused mat Pilates', 'Intermediate', 55, 22),
		('Boxing Fundamentals', 'Technique and conditioning on heavy bags', 'Beginner', 60, 16),
		('Strength 101', 'Barbell basics and form coaching', 'Beginner', 60, 12),
		('Senior Stretch', 'Gentle mobility and balance work', NULL, 40, 20),
		('Advanced Kettlebell', 'Complex kettlebell programming for experienced lifters', 'Advanced', 50, 14);

/* ------------------------------------
				Vendor
-------------------------------------*/

CREATE TABLE dbo.Vendor
(vendorID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
vendorName VARCHAR(50) NOT NULL,
serviceType VARCHAR(25) NOT NULL,
contactName VARCHAR(50),
phone VARCHAR(15),
email VARCHAR(100),
street VARCHAR(100),
city VARCHAR(50),
state VARCHAR(2),
zip VARCHAR(5),
status VARCHAR(15) NOT NULL CONSTRAINT DF_Vendor_status DEFAULT 'Active',
CONSTRAINT CK_Vendor_serviceType CHECK (serviceType IN ('Cleaning', 'Security', 'Building Maintenance', 'HVAC', 'Equipment Repair')),
CONSTRAINT CK_Vendor_status CHECK (status IN ('Active', 'Inactive')));

INSERT INTO dbo.Vendor (vendorName, serviceType, contactName, phone, email, street, city, state, zip, status)
VALUES	('SparkleClean Services', 'Cleaning', 'Maria Delgado', '213-555-0101', 'mdelgado@sparkleclean.com', '1200 S Figueroa St', 'Los Angeles', 'CA', '90015', 'Active'),
		('Guardian Shield Security', 'Security', 'Tom Whitfield', '312-555-0102', 'twhitfield@guardianshield.com', '455 N State St', 'Chicago', 'IL', '60654', 'Active'),
		('PrimeBuild Maintenance', 'Building Maintenance', 'Aisha Rahman', '713-555-0103', 'arahman@primebuild.com', '980 Westheimer Rd', 'Houston', 'TX', '77006', 'Active'),
		('CoolAir HVAC Systems', 'HVAC', 'Kevin Park', '602-555-0104', 'kpark@coolairhvac.com', '77 E Camelback Rd', 'Phoenix', 'AZ', '85012', 'Active'),
		('IronFix Equipment Repair', 'Equipment Repair', 'Luis Ortega', '305-555-0105', 'lortega@ironfix.com', '2300 NW 7th Ave', 'Miami', 'FL', '33127', 'Active'),
		('BrightSweep Janitorial', 'Cleaning', 'Hannah Lee', '206-555-0106', 'hlee@brightsweep.com', '610 Pike St', 'Seattle', 'WA', '98101', 'Active'),
		('SecureWatch Patrol', 'Security', 'Daniel Brooks', '404-555-0107', 'dbrooks@securewatch.com', '150 Peachtree St NE', 'Atlanta', 'GA', '30303', 'Inactive'),
		('Summit Facility Care', 'Building Maintenance', 'Priya Nair', '617-555-0108', 'pnair@summitfacility.com', '88 Atlantic Ave', 'Boston', 'MA', '02110', 'Active'),
		('ArcticFlow HVAC', 'HVAC', 'Greg Sullivan', '303-555-0109', 'gsullivan@arcticflow.com', '1500 Blake St', 'Denver', 'CO', '80202', 'Inactive'),
		('PowerLift Service Co', 'Equipment Repair', 'Nina Kowalski', '503-555-0110', 'nkowalski@powerliftsvc.com', '320 SW Morrison St', 'Portland', 'OR', '97204', 'Active');

/* ------------------------------------
			Membership Plan
-------------------------------------*/

CREATE TABLE dbo.MembershipPlan
(MembershipPlanID INT NOT NULL,
PlanName VARCHAR(100) NOT NULL,
PlanDescription VARCHAR(500) NULL,
ContractMonths INT NOT NULL,
MonthlyFee DECIMAL(10,2) NOT NULL,
EnrollmentFee DECIMAL(10,2) NOT NULL CONSTRAINT DF_MembershipPlan_EnrollmentFee DEFAULT 0,
EffectiveStartDate DATE NOT NULL,
EffectiveEndDate DATE NULL,
Status VARCHAR(20) NOT NULL,
CreatedDate DATETIME NOT NULL CONSTRAINT DF_MembershipPlan_CreatedDate DEFAULT GETDATE(),
CONSTRAINT PK_MembershipPlan PRIMARY KEY (MembershipPlanID),
CONSTRAINT UQ_MembershipPlan_PlanName UNIQUE (PlanName),
CONSTRAINT CK_MembershipPlan_Months CHECK (ContractMonths >= 0),
CONSTRAINT CK_MembershipPlan_Dates CHECK (EffectiveEndDate IS NULL OR EffectiveEndDate > EffectiveStartDate));

INSERT INTO dbo.MembershipPlan
(MembershipPlanID, PlanName, PlanDescription, ContractMonths, MonthlyFee, EnrollmentFee, EffectiveStartDate, EffectiveEndDate, Status, CreatedDate)
VALUES
(1, 'Basic Monthly', 'Access to your home club. Cancel with notice.', 0, 25.99, 39.00, '2025-01-01', NULL, 'Active', '2024-12-12T10:30:00'),
(2, 'Basic Annual', 'Home club access with a 12 month agreement.', 12, 21.50, 0.00, '2025-01-01', NULL, 'Active', '2024-12-15T14:20:00'),
(3, 'Premium Monthly', 'Access to all participating club locations.', 0, 51.99, 49.00, '2025-01-15', NULL, 'Active', '2025-01-03T09:15:00'),
(4, 'Premium Annual', 'All club access. Requires a one year commitment.', 12, 42.00, 10.00, '2025-01-01', NULL, 'Active', '2024-12-20T11:00:00'),
(5, 'Student Membership', 'Discounted rate with current student identification.', 0, 18.99, 15.00, '2025-02-01', NULL, 'Active', '2025-01-22T13:45:00'),
(6, 'Senior Access', 'Monthly membership for members age 65 and older.', 0, 20.00, 0.00, '2025-01-01', NULL, 'Active', '2024-12-28T16:10:00'),
(7, 'Corporate Access', 'Reduced membership rate for approved business partners.', 12, 31.50, 0.00, '2025-03-01', NULL, 'Active', '2025-02-18T10:00:00'),
(8, 'Family Member Add-on', 'Additional household member attached to a primary membership.', 0, 16.00, 20.00, '2025-01-15', NULL, 'Active', '2025-01-05T12:30:00'),
(9, 'Summer Membership', 'Limited seasonal access at participating locations.', 3, 36.50, 10.00, '2025-05-01', '2025-08-31', 'Retired', '2025-04-12T15:30:00'),
(10, 'Founders Rate', 'Original promotional membership rate for early members.', 24, 15.99, 0.00, '2025-01-01', '2025-12-31', 'Retired', '2024-11-25T09:00:00'),
(11, 'Premium Plus', 'All location access with monthly guest privileges.', 24, 37.99, 0.00, '2026-01-01', NULL, 'Active', '2025-11-19T14:00:00'),
(12, 'Off-Peak Access', 'Club access during selected weekday hours only.', 0, 15.50, 25.00, '2025-06-01', '2026-05-31', 'Retired', '2025-05-20T11:25:00');



/* ------------------------------------
				Promotion
-------------------------------------*/

CREATE TABLE dbo.Promotion
(PromotionID INT NOT NULL,
PromotionName VARCHAR(100) NOT NULL,
PromotionType VARCHAR(50) NOT NULL,
PromotionValue DECIMAL(10,2) NOT NULL,
PromotionDurationType VARCHAR(30) NOT NULL,
StartDate DATE NOT NULL,
EndDate DATE NULL,
Status VARCHAR(20) NOT NULL,
CreatedDate DATETIME NOT NULL CONSTRAINT DF_Promotion_CreatedDate DEFAULT GETDATE(),
CONSTRAINT PK_Promotion PRIMARY KEY (PromotionID),
CONSTRAINT UQ_Promotion_PromotionName UNIQUE (PromotionName),
CONSTRAINT CK_Promotion_Value CHECK (PromotionValue > 0),
CONSTRAINT CK_Promotion_Percent CHECK (PromotionType <> 'Percent Off' OR PromotionValue <= 100),
CONSTRAINT CK_Promotion_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate),
CONSTRAINT CK_Promotion_Expired CHECK (Status <> 'Expired' OR EndDate IS NOT NULL));

INSERT INTO dbo.Promotion
(PromotionID, PromotionName, PromotionType, PromotionValue, PromotionDurationType, StartDate, EndDate, Status, CreatedDate)
VALUES
(1, 'January Sign Up Special', 'Amount Off', 39.00, 'One-time', '2025-01-01', '2025-01-25', 'Expired', '2024-12-18T10:00:00'),
(2, 'Spring Membership Deal', 'Percent Off', 15.00, 'First 3 Months', '2025-03-10', '2025-04-20', 'Expired', '2025-02-28T13:30:00'),
(3, 'Summer Free Month', 'Free Months', 1.00, 'One-time', '2025-06-01', '2025-06-30', 'Expired', '2025-05-19T09:45:00'),
(4, 'Student Back to School', 'Percent Off', 20.00, 'First 3 Months', '2025-08-20', '2025-09-30', 'Expired', '2025-08-05T12:00:00'),
(5, 'Black Friday Offer', 'Percent Off', 40.00, 'First Month', '2025-11-28', '2025-12-02', 'Expired', '2025-11-15T15:20:00'),
(6, 'New Year Membership Deal', 'Amount Off', 39.00, 'One-time', '2026-01-01', '2026-01-31', 'Expired', '2025-12-16T10:15:00'),
(7, 'Member Referral Reward', 'Free Months', 1.00, 'One-time', '2025-02-01', NULL, 'Active', '2025-01-20T14:30:00'),
(8, 'Business Partner Discount', 'Percent Off', 10.00, 'Full Term', '2025-03-01', NULL, 'Active', '2025-02-15T11:00:00'),
(9, 'Spring Fitness Promotion', 'Percent Off', 18.00, 'First 3 Months', '2026-03-15', '2026-04-15', 'Expired', '2026-03-02T09:30:00'),
(10, 'Summer Starter Offer', 'Free Months', 1.00, 'One-time', '2026-06-01', '2026-06-25', 'Expired', '2026-05-12T13:00:00'),
(11, 'Holiday Weekend Discount', 'Percent Off', 45.00, 'First Month', '2026-11-27', '2026-11-30', 'Expired', '2026-11-12T16:20:00'),
(12, 'January 2027 Enrollment Deal', 'Amount Off', 39.00, 'One-time', '2027-01-01', '2027-01-31', 'Scheduled', '2026-11-22T10:45:00');

/* ------------------------------------
			Training Package
-------------------------------------*/

CREATE TABLE dbo.TrainingPackage
(TrainingPackageID INT NOT NULL,
PackageName VARCHAR(100) NOT NULL,
NumberOfSessions INT NOT NULL,
Price DECIMAL(10,2) NOT NULL,
DurationDays INT NOT NULL,
Status VARCHAR(20) NOT NULL,
CONSTRAINT PK_TrainingPackage PRIMARY KEY (TrainingPackageID),
CONSTRAINT UQ_TrainingPackage_PackageName UNIQUE (PackageName),
CONSTRAINT CK_TrainingPackage_Sessions CHECK (NumberOfSessions > 0),
CONSTRAINT CK_TrainingPackage_Price CHECK (Price >= 0),
CONSTRAINT CK_TrainingPackage_Duration CHECK (DurationDays > 0),
CONSTRAINT CK_TrainingPackage_Status CHECK (Status IN ('Active', 'Retired')));

INSERT INTO dbo.TrainingPackage
(TrainingPackageID, PackageName, NumberOfSessions, Price, DurationDays, Status)
VALUES
(1, 'Initial Fitness Assessment', 1, 0.00, 14, 'Active'),
(2, 'Single Personal Training Session', 1, 78.00, 30, 'Active'),
(3, '5 Session Package', 5, 365.00, 60, 'Active'),
(4, '10 Session Package', 10, 690.00, 120, 'Active'),
(5, '20 Session Package', 20, 1295.00, 180, 'Active'),
(6, '30 Session Package', 30, 1690.00, 270, 'Active'),
(7, 'Partner Training Package', 10, 925.00, 120, 'Active'),
(8, 'Small Group Training', 8, 255.00, 60, 'Active'),
(9, 'Nutrition Coaching', 4, 235.00, 75, 'Active'),
(10, 'New Member Training Intro', 3, 105.00, 45, 'Active'),
(11, 'Senior Strength Package', 6, 315.00, 90, 'Active'),
(12, 'Holiday Training Special', 10, 575.00, 120, 'Retired');


/* ------------------------------------
			Payment Vendor
-------------------------------------*/

CREATE TABLE dbo.PaymentVendor
(paymentVendorID INT IDENTITY(1,1) NOT NULL,
vendorName VARCHAR(100) NOT NULL,
vendorType VARCHAR(50) NULL,
status VARCHAR(20) NULL,
CONSTRAINT PK_PaymentVendor PRIMARY KEY CLUSTERED (paymentVendorID ASC),
CONSTRAINT UQ_PaymentVendor_vendorName UNIQUE NONCLUSTERED (vendorName ASC));

INSERT INTO dbo.PaymentVendor (vendorName, vendorType, status)
VALUES	('Stripe', 'Card & ACH Gateway', 'Active'),
		('NowPay', 'Instant Payment Processor', 'Active'),
		('Speedpay', 'Bill Payment Network', 'Active'),
		('PayNearMe', 'Cash & Barcode Network', 'Active'),
		('Adyen', 'Global Payment Gateway', 'Active'),
		('Authorize.Net', 'Recurring Billing Gateway', 'Active'),
		('Square', 'POS & Retail Processor', 'Active'),
		('GoCardless', 'Direct Debit ACH', 'Active'),
		('Braintree', 'Digital Wallet Gateway', 'Inactive'),
		('Worldpay', 'Merchant Acquirer', 'Active');

/* ------------------------------------
			Transaction Status
-------------------------------------*/

CREATE TABLE dbo.TransactionStatus
(transactionStatusID INT IDENTITY(1,1) NOT NULL,
statusCode VARCHAR(20) NULL,
statusName VARCHAR(50) NULL,
description VARCHAR(255) NULL,
CONSTRAINT PK_TransactionStatus PRIMARY KEY CLUSTERED (transactionStatusID ASC),
CONSTRAINT UQ_TransactionStatus_statusCode UNIQUE NONCLUSTERED (statusCode ASC));

INSERT INTO dbo.TransactionStatus (statusCode, statusName, description)
VALUES	('IN_PROC', 'In Process', 'Payment authorization or settlement is currently in progress.'),
		('APPRV', 'Approved', 'Issuer or processor approved the payment attempt.'),
		('CHGBK', 'Chargeback', 'Cardholder disputed the charge directly with the issuing bank.'),
		('REV', 'Reversed', 'Transaction was voided or reversed before final settlement.'),
		('COMP', 'Complete', 'Funds settled cleanly into the gym operating or merchant account.'),
		('DECL', 'Declined', 'Payment attempt was rejected due to insufficient funds or card limits.'),
		('PEND_ACH', 'Pending ACH', 'Bank transfer initiated and awaiting clearing window.'),
		('REF', 'Refunded', 'Full or partial refund issued back to member or payer.'),
		('EXPIRED', 'Expired', 'Payment authorization window elapsed prior to capture.'),
		('FAILED', 'Failed', 'Technical or gateway error prevented transaction completion.');

/* ------------------------------------
			Expense Type
-------------------------------------*/

CREATE TABLE dbo.ExpenseType
(expenseTypeID INT IDENTITY(1,1) NOT NULL,
expenseTypeName VARCHAR(50) NULL,
description VARCHAR(255) NULL,
status VARCHAR(20) NULL,
CONSTRAINT PK_ExpenseType PRIMARY KEY CLUSTERED (expenseTypeID ASC));

INSERT INTO dbo.ExpenseType (expenseTypeName, description, status)
VALUES	('Rent', 'Monthly lease payment for the commercial fitness facility.', 'Active'),
		('Utility', 'Electricity, water, sewer, and gas bills for club operations.', 'Active'),
		('WiFi', 'High-speed commercial internet for front desk, POS, and member access.', 'Active'),
		('Property Tax', 'Municipal or county property tax assessments for owned real estate.', 'Active'),
		('Equipment Lease', 'Recurring lease payments for cardio and strength machines.', 'Active'),
		('Equipment Maint', 'Preventive servicing, replacement parts, and machine repairs.', 'Active'),
		('Janitorial', 'Daily cleaning supplies, locker room sanitation, and deep cleaning.', 'Active'),
		('Liability Ins', 'General liability, property, and workers compensation insurance.', 'Active'),
		('Payroll', 'Wages and salaries for trainers, front desk staff, and managers.', 'Active'),
		('Music & Media', 'Commercial licensing for gym floor audio and TV broadcasts.', 'Active'),
		('Software & CRM', 'Membership management, access control, and billing software.', 'Active'),
		('Marketing', 'Local ads, promotional signage, and member referral campaigns.', 'Active');


/* =====================================================================
   SECTION 3: CORE ENTITIES (Person and its subtypes, Location)
   ===================================================================== */

/* ------------------------------------
				Person
-------------------------------------*/

CREATE TABLE dbo.Person
(personID INT NOT NULL PRIMARY KEY,
firstName VARCHAR(20) NOT NULL,
middleName VARCHAR(20),
lastName VARCHAR(30) NOT NULL,
suffix VARCHAR(10),
birthDate DATE NOT NULL,
gender VARCHAR(15) NOT NULL,
email VARCHAR(100),
phone VARCHAR(15) NOT NULL,
street1 VARCHAR(100) NOT NULL,
street2 VARCHAR(100),
city VARCHAR(30) NOT NULL,
state CHAR(2) NOT NULL,
zip CHAR(5) NOT NULL,
eCFirstName VARCHAR(20) NOT NULL,
eCLastName VARCHAR(30) NOT NULL,
eCemail VARCHAR(100),
eCPhone VARCHAR(15) NOT NULL,
eCRelationship VARCHAR(50) NOT NULL,
CONSTRAINT UQ_Person_email UNIQUE (email));     -- AK per ERD

INSERT INTO dbo.Person (personID, firstName, middleName, lastName, suffix, birthDate, gender, email, phone, street1, street2, city, state, zip, eCFirstName, eCLastName, eCemail, eCPhone, eCRelationship)
VALUES	(5001, 'Emma', 'Grace', 'Nguyen', NULL, '1990-04-12', 'Female', 'emma.nguyen@example.com', '310-555-0201', '412 Sunset Blvd', NULL, 'Los Angeles', 'CA', '90026', 'David', 'Nguyen', 'david.nguyen@example.com', '310-555-0301', 'Spouse'),
		(5002, 'Liam', 'James', 'Carter', 'Jr.', '1985-09-30', 'Male', 'liam.carter@example.com', '312-555-0202', '88 W Randolph St', 'Apt 4B', 'Chicago', 'IL', '60601', 'Susan', 'Carter', 'susan.carter@example.com', '312-555-0302', 'Mother'),
		(5003, 'Sofia', 'Marie', 'Ramirez', NULL, '1998-01-22', 'Female', 'sofia.ramirez@example.com', '713-555-0203', '1500 Main St', NULL, 'Houston', 'TX', '77002', 'Carlos', 'Ramirez', 'carlos.ramirez@example.com', '713-555-0303', 'Father'),
		(5004, 'Noah', 'Alexander', 'Kim', NULL, '1993-07-05', 'Male', 'noah.kim@example.com', '206-555-0204', '900 Pine St', 'Unit 12', 'Seattle', 'WA', '98101', 'Grace', 'Kim', 'grace.kim@example.com', '206-555-0304', 'Sister'),
		(5005, 'Olivia', 'Rose', 'Patel', NULL, '2000-11-18', 'Female', 'olivia.patel@example.com', '602-555-0205', '230 E Roosevelt St', NULL, 'Phoenix', 'AZ', '85004', 'Raj', 'Patel', 'raj.patel@example.com', '602-555-0305', 'Brother'),
		(5006, 'Ethan', 'Michael', 'Brooks', 'III', '1978-02-27', 'Male', 'ethan.brooks@example.com', '404-555-0206', '75 Piedmont Ave NE', NULL, 'Atlanta', 'GA', '30303', 'Karen', 'Brooks', 'karen.brooks@example.com', '404-555-0306', 'Spouse'),
		(5007, 'Ava', 'Louise', 'Johnson', NULL, '1995-06-14', 'Female', 'ava.johnson@example.com', '305-555-0207', '1010 Brickell Ave', 'Apt 22', 'Miami', 'FL', '33131', 'Marcus', 'Johnson', 'marcus.johnson@example.com', '305-555-0307', 'Father'),
		(5008, 'Mason', 'Lee', 'Tanaka', NULL, '1988-12-03', 'Male', 'mason.tanaka@example.com', '303-555-0208', '1700 Wynkoop St', NULL, 'Denver', 'CO', '80202', 'Yuki', 'Tanaka', 'yuki.tanaka@example.com', '303-555-0308', 'Mother'),
		(5009, 'Isabella', 'Anne', 'Okafor', NULL, '1992-03-09', 'Female', 'isabella.okafor@example.com', '617-555-0209', '45 Beacon St', 'Apt 3', 'Boston', 'MA', '02108', 'Chidi', 'Okafor', 'chidi.okafor@example.com', '617-555-0309', 'Spouse'),
		(5010, 'Lucas', 'Daniel', 'Moreau', NULL, '2001-08-25', 'Male', 'lucas.moreau@example.com', '503-555-0210', '615 NW Davis St', NULL, 'Portland', 'OR', '97209', 'Claire', 'Moreau', 'claire.moreau@example.com', '503-555-0310', 'Mother');
-- Person rows for employees (Employee.employeeID must match a personID)
INSERT INTO dbo.Person (personID, firstName, middleName, lastName, suffix, birthDate, gender, email, phone, street1, street2, city, state, zip, eCFirstName, eCLastName, eCemail, eCPhone, eCRelationship)
VALUES	(11, 'Marcus', 'Allen', 'Reed', NULL, '1975-05-19', 'Male', 'marcus.reed@example.com', '312-555-0211', '200 E Ohio St', NULL, 'Chicago', 'IL', '60611', 'Denise', 'Reed', 'denise.reed@example.com', '312-555-0311', 'Spouse'),
		(12, 'Hannah', 'Jo', 'Whitaker', NULL, '1984-08-02', 'Female', 'hannah.whitaker@example.com', '312-555-0212', '1550 N Wells St', 'Apt 7', 'Chicago', 'IL', '60610', 'Paul', 'Whitaker', 'paul.whitaker@example.com', '312-555-0312', 'Spouse'),
		(13, 'Diego', 'Luis', 'Fernandez', NULL, '1982-01-27', 'Male', 'diego.fernandez@example.com', '713-555-0213', '2400 Bagby St', NULL, 'Houston', 'TX', '77006', 'Lucia', 'Fernandez', 'lucia.fernandez@example.com', '713-555-0313', 'Spouse'),
		(14, 'Priya', 'Sunita', 'Shah', NULL, '1987-11-30', 'Female', 'priya.shah@example.com', '312-555-0214', '340 W Superior St', NULL, 'Chicago', 'IL', '60654', 'Anil', 'Shah', 'anil.shah@example.com', '312-555-0314', 'Father'),
		(15, 'Tyler', 'Ray', 'Morgan', NULL, '1994-04-08', 'Male', 'tyler.morgan@example.com', '312-555-0215', '820 S Michigan Ave', 'Unit 1204', 'Chicago', 'IL', '60605', 'Lisa', 'Morgan', 'lisa.morgan@example.com', '312-555-0315', 'Mother'),
		(16, 'Jasmine', 'Nicole', 'Ward', NULL, '1997-09-21', 'Female', 'jasmine.ward@example.com', '713-555-0216', '3100 Fannin St', NULL, 'Houston', 'TX', '77004', 'Derek', 'Ward', 'derek.ward@example.com', '713-555-0316', 'Brother'),
		(17, 'Kevin', 'Thomas', 'Walsh', NULL, '1991-06-12', 'Male', 'kevin.walsh@example.com', '312-555-0217', '1001 W Madison St', NULL, 'Chicago', 'IL', '60607', 'Erin', 'Walsh', 'erin.walsh@example.com', '312-555-0317', 'Spouse'),
		(18, 'Maya', 'Elise', 'Chen', NULL, '1996-02-14', 'Female', 'maya.chen@example.com', '713-555-0218', '500 Crawford St', 'Apt 9', 'Houston', 'TX', '77002', 'Wei', 'Chen', 'wei.chen@example.com', '713-555-0318', 'Father'),
		(19, 'Jordan', 'Lee', 'Price', NULL, '2002-10-05', 'Male', 'jordan.price@example.com', '312-555-0219', '2250 N Clark St', NULL, 'Chicago', 'IL', '60614', 'Tina', 'Price', 'tina.price@example.com', '312-555-0319', 'Mother'),
		(20, 'Chloe', 'Ann', 'Rivera', NULL, '2003-03-17', 'Female', 'chloe.rivera@example.com', '713-555-0220', '1919 Taft St', NULL, 'Houston', 'TX', '77006', 'Rosa', 'Rivera', 'rosa.rivera@example.com', '713-555-0320', 'Mother'),
		(21, 'Andre', 'Marcel', 'Dubois', NULL, '1980-12-09', 'Male', 'andre.dubois@example.com', '312-555-0221', '4400 S Halsted St', NULL, 'Chicago', 'IL', '60609', 'Nadia', 'Dubois', 'nadia.dubois@example.com', '312-555-0321', 'Spouse'),
		(22, 'Rachel', 'Kay', 'Stone', NULL, '1993-07-23', 'Female', 'rachel.stone@example.com', '312-555-0222', '600 N Lake Shore Dr', 'Apt 30', 'Chicago', 'IL', '60611', 'Brian', 'Stone', 'brian.stone@example.com', '312-555-0322', 'Brother');

/* ------------------------------------
				Customer
-------------------------------------*/

CREATE TABLE dbo.Customer
(customerID INT NOT NULL PRIMARY KEY,
firstVisitDate DATE,                            -- NULL until the customer visits
status VARCHAR(15),
daysSinceFirstVisit AS CASE WHEN firstVisitDate IS NULL THEN NULL ELSE DATEDIFF(DAY, firstVisitDate, GETDATE()) END,  -- computed, non-persisted
CONSTRAINT FK_Customer_Person FOREIGN KEY (customerID) REFERENCES dbo.Person (personID),
CONSTRAINT CK_Customer_status CHECK (status IS NULL OR status IN ('Active', 'Inactive', 'Suspended', 'Cancelled')));

INSERT INTO dbo.Customer (customerID, firstVisitDate, status)
VALUES	(5001, '2024-01-15', 'Active'),
		(5002, '2023-06-02', 'Active'),
		(5003, '2024-03-20', 'Inactive'),
		(5004, '2022-11-11', 'Active'),
		(5005, '2025-02-08', 'Active'),
		(5006, '2021-09-17', 'Suspended'),
		(5007, '2024-07-29', 'Cancelled'),
		(5008, '2023-12-05', 'Active'),
		(5009, NULL, 'Active'),                 -- signed up, hasn't visited yet
		(5010, NULL, NULL);                     -- profile created, no status yet

/* ------------------------------------
				Employee
-------------------------------------*/

CREATE TABLE dbo.Employee
(employeeID INT NOT NULL,
employeeRoleID INT NOT NULL,
managerEmployeeID INT NULL,
employmentType VARCHAR(20) NOT NULL,
hireDate DATE NOT NULL,
terminationDate DATE NULL,
CONSTRAINT PK_Employee PRIMARY KEY (employeeID),
CONSTRAINT FK_Employee_Person FOREIGN KEY (employeeID) REFERENCES dbo.Person (personID),
CONSTRAINT FK_Employee_Role FOREIGN KEY (employeeRoleID) REFERENCES dbo.EmployeeRole (employeeRoleID),
CONSTRAINT FK_Employee_Manager FOREIGN KEY (managerEmployeeID) REFERENCES dbo.Employee (employeeID),
CONSTRAINT CK_Employee_Type CHECK (employmentType IN ('Full-time', 'Part-time', 'Contract')),
CONSTRAINT CK_Employee_NotOwnMgr CHECK (managerEmployeeID IS NULL OR managerEmployeeID <> employeeID),
CONSTRAINT CK_Employee_Dates CHECK (terminationDate IS NULL OR terminationDate >= hireDate));

-- Employees
INSERT INTO dbo.Employee
(employeeID, employeeRoleID, managerEmployeeID, employmentType, hireDate, terminationDate)
VALUES
(11, 1, NULL, 'Full-time', '2021-02-01', NULL); -- Regional Director

-- Club management
INSERT INTO dbo.Employee
(employeeID, employeeRoleID, managerEmployeeID, employmentType, hireDate, terminationDate)
VALUES
(12, 2, 11, 'Full-time', '2021-06-14', NULL),
(13, 2, 11, 'Full-time', '2022-03-07', NULL),
(14, 7, 11, 'Full-time', '2022-09-19', NULL); -- Finance and Billing

-- Club staff
INSERT INTO dbo.Employee
(employeeID, employeeRoleID, managerEmployeeID, employmentType, hireDate, terminationDate)
VALUES
(15, 3, 12, 'Full-time', '2022-05-02', NULL), -- Personal Trainer
(16, 3, 13, 'Part-time', '2023-10-16', NULL),
(17, 4, 12, 'Part-time', '2023-01-09', NULL), -- Group Instructor
(18, 4, 13, 'Contract', '2024-04-22', NULL),
(19, 5, 12, 'Part-time', '2024-08-05', NULL), -- Front Desk
(20, 5, 13, 'Part-time', '2025-02-17', '2025-11-30'),
(21, 6, 12, 'Full-time', '2023-06-19', NULL), -- Maintenance
(22, 3, 12, 'Contract', '2025-05-12', '2026-06-30');


/* ------------------------------------
				Location
-------------------------------------*/

CREATE TABLE dbo.Location
(locID INT NOT NULL PRIMARY KEY,                
locNm VARCHAR(25) NOT NULL,
regionNumber INT NOT NULL,
clubClass VARCHAR(10),
CONSTRAINT UQ_Location_locNm UNIQUE (locNm),    -- AK per ERD
CONSTRAINT FK_Location_Region FOREIGN KEY (regionNumber) REFERENCES dbo.Region (regionNumber),
CONSTRAINT CK_Location_clubClass CHECK (clubClass IN ('Silver', 'Gold', 'Platinum', 'Diamond')));

INSERT INTO dbo.Location (locID, locNm, regionNumber, clubClass)
VALUES	(1, 'Chicago Loop', 101, 'Platinum'),
		(2, 'Houston Midtown', 108, 'Gold'),
		(3, 'Los Angeles Echo Park', 104, 'Diamond'),
		(4, 'Seattle Downtown', 104, 'Gold'),
		(5, 'Phoenix Roosevelt', 105, 'Silver'),
		(6, 'Atlanta Midtown', 106, 'Gold'),
		(7, 'Miami Brickell', 108, 'Platinum'),
		(8, 'Denver LoDo', 105, 'Silver'),
		(9, 'Boston Back Bay', 103, 'Diamond'),
		(10, 'San Antonio Pearl', 107, 'Gold');


/* ------------------------------------
			LocationAmenity
-------------------------------------*/

CREATE TABLE dbo.LocationAmenity
(locID INT NOT NULL,
amenityID INT NOT NULL,
dateAssigned DATE NOT NULL,
CONSTRAINT PK_LocationAmenity PRIMARY KEY (locID, amenityID),
CONSTRAINT FK_LocationAmenity_Location FOREIGN KEY (locID) REFERENCES dbo.Location (locID),
CONSTRAINT FK_LocationAmenity_Amenity FOREIGN KEY (amenityID) REFERENCES dbo.Amenity (amenityID));

INSERT INTO dbo.LocationAmenity (locID, amenityID, dateAssigned)
VALUES	(1, 90031, '2023-01-15'),
		(1, 60000, '2023-01-15'),
		(3, 90032, '2023-06-01'),
		(5, 88025, '2024-02-10'),
		(7, 90031, '2022-11-20'),
		(7, 90026, '2022-11-20'),
		(9, 90005, '2024-05-05'),
		(9, 90023, '2024-05-05'),
		(10, 88030, '2025-03-12'),
		(10, 60000, '2025-03-12');


/* ------------------------------------
				PayRate
-------------------------------------*/

CREATE TABLE dbo.PayRate
(employeeID INT NOT NULL,
effectiveStartDate DATE NOT NULL,
effectiveEndDate DATE NULL,
payRate DECIMAL(8,2) NOT NULL,
payType VARCHAR(15) NOT NULL,
CONSTRAINT PK_PayRate PRIMARY KEY (employeeID, effectiveStartDate),
CONSTRAINT FK_PayRate_Employee FOREIGN KEY (employeeID) REFERENCES dbo.Employee (employeeID),
CONSTRAINT CK_PayRate_Type CHECK (payType IN ('Salary', 'Hourly', 'Per Session')),
CONSTRAINT CK_PayRate_Rate CHECK (payRate > 0),
CONSTRAINT CK_PayRate_MinWage CHECK (payType <> 'Hourly' OR payRate >= 7.25),  -- federal minimum
CONSTRAINT CK_PayRate_Dates CHECK (effectiveEndDate IS NULL OR effectiveEndDate >= effectiveStartDate)
);

INSERT INTO dbo.PayRate
(employeeID, effectiveStartDate, effectiveEndDate, payRate, payType)
VALUES
(11, '2021-02-01', NULL, 108000.00, 'Salary'),
(12, '2021-06-14', NULL, 68000.00, 'Salary'),
(13, '2022-03-07', NULL, 66500.00, 'Salary'),
(14, '2022-09-19', NULL, 62500.00, 'Salary'),
(15, '2022-05-02', NULL, 32.50, 'Hourly'),
(16, '2023-10-16', NULL, 26.00, 'Hourly'),
(17, '2023-01-09', NULL, 34.00, 'Hourly'),
(18, '2024-04-22', NULL, 46.00, 'Per Session'),
(19, '2024-08-05', NULL, 16.75, 'Hourly'),
(20, '2025-02-17', '2025-11-30', 15.50, 'Hourly'),
(21, '2023-06-19', NULL, 25.50, 'Hourly'),
(22, '2025-05-12', '2026-06-30', 50.00, 'Per Session');

/* ------------------------------------
				TimeCard
-------------------------------------*/

CREATE TABLE dbo.TimeCard
(timeCardID INT IDENTITY(1,1) NOT NULL,
employeeID INT NOT NULL,
locID INT NOT NULL,
clockIn DATETIME NOT NULL,
clockOut DATETIME NULL,                         -- NULL while the employee is still clocked in
CONSTRAINT PK_TimeCard PRIMARY KEY (timeCardID),
CONSTRAINT FK_TimeCard_Employee FOREIGN KEY (employeeID) REFERENCES dbo.Employee (employeeID),
CONSTRAINT FK_TimeCard_Location FOREIGN KEY (locID) REFERENCES dbo.Location (locID),
CONSTRAINT CK_TimeCard_Times CHECK (clockOut IS NULL OR (clockOut > clockIn AND clockOut < DATEADD(HOUR, 16, clockIn))));

INSERT INTO dbo.TimeCard (employeeID, locID, clockIn, clockOut)
VALUES	(15, 1, '2026-11-30T05:45:00', '2026-11-30T14:00:00'),   -- Personal Trainer
		(17, 1, '2026-11-30T16:00:00', '2026-11-30T21:15:00'),   -- Group Instructor
		(19, 1, '2026-11-30T05:30:00', '2026-11-30T11:30:00'),   -- Front Desk
		(21, 1, '2026-11-30T07:00:00', '2026-11-30T15:30:00'),   -- Maintenance
		(16, 2, '2026-12-01T06:00:00', '2026-12-01T12:00:00'),   -- Personal Trainer
		(18, 2, '2026-12-01T17:00:00', '2026-12-01T20:00:00'),   -- Group Instructor
		(15, 1, '2026-12-01T05:45:00', '2026-12-01T14:15:00'),
		(21, 5, '2026-12-02T08:00:00', '2026-12-02T16:30:00'),   -- Maintenance, on site for WO-2026-0005
		(19, 1, '2026-12-03T05:30:00', '2026-12-03T11:45:00'),
		(16, 2, '2026-12-04T06:00:00', NULL);                     -- still clocked in


/* ------------------------------------
				CheckIn
-------------------------------------*/

CREATE TABLE dbo.CheckIn
(checkInID INT NOT NULL,
customerID INT NOT NULL,
locID INT NOT NULL,
checkInTime DATETIME NOT NULL CONSTRAINT DF_CheckIn_checkInTime DEFAULT GETDATE(),
checkOutTime DATETIME NULL,
checkInMethod  VARCHAR(15)  NOT NULL,
CONSTRAINT PK_CheckIn PRIMARY KEY (checkInID),
CONSTRAINT FK_CheckIn_Customer FOREIGN KEY (customerID) REFERENCES dbo.Customer (customerID),
CONSTRAINT FK_CheckIn_Location FOREIGN KEY (locID) REFERENCES dbo.Location (locID),
CONSTRAINT CK_CheckIn_Method CHECK (checkInMethod IN ('Key Fob', 'Mobile App', 'Front Desk')),
CONSTRAINT CK_CheckIn_Times  CHECK (checkOutTime IS NULL OR (checkOutTime > checkInTime AND checkOutTime < DATEADD(HOUR, 12, checkInTime)))
);

INSERT INTO dbo.CheckIn
(checkInID, customerID, locID, checkInTime, checkOutTime, checkInMethod)
VALUES
(1, 5001, 1, '2026-11-02T06:05:00', '2026-11-02T07:10:00', 'Key Fob'),
(3, 5003, 2, '2026-11-03T05:30:00', '2026-11-03T06:40:00', 'Key Fob'),
(4, 5004, 2, '2026-11-03T12:10:00', '2026-11-03T13:05:00', 'Front Desk'),
(5, 5005, 3, '2026-11-04T18:20:00', '2026-11-04T19:35:00', 'Mobile App'),
(7, 5007, 4, '2026-11-06T16:40:00', '2026-11-06T18:10:00', 'Mobile App'),
(8, 5008, 5, '2026-11-07T09:00:00', '2026-11-07T10:30:00', 'Key Fob'),
(9, 5009, 5, '2026-11-08T10:15:00', '2026-11-08T11:20:00', 'Front Desk'),
(11, 5003, 4, '2026-11-12T18:30:00', '2026-11-12T19:45:00', 'Mobile App'),
(12, 5008, 1, '2026-11-16T12:00:00', '2026-11-16T13:15:00', 'Mobile App');


/* ------------------------------------
			operationalExpense
-------------------------------------*/

CREATE TABLE OperationalExpense (
    expenseID INT IDENTITY(1,1) NOT NULL,
    locID INT NOT NULL,
    expenseTypeID INT NOT NULL,
    expensePeriodStart DATE NULL,
    expensePeriodEnd DATE NULL,
    expenseDate DATE NULL,
    invoiceNumber VARCHAR(50) NULL,
    amount DECIMAL(12,2) NULL,
    status VARCHAR(20) NULL,
    comments VARCHAR(255) NULL,
    createdDate DATETIME NULL,
    CONSTRAINT PK_OperationalExpense PRIMARY KEY CLUSTERED (expenseID ASC),
    CONSTRAINT FK_OperationalExpense_Location FOREIGN KEY (locID) REFERENCES Location (locID),
    CONSTRAINT FK_OperationalExpense_ExpenseType FOREIGN KEY (expenseTypeID) REFERENCES expenseType (expenseTypeID)
);

INSERT INTO OperationalExpense (
    locID, expenseTypeID, expensePeriodStart, expensePeriodEnd,
    expenseDate, invoiceNumber, amount, status, comments, createdDate
)
VALUES
(1, 1,  '2026-11-01', '2026-11-30', '2026-11-01', 'VINV-101-1126', 18500.00, 'Paid',     'November club lease payment',           '2026-11-01T09:00:00'),
(1, 2,  '2026-10-01', '2026-10-31', '2026-11-04', 'VINV-102-1126',  3420.50, 'Paid',     'Electric, water, and gas for Location 1','2026-11-04T10:15:00'),
(2, 1,  '2026-11-01', '2026-11-30', '2026-11-01', 'VINV-201-1126', 16200.00, 'Paid',     'November club lease payment',           '2026-11-01T09:05:00'),
(2, 3,  '2026-11-01', '2026-11-30', '2026-11-05', 'VINV-202-1126',   649.00, 'Paid',     'Fiber internet and POS backup line',     '2026-11-05T11:00:00'),
(3, 5,  '2026-11-01', '2026-11-30', '2026-11-06', 'VINV-301-1126',  4850.00, 'Paid',     'Cardio and rack equipment lease',       '2026-11-06T13:30:00'),
(3, 6,  NULL,         NULL,         '2026-11-08', 'VINV-302-1126',   790.00, 'Approved', 'Treadmill belt replacement and service','2026-11-08T14:20:00'),
(4, 7,  '2026-11-01', '2026-11-30', '2026-11-09', 'VINV-401-1126',  2150.00, 'Paid',     'Locker room and gym floor sanitation',  '2026-11-09T08:45:00'),
(4, 8,  '2026-11-01', '2026-11-30', '2026-11-10', 'VINV-402-1126',  1925.00, 'Paid',     'Monthly general liability allocation',  '2026-11-10T10:00:00'),
(5, 9,  '2026-11-01', '2026-11-15', '2026-11-16', 'VINV-501-1126', 14380.75, 'Paid',     'Biweekly trainer and front desk payroll','2026-11-16T15:00:00'),
(5, 10, '2026-11-01', '2026-11-30', '2026-11-12', 'VINV-502-1126',   310.00, 'Paid',     'Commercial audio and TV licensing',     '2026-11-12T12:15:00'),
(1, 11, '2026-11-01', '2026-11-30', '2026-11-14', 'VINV-103-1126',  1250.00, 'Pending',  'Member CRM and access software fee',    '2026-11-14T16:40:00'),
(2, 12, '2026-11-01', '2026-11-30', '2026-11-15', 'VINV-203-1126',  1800.00, 'Approved', 'Local digital and flyer campaign',      '2026-11-15T09:50:00');


/* =====================================================================
   SECTION 4: FACILITIES AND VENDORS
   ===================================================================== */

/* ------------------------------------
				Assets
-------------------------------------*/

CREATE TABLE dbo.Assets
(assetTag CHAR(15) NOT NULL PRIMARY KEY,
locID INT NOT NULL,
assetName VARCHAR(25) NOT NULL,
manufacturerID INT NOT NULL,                    -- holds the vendorID of the vendor that supplies/services the asset
manufactureDt DATE,
acquisitionDt DATE NOT NULL,
acquisitionCost DECIMAL(7,2) NOT NULL,
warrantyPeriod INT,
lastMaintenanceDt DATE,                         -- plain date, NOT an FK (see note at bottom)
CONSTRAINT FK_Assets_Location FOREIGN KEY (locID) REFERENCES dbo.Location (locID),
CONSTRAINT FK_Assets_Vendor FOREIGN KEY (manufacturerID) REFERENCES dbo.Vendor (vendorID));

INSERT INTO dbo.Assets (assetTag, locID, assetName, manufacturerID, manufactureDt, acquisitionDt, acquisitionCost, warrantyPeriod, lastMaintenanceDt)
VALUES	('AST-0001', 1, 'Treadmill T5', 5, '2023-01-10', '2023-03-01', 7899.00, 36, '2026-10-14'),
		('AST-0002', 1, 'Power Squat Rack', 5, '2022-11-05', '2023-01-15', 2450.00, 60, NULL),
		('AST-0003', 2, 'Elliptical EFX 885', 10, '2022-06-20', '2022-08-10', 6200.00, 36, '2026-10-09'),
		('AST-0004', 2, 'RowErg Rowing Machine', 10, '2023-02-14', '2023-04-01', 1100.00, 24, NULL),
		('AST-0005', 3, 'M3i Spin Bike', 5, '2023-04-18', '2023-06-01', 2195.00, 36, '2026-10-21'),
		('AST-0006', 3, 'Cable Crossover', 5, '2023-03-02', '2023-06-01', 5800.00, 60, NULL),
		('AST-0007', 4, 'Treadmill T5', 10, '2021-09-12', '2021-11-01', 7650.00, 36, '2026-11-12'),
		('AST-0008', 4, 'Plate Loaded Leg Press', 10, '2021-08-30', '2021-11-01', 4900.00, 60, NULL),
		('AST-0009', 5, 'Stair Climber', 5, '2024-01-08', '2024-02-10', 5400.00, 36, NULL),
		('AST-0010', 5, 'Smith Machine', 5, '2023-12-15', '2024-02-10', 3900.00, 60, NULL),
		('AST-0011', 6, 'Recumbent Bike RS3', 10, '2022-05-11', '2022-07-15', 3100.00, 36, NULL),
		('AST-0012', 6, 'Lat Pulldown', 10, '2022-04-28', '2022-07-15', 3350.00, 60, NULL),
		('AST-0013', 7, 'Pool Heater', 8, '2022-08-01', '2022-11-20', 6500.00, 24, '2026-09-30'),
		('AST-0014', 7, 'Sauna Heater', 8, '2022-07-19', '2022-11-20', 2800.00, 24, NULL),
		('AST-0015', 8, 'Treadmill TRM 885', 5, '2024-06-03', '2024-08-01', 8100.00, 36, NULL),
		('AST-0016', 8, 'Dumbbell Rack Set', 5, '2024-05-20', '2024-08-01', 3600.00, 120, NULL),
		('AST-0017', 9, 'Hot Tub Pump', 8, '2024-02-12', '2024-05-05', 1450.00, 12, '2026-08-12'),
		('AST-0018', 9, 'Steam Generator', 8, '2024-03-01', '2024-05-05', 8200.00, 24, NULL),
		('AST-0019', 10, 'Elliptical EFX 885', 10, '2025-01-15', '2025-03-12', 6350.00, 36, NULL),
		('AST-0020', 10, 'Chest Press', 10, '2025-01-08', '2025-03-12', 4250.00, 60, '2026-10-27');

/* ------------------------------------
				Maintenance
-------------------------------------*/

CREATE TABLE dbo.Maintenance
(workOrderNumber VARCHAR(15) NOT NULL,
assetTag CHAR(15) NULL,                         -- matches Assets.assetTag (ERD says CHAR(20))
locID INT NOT NULL,
createdDt DATE NOT NULL,
closedDt DATE NULL,
status VARCHAR(12) NOT NULL,
closureCd INT NULL,                             -- matches MaintenanceClosure.closureCd (ERD says CHAR(3))
assignedEmployee INT NULL,                      -- matches Employee.employeeID (ERD says CHAR(x))
description VARCHAR(MAX),                       -- TEXT is deprecated
comments VARCHAR(MAX),
CONSTRAINT PK_Maintenance PRIMARY KEY (workOrderNumber),
CONSTRAINT FK_Maintenance_Asset FOREIGN KEY (assetTag) REFERENCES dbo.Assets (assetTag),
CONSTRAINT FK_Maintenance_Location FOREIGN KEY (locID) REFERENCES dbo.Location (locID),
CONSTRAINT FK_Maintenance_Closure FOREIGN KEY (closureCd) REFERENCES dbo.MaintenanceClosure (closureCd),
CONSTRAINT FK_Maintenance_Employee FOREIGN KEY (assignedEmployee) REFERENCES dbo.Employee (employeeID),
CONSTRAINT CK_Maintenance_Dates CHECK (closedDt IS NULL OR closedDt >= createdDt));

INSERT INTO dbo.Maintenance (workOrderNumber, assetTag, locID, createdDt, closedDt, status, closureCd, assignedEmployee, description, comments)
VALUES	('WO-2026-0001', 'AST-0001', 1, '2026-10-10', '2026-10-14', 'Closed', 1, 21, 'Belt slipping at higher speeds', 'Belt tightened and lubricated'),
		('WO-2026-0002', 'AST-0003', 2, '2026-10-02', '2026-10-09', 'Closed', 2, 21, 'Resistance not adjusting', 'Vendor replaced resistance motor board'),
		('WO-2026-0003', 'AST-0005', 3, '2026-10-20', '2026-10-21', 'Closed', 4, 21, 'Member reported clicking noise', 'No noise found during test ride'),
		('WO-2026-0004', 'AST-0007', 4, '2026-11-01', '2026-11-12', 'Closed', 5, 21, 'Drive motor failed', 'Vendor replaced drive motor under warranty'),
		('WO-2026-0005', 'AST-0009', 5, '2026-11-03', NULL, 'In Progress', NULL, 21, 'Steps sticking on descent', 'Parts ordered'),
		('WO-2026-0006', 'AST-0013', 7, '2026-09-15', '2026-09-30', 'Closed', 2, 21, 'Pool not holding temperature', 'Vendor replaced heat exchanger'),
		('WO-2026-0007', 'AST-0014', 7, '2026-11-18', NULL, 'Open', NULL, NULL, 'Sauna slow to heat', NULL),
		('WO-2026-0008', 'AST-0017', 9, '2026-08-05', '2026-08-12', 'Closed', 3, 21, 'Hot tub pump leaking', 'Could not repair; replacement quoted'),
		('WO-2026-0009', 'AST-0018', 9, '2026-11-20', NULL, 'Open', NULL, 21, 'Steam room output low', NULL),
		('WO-2026-0010', 'AST-0020', 10, '2026-10-25', '2026-10-27', 'Closed', 1, 21, 'Seat adjustment pin stuck', 'Pin cleaned and replaced');

/* ------------------------------------
			Vendor Contract
-------------------------------------*/

CREATE TABLE dbo.vendorContract
(contractID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
vendorID INT NOT NULL,
startDate DATE NOT NULL,
endDate DATE,                                   -- NULL if open-ended
serviceDescription VARCHAR(50),
contractAmount DECIMAL(12,2) NOT NULL,          -- amount per billing period
billingFrequency VARCHAR(30),
status VARCHAR(15) NOT NULL,
CONSTRAINT FK_vendorContract_Vendor FOREIGN KEY (vendorID) REFERENCES dbo.Vendor (vendorID),
CONSTRAINT CK_vendorContract_dates CHECK (endDate IS NULL OR endDate >= startDate),
CONSTRAINT CK_vendorContract_amount CHECK (contractAmount > 0),
CONSTRAINT CK_vendorContract_billing CHECK (billingFrequency IS NULL OR billingFrequency IN ('Monthly', 'Quarterly', 'Annual')),
CONSTRAINT CK_vendorContract_status CHECK (status IN ('Active', 'Expired', 'Terminated')));

-- Vendors are matched by name, so this works whatever vendorIDs were generated
INSERT INTO dbo.vendorContract (vendorID, startDate, endDate, serviceDescription, contractAmount, billingFrequency, status)
SELECT v.vendorID, CAST(c.startDate AS DATE), CAST(c.endDate AS DATE), c.serviceDescription, c.contractAmount, c.billingFrequency, c.status
FROM (VALUES	('SparkleClean Services', '2025-01-01', NULL, 'Nightly cleaning of all club floors', 4200.00, 'Monthly', 'Active'),
				('Guardian Shield Security', '2025-03-01', '2027-02-28', 'On-site security and camera monitoring', 6800.00, 'Monthly', 'Active'),
				('PrimeBuild Maintenance', '2024-07-01', '2027-06-30', 'Building repairs and facility upkeep', 9500.00, 'Quarterly', 'Active'),
				('CoolAir HVAC Systems', '2025-05-01', '2026-04-30', 'HVAC servicing and filter replacement', 12000.00, 'Quarterly', 'Expired'),
				('IronFix Equipment Repair', '2025-09-01', NULL, 'Cardio and strength equipment repair', 3600.00, 'Monthly', 'Active'),
				('BrightSweep Janitorial', '2026-01-01', '2026-12-31', 'Locker room and restroom sanitation', 2800.00, 'Monthly', 'Active'),
				('SecureWatch Patrol', '2023-06-01', '2025-05-31', 'Overnight patrol services', 5400.00, 'Monthly', 'Expired'),
				('Summit Facility Care', '2026-02-01', '2029-01-31', 'Pool and sauna maintenance', 24000.00, 'Annual', 'Active'),
				('ArcticFlow HVAC', '2024-04-01', '2025-09-30', 'Rooftop unit maintenance', 7800.00, 'Quarterly', 'Terminated'),
				('PowerLift Service Co', '2026-06-01', NULL, 'Preventive equipment inspections', 1500.00, 'Monthly', 'Active'))
	AS c(vendorName, startDate, endDate, serviceDescription, contractAmount, billingFrequency, status)
JOIN dbo.Vendor v ON v.vendorName = c.vendorName;
GO


/* =====================================================================
   SECTION 5: CLASS SCHEDULING
   CREATE FUNCTION must be alone in its own batch, so it has a GO
   before and after it.
   ===================================================================== */

CREATE OR ALTER FUNCTION dbo.fn_ClassCapacityValid (@classID INT, @capacity INT)
RETURNS BIT
AS
BEGIN
	RETURN CASE
		WHEN @capacity <= (SELECT maxCapacity FROM dbo.FitnessClass WHERE classID = @classID) THEN 1
		ELSE 0
	END;
END;
GO

/* ------------------------------------
			Class Schedule
-------------------------------------*/

CREATE TABLE dbo.classSchedule
(scheduleID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
classID INT NOT NULL,
locID INT NOT NULL,
instructorID INT NOT NULL,
room VARCHAR(15),
startDateTime DATETIME NOT NULL,
endDateTime DATETIME NOT NULL,
capacity INT NOT NULL,
CONSTRAINT FK_classSchedule_FitnessClass FOREIGN KEY (classID) REFERENCES dbo.FitnessClass (classID),
CONSTRAINT FK_classSchedule_Location FOREIGN KEY (locID) REFERENCES dbo.Location (locID),
CONSTRAINT FK_classSchedule_Employee FOREIGN KEY (instructorID) REFERENCES dbo.Employee (employeeID),
CONSTRAINT CK_classSchedule_times CHECK (endDateTime > startDateTime),
CONSTRAINT CK_classSchedule_capacity CHECK (capacity > 0),
CONSTRAINT CK_classSchedule_capacity_vs_class CHECK (dbo.fn_ClassCapacityValid(classID, capacity) = 1));

/* locID and instructorID are taken from the 1st, 2nd and 3rd rows of
   Location and Employee. Both tables are EMPTY right now, so this
   inserts 0 rows (no error) until Location and Employee data is added. */

WITH loc AS (SELECT locID, ROW_NUMBER() OVER (ORDER BY locID) AS rn FROM dbo.Location),
emp AS (SELECT employeeID, ROW_NUMBER() OVER (ORDER BY employeeID) AS rn FROM dbo.Employee)
INSERT INTO dbo.classSchedule (classID, locID, instructorID, room, startDateTime, endDateTime, capacity)
SELECT fc.classID, l.locID, e.employeeID, s.room, CAST(s.startDT AS DATETIME), CAST(s.endDT AS DATETIME), s.cap
FROM (VALUES	('Yoga Basics', 1, 1, 'Studio A', '2026-12-07T07:00:00', '2026-12-07T08:00:00', 20),
				('Vinyasa Flow', 1, 1, 'Studio A', '2026-12-07T18:00:00', '2026-12-07T19:00:00', 20),
				('HIIT Blast', 2, 2, 'Studio B', '2026-12-08T06:30:00', '2026-12-08T07:15:00', 15),
				('Spin Cycle', 2, 2, 'Cycle Room', '2026-12-08T17:30:00', '2026-12-08T18:15:00', 30),
				('Zumba Party', 3, 3, 'Studio C', '2026-12-09T19:00:00', '2026-12-09T19:50:00', 30),
				('Power Pilates', 3, 3, 'Studio C', '2026-12-10T09:00:00', '2026-12-10T09:55:00', 20),
				('Boxing Fundamentals', 1, 2, 'Boxing Ring', '2026-12-10T18:00:00', '2026-12-10T19:00:00', 16),
				('Strength 101', 2, 1, 'Weight Room', '2026-12-11T12:00:00', '2026-12-11T13:00:00', 12),
				('Senior Stretch', 3, 3, 'Studio C', '2026-12-12T10:00:00', '2026-12-12T10:40:00', 20),
				('Advanced Kettlebell', 1, 1, 'Weight Room', '2026-12-12T08:00:00', '2026-12-12T08:50:00', 12))
	AS s(className, locRn, empRn, room, startDT, endDT, cap)
JOIN dbo.FitnessClass fc ON fc.className = s.className
JOIN loc l ON l.rn = s.locRn
JOIN emp e ON e.rn = s.empRn;

CREATE TABLE classBooking
(bookingID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
scheduleID INT NOT NULL,
customerID INT NOT NULL,
bookingStatus VARCHAR(15) NOT NULL DEFAULT 'Booked',
bookedAt DATETIME NOT NULL DEFAULT GETDATE(),
CONSTRAINT FK_classBooking_classSchedule FOREIGN KEY (scheduleID) REFERENCES classSchedule(scheduleID),
CONSTRAINT FK_classBooking_Customer FOREIGN KEY (customerID) REFERENCES Customer(customerID) ON DELETE CASCADE, -- cascade on delete per spec
CONSTRAINT UQ_classBooking_schedule_customer UNIQUE (scheduleID, customerID), -- a customer can book a session only once
CONSTRAINT CK_classBooking_status CHECK (bookingStatus IN ('Booked', 'Cancelled', 'Attended', 'No Show')));
GO

/* Data: sessions are picked from the 1st-10th rows of classSchedule (by ID), so this works without knowing scheduleIDs.
   Needs >= 10 rows in classSchedule and customers 5001-5010 in Customer.
   Sessions are in the future (Dec 2026), so no 'Attended' rows. */
WITH sch AS (SELECT scheduleID, ROW_NUMBER() OVER (ORDER BY scheduleID) AS rn FROM classSchedule)
INSERT INTO classBooking (scheduleID, customerID, bookingStatus, bookedAt)
SELECT sch.scheduleID, b.customerID, b.bookingStatus, CAST(b.bookedAt AS DATETIME)
FROM (VALUES	(1, 5001, 'Booked', '2026-12-01T09:15:00'),
				(1, 5002, 'Booked', '2026-12-01T11:40:00'),
				(2, 5001, 'Booked', '2026-12-01T09:16:00'),
				(3, 5003, 'Cancelled', '2026-12-02T08:05:00'),
				(4, 5004, 'Booked', '2026-12-02T14:30:00'),
				(4, 5005, 'Booked', '2026-12-02T15:10:00'),
				(5, 5008, 'Booked', '2026-12-03T10:00:00'),
				(6, 5007, 'Cancelled', '2026-12-03T12:20:00'),
				(7, 5008, 'Booked', '2026-12-03T13:45:00'),
				(8, 5009, 'Booked', '2026-12-03T16:00:00'),
				(9, 5010, 'Booked', '2026-12-04T09:30:00'),
				(10, 5002, 'Booked', '2026-12-04T10:15:00'))
	AS b(schedRn, customerID, bookingStatus, bookedAt)
JOIN sch ON sch.rn = b.schedRn;
GO


/* =====================================================================
   SECTION 6: MEMBERSHIP
   ===================================================================== */

   /* ------------------------------------
				Membership
-------------------------------------*/
CREATE TABLE dbo.Membership
(MembershipID INT NOT NULL,
CustomerID INT NOT NULL,
MembershipPlanID INT NOT NULL,
PromotionID INT NULL,                           -- ERD says "Type"; INT to match Promotion.PromotionID. NULL = no promo
StartDate DATE NOT NULL,
EndDate DATE NULL,
Status VARCHAR(20) NOT NULL,
AutoRenewFlag BIT NOT NULL CONSTRAINT DF_Membership_AutoRenewFlag DEFAULT 0,
RenewalDate DATE NULL,
CancelledDate DATE NULL,
CancellationReason VARCHAR(255) NULL,
CreatedDate DATETIME NOT NULL CONSTRAINT DF_Membership_CreatedDate DEFAULT GETDATE(),
CONSTRAINT PK_Membership PRIMARY KEY (MembershipID),
CONSTRAINT FK_Membership_Customer FOREIGN KEY (CustomerID) REFERENCES dbo.Customer (customerID),
CONSTRAINT FK_Membership_Plan FOREIGN KEY (MembershipPlanID) REFERENCES dbo.MembershipPlan (MembershipPlanID),
CONSTRAINT FK_Membership_Promotion FOREIGN KEY (PromotionID) REFERENCES dbo.Promotion (PromotionID),
CONSTRAINT CK_Membership_Status CHECK (Status IN ('Pending', 'Active', 'Frozen', 'Cancelled', 'Expired')),  -- adjust to your team's list
CONSTRAINT CK_Membership_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate),
CONSTRAINT CK_Membership_Cancelled CHECK (CancelledDate IS NULL OR CancelledDate >= StartDate),
CONSTRAINT CK_Membership_CancelReason CHECK (CancellationReason IS NULL OR CancelledDate IS NOT NULL));

INSERT INTO dbo.Membership
(MembershipID, CustomerID, MembershipPlanID, PromotionID, StartDate, EndDate, Status, AutoRenewFlag, RenewalDate, CancelledDate, CancellationReason, CreatedDate)
VALUES
(1,  5001, 3,  1,    '2025-01-20', NULL,         'Active',    1, '2027-01-20', NULL,         NULL,                            '2025-01-20T10:00:00'),
(2,  5002, 7,  8,    '2026-03-15', '2027-03-14', 'Active',    1, '2027-03-15', NULL,         NULL,                            '2026-03-15T09:30:00'),
(3,  5003, 1,  NULL, '2025-04-01', NULL,         'Frozen',    0, NULL,         NULL,         NULL,                            '2025-04-01T17:45:00'),
(4,  5004, 4,  2,    '2025-04-01', '2026-03-31', 'Expired',   0, NULL,         NULL,         NULL,                            '2025-04-01T11:15:00'),
(5,  5004, 4,  NULL, '2026-04-01', '2027-03-31', 'Active',    1, '2027-04-01', NULL,         NULL,                            '2026-03-25T12:00:00'),
(6,  5005, 5,  4,    '2025-09-01', NULL,         'Active',    1, '2027-01-01', NULL,         NULL,                            '2025-09-01T14:20:00'),
(7,  5006, 4,  NULL, '2026-01-15', '2027-01-14', 'Frozen',    0, NULL,         NULL,         NULL,                            '2026-01-15T08:40:00'),
(8,  5007, 1,  3,    '2025-06-10', '2026-08-31', 'Cancelled', 0, NULL,         '2026-08-15', 'Relocated out of service area', '2025-06-10T16:05:00'),
(9,  5008, 3,  6,    '2026-01-05', NULL,         'Active',    1, '2027-01-05', NULL,         NULL,                            '2026-01-05T07:30:00'),
(10, 5009, 11, 7,    '2026-11-01', '2028-10-31', 'Active',    0, NULL,         NULL,         NULL,                            '2026-11-01T08:30:00');


/* =====================================================================
   SECTION 7: BILLING AND PAYMENTS - ALL MISSING
   ====================================================================*/
 
/* ------------------------------------
				Invoice
-------------------------------------*/

CREATE TABLE Invoice (
    invoiceID INT IDENTITY(1,1) NOT NULL,
    customerID INT NOT NULL,
    locID INT NOT NULL,
    invoiceNumber VARCHAR(50) NOT NULL,
    invoiceDate DATE NOT NULL,
    dueDate DATE NOT NULL,
    invoiceStatus VARCHAR(30) NOT NULL,
    subtotalAmount DECIMAL(10,2) NOT NULL,
    taxAmount DECIMAL(10,2) NOT NULL,
    totalAmount DECIMAL(10,2) NOT NULL,
    createdDate DATETIME NOT NULL,
    CONSTRAINT PK_Invoice PRIMARY KEY CLUSTERED (invoiceID ASC),
    CONSTRAINT UQ_Invoice_invoiceNumber UNIQUE NONCLUSTERED (invoiceNumber ASC),
    CONSTRAINT FK_Invoice_Customer FOREIGN KEY (customerID) REFERENCES Customer (customerID),
    CONSTRAINT FK_Invoice_Location FOREIGN KEY (locID) REFERENCES Location (locID));

INSERT INTO Invoice (
    customerID, locID, invoiceNumber, invoiceDate, dueDate,
    invoiceStatus, subtotalAmount, taxAmount, totalAmount, createdDate
)
VALUES
(5001, 1, 'INV-2026-1001', '2026-10-01', '2026-10-15', 'Paid',     51.99,  3.64,  55.63, '2026-10-01T08:00:00'),
(5002, 2, 'INV-2026-1002', '2026-10-03', '2026-10-17', 'Paid',    258.00, 18.06, 276.06, '2026-10-03T09:15:00'),
(5003, 2, 'INV-2026-1003', '2026-10-05', '2026-10-19', 'Overdue',  25.99,  1.82,  27.81, '2026-10-05T10:30:00'),
(5004, 3, 'INV-2026-1004', '2026-10-08', '2026-10-22', 'Paid',    690.00, 48.30, 738.30, '2026-10-08T11:20:00'),
(5005, 3, 'INV-2026-1005', '2026-10-10', '2026-10-24', 'Paid',     18.99,  1.33,  20.32, '2026-10-10T14:05:00'),
(5006, 4, 'INV-2026-1006', '2026-10-12', '2026-10-26', 'Pending',  42.00,  2.94,  44.94, '2026-10-12T15:45:00'),
(5007, 4, 'INV-2026-1007', '2026-10-15', '2026-10-29', 'Void',     78.00,  5.46,  83.46, '2026-10-15T12:10:00'),
(5008, 5, 'INV-2026-1008', '2026-10-18', '2026-11-01', 'Paid',    365.00, 25.55, 390.55, '2026-10-18T16:00:00'),
(5009, 5, 'INV-2026-1009', '2026-11-01', '2026-11-15', 'Paid',     37.99,  2.66,  40.65, '2026-11-01T08:30:00'),
(5010, 1, 'INV-2026-1010', '2026-11-05', '2026-11-19', 'Pending', 105.00,  7.35, 112.35, '2026-11-05T13:20:00');

/* ------------------------------------
			Invoice Line Item
-------------------------------------*/

CREATE TABLE InvoiceLineItem (
    lineItemID INT IDENTITY(1,1) NOT NULL,
    invoiceID INT NOT NULL,
    lineType VARCHAR(50) NOT NULL,
    referenceID INT NULL,
    description VARCHAR(255) NULL,
    quantity INT NULL,
    unitPrice DECIMAL(10,2) NULL,
    lineTotal DECIMAL(10,2) NULL,
    createdDate DATETIME NOT NULL,
    CONSTRAINT PK_InvoiceLineItem PRIMARY KEY CLUSTERED (lineItemID ASC),
    CONSTRAINT FK_InvoiceLineItem_Invoice FOREIGN KEY (invoiceID) REFERENCES Invoice (invoiceID)
);

INSERT INTO InvoiceLineItem (
    invoiceID, lineType, referenceID, description,
    quantity, unitPrice, lineTotal, createdDate
)
VALUES
(1,  'MembershipPlan',  3,  'Premium Monthly membership charge',         1,  51.99,  51.99, '2026-10-01T08:00:00'),
(2,  'TrainingPackage', 3,  '5 Session Package',                       1, 365.00, 365.00, '2026-10-03T09:15:00'),
(2,  'Promotion',       8,  'Business Partner Discount (10% off)',     1,-107.00,-107.00, '2026-10-03T09:15:00'),
(3,  'MembershipPlan',  1,  'Basic Monthly membership charge',           1,  25.99,  25.99, '2026-10-05T10:30:00'),
(4,  'TrainingPackage', 4,  '10 Session Package',                      1, 690.00, 690.00, '2026-10-08T11:20:00'),
(5,  'MembershipPlan',  5,  'Student Membership monthly fee',          1,  18.99,  18.99, '2026-10-10T14:05:00'),
(6,  'MembershipPlan',  4,  'Premium Annual monthly billing',          1,  42.00,  42.00, '2026-10-12T15:45:00'),
(7,  'TrainingPackage', 2,  'Single Personal Training Session',        1,  78.00,  78.00, '2026-10-15T12:10:00'),
(8,  'TrainingPackage', 3,  '5 Session Package',                       1, 365.00, 365.00, '2026-10-18T16:00:00'),
(9,  'MembershipPlan',  11, 'Premium Plus monthly billing',            1,  37.99,  37.99, '2026-11-01T08:30:00'),
(10, 'TrainingPackage', 10, 'New Member Training Intro',               1, 105.00, 105.00, '2026-11-05T13:20:00'),
(10, 'Promotion',       7,  'Member Referral Reward adjustment',       1,   0.00,   0.00, '2026-11-05T13:20:00');

/* ------------------------------------
		Customer Training Package
-------------------------------------*/

GO
CREATE OR ALTER FUNCTION dbo.fn_PackageExpirationDate (@TrainingPackageID INT, @PurchaseDate DATE)
RETURNS DATE
AS
BEGIN
	RETURN (SELECT DATEADD(DAY, DurationDays, @PurchaseDate)
	        FROM dbo.TrainingPackage
	        WHERE TrainingPackageID = @TrainingPackageID);
END;
GO

CREATE TABLE dbo.CustomerTrainingPackage
(CustomerTrainingPackageID INT NOT NULL,
CustomerID INT NOT NULL,
TrainingPackageID INT NOT NULL,
InvoiceID INT NULL,                           
PurchaseDate DATE NOT NULL,
ExpirationDate AS dbo.fn_PackageExpirationDate(TrainingPackageID, PurchaseDate), 
SessionsPurchased INT NOT NULL,
SessionsUsed INT NOT NULL CONSTRAINT DF_CTP_SessionsUsed DEFAULT 0,
Status VARCHAR(20) NOT NULL,
CreatedDate DATETIME NOT NULL CONSTRAINT DF_CTP_CreatedDate DEFAULT GETDATE(),
CONSTRAINT PK_CustomerTrainingPackage PRIMARY KEY (CustomerTrainingPackageID),
CONSTRAINT FK_CTP_Customer FOREIGN KEY (CustomerID) REFERENCES dbo.Customer (customerID),
CONSTRAINT FK_CTP_Package FOREIGN KEY (TrainingPackageID) REFERENCES dbo.TrainingPackage (TrainingPackageID),
CONSTRAINT FK_CTP_Invoice FOREIGN KEY (InvoiceID) REFERENCES dbo.Invoice (invoiceID),
CONSTRAINT CK_CTP_Purchased CHECK (SessionsPurchased > 0),
CONSTRAINT CK_CTP_Used CHECK (SessionsUsed BETWEEN 0 AND SessionsPurchased),
CONSTRAINT CK_CTP_Status CHECK (Status IN ('Active', 'Completed', 'Expired')),
CONSTRAINT CK_CTP_Completed CHECK ((Status = 'Completed' AND SessionsUsed = SessionsPurchased) OR (Status <> 'Completed' AND SessionsUsed < SessionsPurchased)));

INSERT INTO dbo.CustomerTrainingPackage
(CustomerTrainingPackageID, CustomerID, TrainingPackageID, InvoiceID, PurchaseDate, SessionsPurchased, SessionsUsed, Status, CreatedDate)
VALUES
-- Free Initial Fitness Assessment on each customer's first visit
(1,  5006, 1,  NULL, '2021-09-17', 1,  1, 'Completed', '2021-09-17T17:30:00'),
(2,  5004, 1,  NULL, '2022-11-11', 1,  1, 'Completed', '2022-11-11T09:45:00'),
(3,  5002, 1,  NULL, '2023-06-02', 1,  1, 'Completed', '2023-06-02T18:10:00'),
(4,  5008, 1,  NULL, '2023-12-05', 1,  1, 'Completed', '2023-12-05T07:20:00'),
(5,  5001, 1,  NULL, '2024-01-15', 1,  1, 'Completed', '2024-01-15T12:00:00'),
(6,  5003, 1,  NULL, '2024-03-20', 1,  1, 'Completed', '2024-03-20T16:40:00'),
(7,  5007, 1,  NULL, '2024-07-29', 1,  1, 'Completed', '2024-07-29T10:15:00'),
(8,  5005, 1,  NULL, '2025-02-08', 1,  1, 'Completed', '2025-02-08T11:05:00'),
-- Paid packages (match the TrainingPackage lines in InvoiceLineItem)
(9,  5002, 3,  2,    '2026-10-03', 5,  5, 'Completed', '2026-10-03T09:15:00'),
(10, 5004, 4,  4,    '2026-10-08', 10, 4, 'Active',    '2026-10-08T11:20:00'),
(11, 5008, 3,  8,    '2026-10-18', 5,  3, 'Active',    '2026-10-18T16:00:00'),
-- 5009 signed up but never visited, so the free assessment expired unused
(12, 5009, 1,  NULL, '2026-11-01', 1,  0, 'Expired',   '2026-11-01T08:30:00'),
-- Invoice 10 is still Pending and 5010 hasn't visited yet
(13, 5010, 10, 10,   '2026-11-05', 3,  0, 'Active',    '2026-11-05T13:20:00');



/* ------------------------------------
				PaymentMethod
-------------------------------------*/

CREATE TABLE PaymentMethod (
    paymentMethodID INT IDENTITY(1,1) NOT NULL,
    customerID INT NOT NULL,
    paymentVendorID INT NOT NULL,
    paymentType VARCHAR(50) NULL,
    walletName VARCHAR(100) NOT NULL,
    vendorWalletID VARCHAR(255) NOT NULL,
    isDefault BIT NULL,
    status VARCHAR(20) NULL,
    CONSTRAINT PK_PaymentMethod PRIMARY KEY CLUSTERED (paymentMethodID ASC),
    CONSTRAINT FK_PaymentMethod_Customer FOREIGN KEY (customerID) REFERENCES Customer (customerID),
    CONSTRAINT FK_PaymentMethod_PaymentVendor FOREIGN KEY (paymentVendorID) REFERENCES PaymentVendor (paymentVendorID));

INSERT INTO PaymentMethod (
    customerID, paymentVendorID, paymentType, walletName,
    vendorWalletID, isDefault, status
)
VALUES
(5001, 1, 'Debit',       'Emma Visa Debit',          'cus_str_5001_w1', 1, 'Active'),
(5002, 1, 'Checking A/C','Liam Checking ACH',        'cus_str_5002_w1', 1, 'Active'),
(5003, 2, 'Debit',       'Sofia Instant Debit',      'np_wal_5003_d1',  1, 'Active'),
(5004, 6, 'Checking A/C','Noah Primary Checking',    'auth_5004_chk01', 1, 'Active'),
(5005, 4, 'ATM',         'Olivia Cash/ATM Wallet',   'pnm_5005_atm01',  1, 'Active'),
(5006, 3, 'Debit',       'Ethan Backup Card',        'spd_5006_deb01',  1, 'Inactive'),
(5007, 7, 'Debit',       'Ava POS Card',             'sq_5007_card01',  0, 'Inactive'),
(5008, 8, 'Checking A/C','Mason Direct Debit',       'gc_5008_dd01',    1, 'Active'),
(5009, 1, 'Debit',       'Isabella Apple/Card Wallet','cus_str_5009_w1',1, 'Active'),
(5010, 5, 'Checking A/C','Lucas ACH Wallet',         'ady_5010_ach01',  1, 'Active');


/* ------------------------------------
				[Transaction]
-------------------------------------*/

GO
 
CREATE TABLE dbo.[Transaction] (
    transactionID INT IDENTITY(1,1) NOT NULL,
    customerID INT NOT NULL,
    paymentMethodID INT NOT NULL,
    paymentVendorID INT NOT NULL,
    transactionStatusID INT NOT NULL,
    externalTransactionID VARCHAR(100) NULL,
    vendorPaymentReference VARCHAR(100) NULL,
    transactionAmount DECIMAL(10,2) NOT NULL,
    transactionFee DECIMAL(10,2) NULL,
    netSettlementAmount DECIMAL(10,2) NULL,
    transactionDateTime DATETIME NOT NULL,
    processedDateTime DATETIME NULL,
    settlementDate DATE NULL,
    CONSTRAINT PK_Transaction PRIMARY KEY CLUSTERED (transactionID ASC),
    CONSTRAINT UQ_Transaction_externalTransactionID UNIQUE NONCLUSTERED (externalTransactionID ASC),
    CONSTRAINT FK_Transaction_Customer FOREIGN KEY (customerID) REFERENCES dbo.Customer (customerID),
    CONSTRAINT FK_Transaction_PaymentMethod FOREIGN KEY (paymentMethodID) REFERENCES dbo.PaymentMethod (paymentMethodID),
    CONSTRAINT FK_Transaction_PaymentVendor FOREIGN KEY (paymentVendorID) REFERENCES dbo.PaymentVendor (paymentVendorID),
    CONSTRAINT FK_Transaction_TransactionStatus FOREIGN KEY (transactionStatusID) REFERENCES dbo.TransactionStatus (transactionStatusID)
);
GO
-- 10 transactions
INSERT INTO dbo.[Transaction] (
    customerID, paymentMethodID, paymentVendorID, transactionStatusID,
    externalTransactionID, vendorPaymentReference, transactionAmount,
    transactionFee, netSettlementAmount, transactionDateTime,
    processedDateTime, settlementDate
)
VALUES
(5001, 1,  1, 5, 'EXT-TXN-9001', 'STR-REF-5001-01',  55.63,  1.91,  53.72, '2026-10-01T08:05:00', '2026-10-01T08:05:02', '2026-10-02'), -- matches Invoice 1 ($55.63, Paid)
(5002, 2,  1, 5, 'EXT-TXN-9002', 'STR-REF-5002-01', 276.06,  8.30, 267.76, '2026-10-03T09:20:00', '2026-10-03T09:20:03', '2026-10-04'), -- matches Invoice 2 ($276.06, Paid)
(5003, 3,  2, 6, 'EXT-TXN-9003', 'NP-REF-5003-01',   27.81,  0.00,   0.00, '2026-10-05T10:35:00', '2026-10-05T10:35:01', NULL),       -- matches Invoice 3 ($27.81, Overdue / Declined)
(5004, 4,  6, 5, 'EXT-TXN-9004', 'AUTH-REF-5004-01',400.00, 11.90, 388.10, '2026-10-08T11:25:00', '2026-10-08T11:25:04', '2026-10-09'), -- Customer 5004 payment #1 toward Invoice 4 ($738.30)
(5004, 4,  6, 5, 'EXT-TXN-9004B','AUTH-REF-5004-02',338.30, 10.11, 328.19, '2026-10-09T10:15:00', '2026-10-09T10:15:03', '2026-10-10'), -- Customer 5004 payment #2 completing Invoice 4 ($738.30)
(5005, 5,  4, 5, 'EXT-TXN-9005', 'PNM-REF-5005-01',  20.32,  1.49,  18.83, '2026-10-10T14:10:00', '2026-10-10T14:10:02', '2026-10-11'), -- matches Invoice 5 ($20.32, Paid)
(5006, 6,  3, 1, 'EXT-TXN-9006', 'SPD-REF-5006-01',  44.94,  1.60,  43.34, '2026-10-12T15:50:00', '2026-10-12T15:50:05', NULL),       -- matches Invoice 6 ($44.94, Pending / In Process)
(5007, 7,  7, 4, 'EXT-TXN-9007', 'SQ-REF-5007-01',   83.46,  2.72,   0.00, '2026-10-15T12:15:00', '2026-10-15T12:15:02', NULL),       -- matches Invoice 7 ($83.46, Void / Reversed)
(5008, 8,  8, 5, 'EXT-TXN-9008', 'GC-REF-5008-01',  390.55,  4.91, 385.64, '2026-10-18T16:05:00', '2026-10-18T16:05:03', '2026-10-20'), -- matches Invoice 8 ($390.55, Paid)
(5009, 9,  1, 5, 'EXT-TXN-9009', 'STR-REF-5009-01',  40.65,  1.48,  39.17, '2026-11-01T08:35:00', '2026-11-01T08:35:02', '2026-11-02'); -- matches Invoice 9 ($40.65, Paid)
GO
 


/* ------------------------------------
			InvoiceTransaction
-------------------------------------*/
CREATE TABLE dbo.InvoiceTransaction (
    invoiceTransactionID INT IDENTITY(1,1) NOT NULL,
    invoiceID INT NOT NULL,
    transactionID INT NOT NULL,
    appliedAmount DECIMAL(10,2) NULL,
    CONSTRAINT PK_InvoiceTransaction PRIMARY KEY CLUSTERED (invoiceTransactionID ASC),
    CONSTRAINT FK_InvoiceTransaction_Invoice FOREIGN KEY (invoiceID) REFERENCES dbo.Invoice (invoiceID),
    CONSTRAINT FK_InvoiceTransaction_Transaction FOREIGN KEY (transactionID) REFERENCES dbo.[Transaction] (transactionID)
);
GO
 
 
-- 10  InvoiceTransaction rows
INSERT INTO dbo.InvoiceTransaction (
    invoiceID, transactionID, appliedAmount
)
VALUES
(1, 1,   55.63), -- Full payment of Invoice 1 ($55.63) via Transaction 1
(2, 2,  276.06), -- Full payment of Invoice 2 ($276.06) via Transaction 2
(3, 3,    0.00), -- Declined Transaction 3 ($0.00 applied) on Invoice 3 ($27.81)
(4, 4,  400.00), -- First partial payment on Invoice 4 ($738.30) via Transaction 4 ($400.00)
(4, 5,  338.30), -- Second partial payment on Invoice 4 ($738.30) via Transaction 5 ($338.30)
(5, 6,   20.32), -- Full payment of Invoice 5 ($20.32) via Transaction 6
(6, 7,   44.94), -- Pending application for Invoice 6 ($44.94) via Transaction 7
(7, 8,    0.00), -- Reversed/Void Transaction 8 ($0.00 applied) on Invoice 7 ($83.46)
(8, 9,  390.55), -- Full payment of Invoice 8 ($390.55) via Transaction 9
(9, 10,  40.65); -- Full payment of Invoice 9 ($40.65) via Transaction 10
GO


/* =====================================================================
   SECTION 8: VIEWS
   ===================================================================== */
GO

CREATE OR ALTER VIEW dbo.vw_AssetStatusByRegion
AS
SELECT
	a.assetTag			AS assetNumber,
	a.assetName,
	a.lastMaintenanceDt,
	l.locNm				AS locationName,
	r.regionName,
	v.vendorName,
	CASE
		WHEN EXISTS (SELECT 1
					 FROM dbo.Maintenance m
					 WHERE m.assetTag = a.assetTag
					   AND m.closedDt IS NULL)
		THEN 'Undergoing Maintenance'
		ELSE 'Functional'
	END					AS status
FROM dbo.Assets a
JOIN dbo.Location l ON l.locID = a.locID
JOIN dbo.Region r ON r.regionNumber = l.regionNumber
LEFT JOIN dbo.Vendor v ON v.vendorID = a.manufacturerID;
GO

SELECT *
FROM dbo.vw_AssetStatusByRegion
ORDER BY regionName, locationName, assetNumber;
GO


CREATE OR ALTER VIEW dbo.vw_CustomerBillingSummary
AS
SELECT c.customerID,
	p.firstName + ' ' + p.lastName AS customerName,
	c.status AS customerStatus,
	COUNT(DISTINCT i.invoiceID) AS invoiceCount,
	ISNULL(SUM(i.totalAmount), 0) AS totalBilled,
	MIN(i.invoiceDate) AS firstInvoiceDate,
	MAX(i.invoiceDate) AS lastInvoiceDate
FROM dbo.Customer c
JOIN dbo.Person p ON p.personID = c.customerID
LEFT JOIN dbo.Invoice i ON i.customerID = c.customerID
                       AND i.invoiceStatus <> 'Void'
GROUP BY c.customerID, p.firstName, p.lastName, c.status;
GO

SELECT * FROM dbo.vw_CustomerBillingSummary ORDER BY totalBilled DESC;
GO

