-- FraudLens Seed Data
USE fraudlens;

-- Branches
INSERT INTO branches (branch_name, branch_code, city, state, ifsc_code, manager_name) VALUES
('Mumbai Main', 'MUM001', 'Mumbai', 'Maharashtra', 'FRDL0000001', 'Rajesh Kumar'),
('Delhi Central', 'DEL001', 'Delhi', 'Delhi', 'FRDL0000002', 'Priya Sharma'),
('Bengaluru Tech Park', 'BLR001', 'Bengaluru', 'Karnataka', 'FRDL0000003', 'Suresh Reddy'),
('Chennai Marina', 'CHE001', 'Chennai', 'Tamil Nadu', 'FRDL0000004', 'Lakshmi Iyer'),
('Hyderabad Hitech', 'HYD001', 'Hyderabad', 'Telangana', 'FRDL0000005', 'Venkat Rao'),
('Pune Hinjewadi', 'PUN001', 'Pune', 'Maharashtra', 'FRDL0000006', 'Amit Deshmukh'),
('Kolkata Park St', 'KOL001', 'Kolkata', 'West Bengal', 'FRDL0000007', 'Debashis Roy'),
('Jaipur City', 'JAI001', 'Jaipur', 'Rajasthan', 'FRDL0000008', 'Mahesh Joshi'),
('Ahmedabad SG', 'AHM001', 'Ahmedabad', 'Gujarat', 'FRDL0000009', 'Nilesh Patel'),
('Lucknow Gomti', 'LKO001', 'Lucknow', 'Uttar Pradesh', 'FRDL0000010', 'Arun Mishra');

