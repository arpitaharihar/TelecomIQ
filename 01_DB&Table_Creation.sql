#Project : TelecomIQ
#telecom customer churn & revenue analytics

Create database telecomiq_db;

use telecomiq_db;

Show Databases;

select database();

#1.Create Customers Table 
create table customers(
   customer_id int primary key,
   first_name varchar(50) not null,
   last_name varchar(50) not null,
   age int,
   gender varchar(10),
   city varchar(50),
   join_date DATE,
   customer_type varchar(20)
);

show tables;

describe customers;

#2.Create Plan Table
create table plans(
  plan_id int primary key,
  plan_name varchar(50) not null,
  monthly_price decimal(10,2),
  date_limit_gb decimal(10,2),
  call_limit_minutes int,
  validaty_days int
);

alter table plans rename column date_limit_gb to data_limit_gb;

describe plans;

#3.create table subscriptions
CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(20) NOT NULL,
    churn_reason VARCHAR(100),

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    FOREIGN KEY (plan_id)
        REFERENCES plans(plan_id)
);



#4.Create table Recharges
create table recharges(
   recharge_id int  primary key auto_increment,
   customer_id int not null,
   recharge_amount decimal(10,2) not null,
   recharge_date date not null,
   payment_method varchar(30),
   recharge_status varchar(20),
   foreign key (customer_id) references customers(customer_id)
);

#5.create table usage_records
create table usage_records(
  usage_id int primary key auto_increment,
  customer_id int not null,
  usage_date date,
  call_minute decimal(10,2),
  data_used_gb decimal(10,2),
  sms_count int,
  
   FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);


#6.create table service_incidents
CREATE TABLE service_incidents (
    incident_id INT PRIMARY KEY AUTO_INCREMENT,
    incident_type VARCHAR(50) NOT NULL,
    affected_city VARCHAR(50),
    start_time DATETIME NOT NULL,
    end_time DATETIME,
    severity VARCHAR(20),
    incident_status VARCHAR(20)
);

#7.create table complaints 
create table complaints(
   complaint_id int primary key auto_increment,
   customer_id int not null,
   incident_id int,
   complaint_type varchar(50),
   complaint_date date not null,
   resolution_date date,
   status varchar(20),
   priority varchar(20),
   
   foreign key (customer_id) references customers(customer_id),
   foreign key (incident_id) references service_incidents(incident_id)
);

show tables;

#8.create table campaigns
create table campaigns(
 campaigns_id int primary key auto_increment,
 campaigns_name varchar(100) not null,
 offer_type varchar(50),
 discount_amount decimal(10,2),
 start_date date not null,
 end_date date,
 campaign_budget decimal(12,2)
);

alter table campaigns rename column campaigns_id  to campaign_id;

alter table campaigns rename column campaigns_name to campaign_name;

describe campaigns;

#9.create table customer_campaign
create table customer_campaign(
customer_campaign_id int primary key auto_increment,
customer_id int not null,
campaign_id int not null,
sent_date date not null,
response_status varchar(30),
offer_accepted boolean,

foreign key (customer_id) references customers(customer_id),
foreign key (campaign_id) references campaigns(campaign_id)
); 

#10.create payment table
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    recharge_id INT NOT NULL,
    payment_amount DECIMAL(10,2) NOT NULL,
    payment_date DATETIME NOT NULL,
    payment_status VARCHAR(20),
    payment_method VARCHAR(30),

    FOREIGN KEY (recharge_id)
        REFERENCES recharges(recharge_id)
);
drop table plan;
show tables;
describe payments;
