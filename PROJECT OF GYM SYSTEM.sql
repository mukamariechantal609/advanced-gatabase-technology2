
-- Database: gym_db

---/ MUKANDAYISENGA MARIE CHANTAL
---/ REG:224019567

---/ STUDENT 15 – Gym Membership and Attendance Tracking System Case Study Description 

---/ This Gym Management System records members, subscriptions, trainers, training sessions, attendance logs, and payments. Each member is assigned a trainer, attends multiple sessions, and pays periodic fees.
---/  Tables to Create 
---/ 1. Member(MemberID, FullName, Gender, Phone, Email, JoinDate) 
---/ 2. Trainer(TrainerID, FullName, Specialty, Contact, Salary) 
---/ 3. Subscription(SubscriptionID, MemberID, StartDate, EndDate, PlanType, Status) 
---/ 4. Session(SessionID, TrainerID, MemberID, SessionDate, Duration, Type) 
---/ 5. Attendance(AttendanceID, SessionID, Status, CheckInTime, CheckOutTime)
---/  6. Payment(PaymentID, SubscriptionID, Amount, PaymentDate, Method) 

---/ Relationships 
---/ • Trainer → Session (1:N) 
---/ • Member → Subscription (1:N)
 ---/ • Subscription → Payment (1:N)
 ---/ • Session → Attendance (1:N)
 ---/ • Member → Session (1:N) 

---/Tasks to Perform 

---/ 1. Define all tables with referential integrity constraints.
 ---/ 2. Enforce CHECK on session duration and payment amount (>0).
 ---/ 3. Insert at least 5 trainers and 10 members.
 ---/ 4. Retrieve total sessions conducted by each trainer.
 ---/ 5. Update subscription status after expiration.
 ---/ 6. Calculate monthly revenue collected from memberships. 
---/ 7. Create a view listing most active members based on attendance.
---/  8. Implement a trigger to record payment reminder when due date approaches.



---/ Case Study Title:  Gym Membership and Attendance Tracking System

---/ 1. Introduction
---/ This case study presents the design of a Gym Management System intended to manage and track members, trainers, subscriptions, training sessions, attendance records, and payments. The system provides a comprehensive database solution that ensures efficient data storage, integrity, and retrieval for daily gym operations.
---/ 2. Objectives
---/ The main objectives of the system are to:
---/ •	Maintain accurate member and trainer records.
---/ •	Monitor training sessions and attendance.
---/ •	Track member subscriptions and payments.
---/ •	Generate reports such as revenue summaries and attendance statistics.
---/ •	Automate reminders for payment due dates.
---/ 3. Database Design
---/ The system consists of six interrelated tables: Member, Trainer, Subscription, Session, Attendance, and Payment. Referential integrity is enforced using primary and foreign keys to ensure consistency across relationships.

---/ Table	Description	Key Fields

---/ Member	Stores personal details of gym members	MemberID (PK)
---/ Trainer	Contains information about gym trainers	TrainerID (PK)
---/ Subscription	Tracks member subscriptions	SubscriptionID (PK), MemberID (FK)
---/ Session	Records training sessions	SessionID (PK), TrainerID (FK), MemberID (FK)
---/ Attendance	Logs attendance per session	AttendanceID (PK), SessionID (FK)
---/ Payment	Stores all payment records	PaymentID (PK), SubscriptionID (FK)

---/ 4. Entity Relationships

---/ •	Trainer–Session: One trainer can conduct multiple sessions.
---/ •	Member–Subscription: One member can have multiple subscriptions.
---/ •	Subscription–Payment: A single subscription can have several payments.
---/ •	Session–Attendance: Each session can have multiple attendance records.
---/ •	Member–Session: One member can attend multiple sessions.

---/ 5. Constraints

---/ •	CHECK constraints ensure data validity:
---/ o	Session.Duration > 0
---/o	Payment.Amount > 0
---/ •	Referential integrity is enforced through foreign key relationships.

---/ 6. Key Operations

---/ 1.	Table Creation: All tables created with primary and foreign keys.
---/ 2.	Data Insertion: Insert records for at least 5 trainers and 10 members.

---/ 3.	Reporting:

---/ o	Total sessions per trainer.
---/ o	Monthly revenue reports.
---/ No	Most active members (view based on attendance).

---/ 4.	Maintenance:

---/ o	Automatic update of expired subscription statuses.
---/ o	Trigger to generate payment reminders before due dates.

---/ 7. Conclusion

---/ The Gym Membership and Attendance Tracking System provides a structured and efficient approach to managing gym operations. By enforcing data integrity and automating key processes, the system enhances operational efficiency, minimizes errors, and supports strategic decision-making.


CREATE DATABASE gym_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'English_United States.1252'
    LC_CTYPE = 'English_United States.1252'
    LOCALE_PROVIDER = 'libc'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1
    IS_TEMPLATE = False;

	-- Table: public.member