-- Customers (50 realistic Indian customers)
INSERT INTO customers (first_name, last_name, email, phone, date_of_birth, gender, pan_number, kyc_status, risk_rating, occupation, annual_income, city, state, pin_code) VALUES
('Aarav','Mehta','aarav.mehta@gmail.com','9876543210','1990-03-15','MALE','ABCPM1234A','VERIFIED','LOW','Software Engineer',1800000,'Mumbai','Maharashtra','400001'),
('Diya','Sharma','diya.sharma@yahoo.com','9876543211','1988-07-22','FEMALE','BCDSM5678B','VERIFIED','LOW','Data Analyst',1200000,'Delhi','Delhi','110001'),
('Vihaan','Patel','vihaan.patel@outlook.com','9876543212','1995-11-01','MALE','CDEPP9012C','VERIFIED','MEDIUM','Business Owner',3500000,'Ahmedabad','Gujarat','380001'),
('Ananya','Reddy','ananya.reddy@gmail.com','9876543213','1992-01-30','FEMALE','DEFAR3456D','VERIFIED','LOW','Doctor',2500000,'Hyderabad','Telangana','500001'),
('Arjun','Singh','arjun.singh@gmail.com','9876543214','1985-05-18','MALE','EFGAS7890E','VERIFIED','LOW','Manager',2000000,'Delhi','Delhi','110002'),
('Ishita','Iyer','ishita.iyer@gmail.com','9876543215','1993-09-12','FEMALE','FGHII2345F','VERIFIED','LOW','Architect',1600000,'Chennai','Tamil Nadu','600001'),
('Kabir','Joshi','kabir.joshi@gmail.com','9876543216','1991-04-25','MALE','GHIJK6789G','VERIFIED','LOW','Teacher',800000,'Jaipur','Rajasthan','302001'),
('Saanvi','Das','saanvi.das@gmail.com','9876543217','1994-12-05','FEMALE','HIJSD1234H','VERIFIED','LOW','Consultant',2200000,'Kolkata','West Bengal','700001'),
('Reyansh','Kumar','reyansh.kumar@gmail.com','9876543218','1987-08-19','MALE','IJKLK5678I','PENDING','HIGH','Trader',5000000,'Mumbai','Maharashtra','400002'),
('Aisha','Khan','aisha.khan@gmail.com','9876543219','1996-02-14','FEMALE','JKLMK9012J','VERIFIED','LOW','Designer',1000000,'Bengaluru','Karnataka','560001'),
('Vivaan','Gupta','vivaan.gupta@gmail.com','9876543220','1989-06-30','MALE','KLMNG3456K','VERIFIED','LOW','Accountant',1400000,'Lucknow','Uttar Pradesh','226001'),
('Myra','Nair','myra.nair@gmail.com','9876543221','1997-10-08','FEMALE','LMNON7890L','VERIFIED','LOW','HR Manager',1500000,'Bengaluru','Karnataka','560002'),
('Aditya','Rao','aditya.rao@gmail.com','9876543222','1986-03-27','MALE','MNOPR2345M','VERIFIED','MEDIUM','CFO',8000000,'Mumbai','Maharashtra','400003'),
('Prisha','Menon','prisha.menon@gmail.com','9876543223','1998-08-11','FEMALE','NOPQM6789N','VERIFIED','LOW','Student',200000,'Chennai','Tamil Nadu','600002'),
('Dhruv','Chopra','dhruv.chopra@gmail.com','9876543224','1990-01-20','MALE','OPQRC1234O','VERIFIED','LOW','Marketing Lead',1700000,'Delhi','Delhi','110003'),
('Kavya','Pillai','kavya.pillai@gmail.com','9876543225','1993-05-16','FEMALE','PQRSP5678P','VERIFIED','LOW','Lawyer',3000000,'Pune','Maharashtra','411001'),
('Rohan','Verma','rohan.verma@gmail.com','9876543226','1988-11-09','MALE','QRSTV9012Q','VERIFIED','LOW','Civil Engineer',1300000,'Pune','Maharashtra','411002'),
('Anvi','Saxena','anvi.saxena@gmail.com','9876543227','1995-07-03','FEMALE','RSTUS3456R','VERIFIED','LOW','Pharmacist',900000,'Jaipur','Rajasthan','302002'),
('Arnav','Mishra','arnav.mishra@gmail.com','9876543228','1984-09-28','MALE','STUVM7890S','PENDING','HIGH','Day Trader',4500000,'Delhi','Delhi','110004'),
('Siya','Bose','siya.bose@gmail.com','9876543229','1999-04-17','FEMALE','TUVWB2345T','VERIFIED','LOW','Content Writer',700000,'Kolkata','West Bengal','700002'),
('Karthik','Sundaram','karthik.s@gmail.com','9876543230','1991-12-22','MALE','UVWXS6789U','VERIFIED','LOW','Product Manager',2100000,'Chennai','Tamil Nadu','600003'),
('Riya','Agarwal','riya.agarwal@gmail.com','9876543231','1994-06-08','FEMALE','VWXYA1234V','VERIFIED','LOW','UX Designer',1100000,'Bengaluru','Karnataka','560003'),
('Ayaan','Tiwari','ayaan.tiwari@gmail.com','9876543232','1987-02-25','MALE','WXYZT5678W','VERIFIED','MEDIUM','Stock Broker',6000000,'Mumbai','Maharashtra','400004'),
('Navya','Choudhary','navya.ch@gmail.com','9876543233','1996-10-31','FEMALE','XYZAC9012X','VERIFIED','LOW','Dentist',1800000,'Hyderabad','Telangana','500002'),
('Dev','Kulkarni','dev.kulkarni@gmail.com','9876543234','1990-08-14','MALE','YZABK3456Y','VERIFIED','LOW','DevOps Engineer',2000000,'Pune','Maharashtra','411003'),
('Tara','Hegde','tara.hegde@gmail.com','9876543235','1993-01-06','FEMALE','ZABCH7890Z','VERIFIED','LOW','Journalist',850000,'Bengaluru','Karnataka','560004'),
('Shaurya','Pandey','shaurya.p@gmail.com','9876543236','1985-04-19','MALE','ABCDP2345A','VERIFIED','LOW','Professor',1200000,'Lucknow','Uttar Pradesh','226002'),
('Kiara','Malhotra','kiara.m@gmail.com','9876543237','1997-09-23','FEMALE','BCDEM6789B','VERIFIED','LOW','Event Planner',950000,'Delhi','Delhi','110005'),
('Advait','Shenoy','advait.s@gmail.com','9876543238','1992-07-07','MALE','CDEFS1234C','VERIFIED','LOW','Data Scientist',2400000,'Bengaluru','Karnataka','560005'),
('Ira','Banerjee','ira.banerjee@gmail.com','9876543239','1994-11-15','FEMALE','DEFGB5678D','VERIFIED','LOW','Nurse',600000,'Kolkata','West Bengal','700003'),
('Ritvik','Garg','ritvik.g@gmail.com','9876543240','1989-03-02','MALE','EFGHG9012E','VERIFIED','MEDIUM','Import/Export',7000000,'Ahmedabad','Gujarat','380002'),
('Nisha','Kapoor','nisha.kapoor@gmail.com','9876543241','1991-06-18','FEMALE','FGHIK3456F','VERIFIED','LOW','Interior Designer',1300000,'Mumbai','Maharashtra','400005'),
('Yash','Thakur','yash.thakur@gmail.com','9876543242','1986-12-09','MALE','GHIJT7890G','VERIFIED','LOW','Pilot',3200000,'Delhi','Delhi','110006'),
('Mira','Chatterjee','mira.ch@gmail.com','9876543243','1998-05-21','FEMALE','HIJKC2345H','VERIFIED','LOW','Researcher',750000,'Kolkata','West Bengal','700004'),
('Pranav','Desai','pranav.d@gmail.com','9876543244','1990-10-13','MALE','IJKLD6789I','VERIFIED','LOW','Sales Director',2600000,'Ahmedabad','Gujarat','380003'),
('Zara','Sheikh','zara.sheikh@gmail.com','9876543245','1995-02-28','FEMALE','JKLMS1234J','VERIFIED','LOW','Photographer',800000,'Mumbai','Maharashtra','400006'),
('Siddharth','Nath','sid.nath@gmail.com','9876543246','1988-08-04','MALE','KLMNN5678K','VERIFIED','CRITICAL','Unemployed',100000,'Delhi','Delhi','110007'),
('Anika','Dutta','anika.d@gmail.com','9876543247','1993-04-10','FEMALE','LMNOD9012L','VERIFIED','LOW','Chef',700000,'Chennai','Tamil Nadu','600004'),
('Harsh','Bhatt','harsh.bhatt@gmail.com','9876543248','1987-01-16','MALE','MNOPB3456M','VERIFIED','LOW','Contractor',2800000,'Ahmedabad','Gujarat','380004'),
('Pooja','Yadav','pooja.y@gmail.com','9876543249','1996-07-29','FEMALE','NOPQY7890N','VERIFIED','LOW','Bank Clerk',500000,'Jaipur','Rajasthan','302003'),
('Aakash','Chauhan','aakash.c@gmail.com','9876543250','1984-11-25','MALE','OPQRC2345O','PENDING','HIGH','Crypto Trader',9000000,'Mumbai','Maharashtra','400007'),
('Divya','Raghavan','divya.r@gmail.com','9876543251','1992-09-07','FEMALE','PQRSR6789P','VERIFIED','LOW','Veterinarian',1100000,'Chennai','Tamil Nadu','600005'),
('Manish','Dubey','manish.d@gmail.com','9876543252','1989-05-13','MALE','QRSTD1234Q','VERIFIED','LOW','Mechanic',450000,'Lucknow','Uttar Pradesh','226003'),
('Sneha','Patil','sneha.p@gmail.com','9876543253','1997-03-08','FEMALE','RSTUV5678R','VERIFIED','LOW','Physiotherapist',850000,'Pune','Maharashtra','411004'),
('Vikram','Sethi','vikram.s@gmail.com','9876543254','1986-06-22','MALE','STUVS9012S','VERIFIED','MEDIUM','Real Estate Agent',4000000,'Delhi','Delhi','110008'),
('Neha','Jain','neha.jain@gmail.com','9876543255','1994-08-30','FEMALE','TUVWJ3456T','VERIFIED','LOW','Scientist',1900000,'Bengaluru','Karnataka','560006'),
('Gaurav','Bhat','gaurav.b@gmail.com','9876543256','1991-12-01','MALE','UVWXB7890U','VERIFIED','LOW','Electrician',400000,'Hyderabad','Telangana','500003'),
('Trisha','Roy','trisha.r@gmail.com','9876543257','1998-10-19','FEMALE','VWXYR2345V','VERIFIED','LOW','Animator',750000,'Kolkata','West Bengal','700005'),
('Nikhil','Srivastava','nikhil.s@gmail.com','9876543258','1985-07-14','MALE','WXYZA6789W','VERIFIED','LOW','Operations Head',3100000,'Pune','Maharashtra','411005'),
('Aditi','Goswami','aditi.g@gmail.com','9876543259','1993-02-11','FEMALE','XYZAG1234X','VERIFIED','LOW','Graphic Designer',900000,'Jaipur','Rajasthan','302004');