-- DROP TABLE IF EXISTS public.member;

CREATE TABLE IF NOT EXISTS public.member
(
    memberid integer NOT NULL DEFAULT nextval('member_memberid_seq'::regclass),
    fullname character varying(100) COLLATE pg_catalog."default" NOT NULL,
    gender character varying(10) COLLATE pg_catalog."default",
    phone character varying(20) COLLATE pg_catalog."default",
    email character varying(100) COLLATE pg_catalog."default",
    joindate date DEFAULT CURRENT_DATE,
    CONSTRAINT member_pkey PRIMARY KEY (memberid),
    CONSTRAINT member_email_key UNIQUE (email)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.member
    OWNER to postgres;

-- Table: public.subscription

-- DROP TABLE IF EXISTS public.subscription;

CREATE TABLE IF NOT EXISTS public.subscription
(
    subscriptionid integer NOT NULL DEFAULT nextval('subscription_subscriptionid_seq'::regclass),
    memberid integer,
    startdate date,
    enddate date,
    plantype character varying(30) COLLATE pg_catalog."default",
    status character varying(20) COLLATE pg_catalog."default",
    CONSTRAINT subscription_pkey PRIMARY KEY (subscriptionid),
    CONSTRAINT subscription_memberid_fkey FOREIGN KEY (memberid)
        REFERENCES public.member (memberid) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.subscription
    OWNER to postgres;

-- Trigger: payment_reminder_trigger

-- DROP TRIGGER IF EXISTS payment_reminder_trigger ON public.subscription;

CREATE OR REPLACE TRIGGER payment_reminder_trigger
    BEFORE INSERT OR UPDATE 
    ON public.subscription
    FOR EACH ROW
    EXECUTE FUNCTION public.payment_reminder();

-- Trigger: trigger_payment_reminder

-- DROP TRIGGER IF EXISTS trigger_payment_reminder ON public.subscription;

CREATE OR REPLACE TRIGGER trigger_payment_reminder
    AFTER INSERT OR UPDATE 
    ON public.subscription
    FOR EACH ROW
    EXECUTE FUNCTION public.payment_reminder();
	-- Table: public.trainer

-- DROP TABLE IF EXISTS public.trainer;

CREATE TABLE IF NOT EXISTS public.trainer
(
    trainerid integer NOT NULL DEFAULT nextval('trainer_trainerid_seq'::regclass),
    fullname character varying(100) COLLATE pg_catalog."default" NOT NULL,
    specialty character varying(50) COLLATE pg_catalog."default",
    contact character varying(50) COLLATE pg_catalog."default",
    salary numeric(10,2),
    CONSTRAINT trainer_pkey PRIMARY KEY (trainerid)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.trainer
    OWNER to postgres;

	-- Table: public.session

-- DROP TABLE IF EXISTS public.session;

CREATE TABLE IF NOT EXISTS public.session
(
    sessionid integer NOT NULL DEFAULT nextval('session_sessionid_seq'::regclass),
    trainerid integer,
    memberid integer,
    sessiondate date,
    duration integer,
    type character varying(30) COLLATE pg_catalog."default",
    CONSTRAINT session_pkey PRIMARY KEY (sessionid),
    CONSTRAINT session_memberid_fkey FOREIGN KEY (memberid)
        REFERENCES public.member (memberid) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT session_trainerid_fkey FOREIGN KEY (trainerid)
        REFERENCES public.trainer (trainerid) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT session_duration_check CHECK (duration > 0)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.session
    OWNER to postgres;

-- Table: public.payment

-- DROP TABLE IF EXISTS public.payment;

CREATE TABLE IF NOT EXISTS public.payment
(
    paymentid integer NOT NULL DEFAULT nextval('payment_paymentid_seq'::regclass),
    subscriptionid integer,
    amount numeric(10,2),
    paymentdate date,
    method character varying(30) COLLATE pg_catalog."default",
    CONSTRAINT payment_pkey PRIMARY KEY (paymentid),
    CONSTRAINT payment_subscriptionid_fkey FOREIGN KEY (subscriptionid)
        REFERENCES public.subscription (subscriptionid) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT payment_amount_check CHECK (amount > 0::numeric)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.payment
    OWNER to postgres;

	-- Table: public.attendance

-- DROP TABLE IF EXISTS public.attendance;

CREATE TABLE IF NOT EXISTS public.attendance
(
    attendanceid integer NOT NULL DEFAULT nextval('attendance_attendanceid_seq'::regclass),
    sessionid integer,
    status character varying(20) COLLATE pg_catalog."default",
    checkintime timestamp without time zone,
    checkouttime timestamp without time zone,
    CONSTRAINT attendance_pkey PRIMARY KEY (attendanceid),
    CONSTRAINT attendance_sessionid_fkey FOREIGN KEY (sessionid)
        REFERENCES public.session (sessionid) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.attendance
    OWNER to postgres;

	

	

	

	
	
	