-- Merchants
INSERT INTO merchants (merchant_name, merchant_category, mcc_code, city, state, risk_level) VALUES
('Amazon India','E-Commerce','5411','Mumbai','Maharashtra','LOW'),
('Flipkart','E-Commerce','5411','Bengaluru','Karnataka','LOW'),
('Swiggy','Food Delivery','5812','Bengaluru','Karnataka','LOW'),
('Zomato','Food Delivery','5812','Delhi','Delhi','LOW'),
('BigBazaar','Groceries','5411','Mumbai','Maharashtra','LOW'),
('DMart','Groceries','5411','Pune','Maharashtra','LOW'),
('Croma','Electronics','5732','Mumbai','Maharashtra','LOW'),
('Reliance Digital','Electronics','5732','Mumbai','Maharashtra','LOW'),
('BookMyShow','Entertainment','7922','Mumbai','Maharashtra','LOW'),
('MakeMyTrip','Travel','4722','Delhi','Delhi','MEDIUM'),
('IRCTC','Travel','4112','Delhi','Delhi','LOW'),
('Apollo Pharmacy','Healthcare','5912','Chennai','Tamil Nadu','LOW'),
('Tanishq','Jewelry','5944','Chennai','Tamil Nadu','MEDIUM'),
('Shell Petrol','Fuel','5541','Mumbai','Maharashtra','LOW'),
('HP Petrol','Fuel','5541','Delhi','Delhi','LOW'),
('Starbucks India','Restaurant','5814','Mumbai','Maharashtra','LOW'),
('PVR Cinemas','Entertainment','7832','Delhi','Delhi','LOW'),
('Urban Company','Services','7299','Bengaluru','Karnataka','LOW'),
('PhonePe Merchant','Digital Wallet','6012','Bengaluru','Karnataka','LOW'),
('Paytm Mall','E-Commerce','5411','Delhi','Delhi','MEDIUM'),
('Uber India','Transportation','4121','Bengaluru','Karnataka','LOW'),
('Ola Cabs','Transportation','4121','Mumbai','Maharashtra','LOW'),
('Myntra','Fashion','5651','Bengaluru','Karnataka','LOW'),
('Nykaa','Beauty','5977','Mumbai','Maharashtra','LOW'),
('LensKart','Optical','8043','Delhi','Delhi','LOW'),
('Decathlon India','Sports','5941','Bengaluru','Karnataka','LOW'),
('IKEA India','Home Furnishing','5712','Hyderabad','Telangana','LOW'),
('Jio Mart','Groceries','5411','Mumbai','Maharashtra','LOW'),
('Zepto','Quick Commerce','5411','Mumbai','Maharashtra','LOW'),
('Blinkit','Quick Commerce','5411','Delhi','Delhi','LOW'),
('CryptoExchange XY','Cryptocurrency','6051','Mumbai','Maharashtra','HIGH'),
('OffshoreGaming.bet','Online Gambling','7995','Mumbai','Maharashtra','HIGH'),
('QuickLoan247','Lending','6153','Delhi','Delhi','HIGH'),
('UnknownMerchant1','Miscellaneous','9999','Mumbai','Maharashtra','HIGH'),
('ShadyElectronics','Electronics','5732','Delhi','Delhi','HIGH');

-- Accounts (One for each of the first 50 customers)
INSERT INTO accounts (customer_id, account_number, account_type, balance, currency, status, branch_id)
SELECT 
    customer_id, 
    CONCAT('ACC', 100000 + customer_id), 
    CASE WHEN customer_id % 3 = 0 THEN 'SAVINGS' ELSE 'CURRENT' END,
    100000.00 + (customer_id * 500),
    'INR',
    'ACTIVE',
    (customer_id % 10) + 1
FROM customers 
LIMIT 50;

-- Devices (One trusted device for each customer)
INSERT INTO devices (customer_id, device_type, device_fingerprint, device_model, os, browser, is_trusted)
SELECT 
    customer_id,
    CASE WHEN customer_id % 2 = 0 THEN 'MOBILE' ELSE 'DESKTOP' END,
    SHA2(CONCAT('FINGERPRINT', customer_id), 256),
    CASE WHEN customer_id % 2 = 0 THEN 'iPhone 15' ELSE 'MacBook Pro' END,
    CASE WHEN customer_id % 2 = 0 THEN 'iOS' ELSE 'macOS' END,
    'Safari',
    TRUE
FROM customers
LIMIT 50;
