
create database pennu_sql_project;
use  pennu_sql_project;


/* Sheet 1
Import table from sheet 1- customer income status
set customer criteria based on applicant income
*/


select * from country_state;
select * from customer_det;
select * from customer_income;
select * from loan_status;
select * from region_info;

show tables;

/*Criteria
Applicant income >15,000 = grade a
Applicant income >9,000 = grade b
Applicant income >5000 = middle class customer
Otherwise low class
(Create this as new table)*/

-- task 1 --

select * from customer_income;

select loan_id,`customer id`, applicantincome,
if (applicantincome > 15000 , 'grade A',
if (applicantincome > 9000 , 'grade B',
if (applicantincome > 5000 , 'Middle class Customer', 'Low Class')))
as customer_grade from  customer_income;

-- create table

create table customer_grade
select loan_id,`customer id`, applicantincome,
if (applicantincome > 15000 , 'grade A',
if (applicantincome > 9000 , 'grade B',
if (applicantincome > 5000 , 'Middle class Customer', 'Low Class')))
as customer_grade from  customer_income;

select * from customer_grade;    -- table 1 (output)

/* Monthly interest percentage 
Criteria
Applicant income <5000 rural=3%
Applicant income <5000 semi rural=3.5%
Applicant income <5000 urban=5%
Applicant income <5000 semi urban= 2.5%
Otherwise =7%  */

-- task 2 --

select * from customer_income;

select *, round(if (applicantincome <5000,
if(property_area = 'rural', 3/100,
if(property_area = 'semi rural',3.5/100,
if(property_area = 'urban', 5/100,
if(property_area = 'semi urban',2.5/100, null)))), 7/100),3)as monthly_interest
from customer_income;


create table monthly_interest select *,
round(if (applicantincome <5000,
if(property_area = 'rural', 3/100,
if(property_area = 'semi rural',3.5/100,
if(property_area = 'urban', 5/100,
if(property_area = 'semi urban',2.5/100, null)))), 7/100),3)as monthly_interest
from customer_income;

select* from monthly_interest;   -- table 2 (output)

--  Create row level trigger for loan amt 
-- Loan amt null = loan still processing

-- task 3 --

delimiter //
create trigger Loan_amount  before insert 
on loan_status  for each row
begin
if new.loanamount is null then
set new.loanamount = "Loan Still Processing";
end if ;
end //
delimiter ;

select * from loan_status
where loanamount is null;
update loan_status set loanamount = 'Loan still Processing'
where loanamount is null;

select * from loan_status;
-- Create statement level trigger for cibil score
-- task 4
-- primary table

create table cibil_score_status (loan_id varchar(50), customer_id varchar(50), 
loanamount varchar(50), loan_amount_term varchar(50), `cibil score` int);

-- secondary table

create table  remark_detail (loan_id varchar(50), cibil_score_status varchar(50));

select * from cibil_score_status;
select * from remark_detail;

delimiter //
create trigger cibil_status after insert 
on cibil_score_status for each row
begin
if new.`cibil score` >900 then
insert into  remark_detail(loan_id, cibil_score_status)
values(new.loan_id, 'High Cibil Score');
elseif new.`cibil score` >750 then
insert into  remark_detail(loan_id, cibil_score_status)
values(new.loan_id, 'No Penalty');
elseif new.`cibil score` >0 then
insert into  remark_detail(loan_id, cibil_score_status)
values(new.loan_id, 'Penalty');
else
insert into  remark_detail(loan_id, cibil_score_status)
values(new.loan_id, 'Rejected');
end if;
end //
delimiter ;

update cibil_score_status set loanamount = 'Loan still Processing'
where loanamount is null;

insert into cibil_score_status select * from loan_status;
 select * from loan_status;
 select * from remark_detail ;
show triggers;


select * from cibil_score_status;
 
 -- select * from cibil_score_status, remark_detail;
 
 -- task 5
 
 select * from cibil_score_status as CSS join  remark_detail as RD
 on CSS.loan_id = RD.loan_id;
 
 create table loan_cibil_status select CSS.*,RD.cibil_score_status
 from cibil_score_status as CSS join  remark_detail as RD
 on CSS.loan_id = RD.loan_id;
 
 update loan_cibil_status set loanamount = 'Loan still Processing'
where loanamount is null;
 
 select * from loan_cibil_status ;
 
 -- Then delete the reject and loan still processing customers
 
 delete from loan_cibil_status 
 where loanamount = 'Loan still Processing'
 or cibil_score_status = 'rejected';
 
  select * from loan_cibil_status ;

 
 -- Update loan as integers
 alter table loan_cibil_status modify loanamount int;
 describe loan_cibil_status;
 
 -- task 6
 
 select * from  monthly_interest;
 select * from loan_cibil_status;
 
 -- output
 
 select t1.*,t2.monthly_interest from
 loan_cibil_status as t1  join  monthly_interest as t2
 on t1.loan_id = t2.loan_id;
 
 
 create table join_monthly_interest
  select t1.*,t2.monthly_interest from
 loan_cibil_status as t1  join  monthly_interest as t2
 on t1.loan_id = t2.loan_id;
 
 -- Calculate monthly interest amt and annual interest amt based on loan amt
 
 select *, 
 (loanamount * monthly_interest)as mon_interest,
  (loanamount * monthly_interest * 12)as annual_interest
  from  join_monthly_interest;


create table customer_interest select *, 
 (loanamount * monthly_interest)as mon_interest,
  (loanamount * monthly_interest * 12)as annual_interest
  from  join_monthly_interest;

-- output
SELECT * FROM customer_interest;
-- Update gender and age based on customer id 

select * from customer_det;

update customer_det set gender = 'male'
where gender is null;


select * from customer_det;

alter table country_state rename column `load id` to loan_id;

select * from country_state;

-- Join all the 5 tables without repeating the fields - output 1 

select * from loan_cibil_status as LCS
 join customer_income as CI on LCS.loan_id = CI.loan_id
 join customer_det as CD on LCS.loan_id = CD.loan_id
 join  country_state as CS on LCS.loan_id = CS.loan_id
 join region_info as RI on CS.region_id = RI.region_id;
 
 
select * from country_state;
select * from customer_det;
select * from customer_income;
select * from loan_status;
select * from region_info;
 
select LCS.*, CI.applicantincome, CI.coapplicantincome, CI.property_area, CI.loan_status,
CD.customer_name, CD.gender, CD.age,CD.married, CD.education, CD.self_employed, CD.region_id,
CS.segment, CS.state,CS.postal_code,RI.region from loan_cibil_status as LCS
join customer_income as CI on LCS.loan_id = CI.loan_id
 join customer_det as CD on LCS.loan_id = CD.loan_id
 join  country_state as CS on LCS.loan_id = CS.loan_id
 join region_info as RI on CS.region_id = RI.region_id;
 
 create table final_output_report 
 select LCS.*, CI.applicantincome, CI.coapplicantincome, CI.property_area, CI.loan_status,
CD.customer_name, CD.gender, CD.age,CD.married, CD.education, CD.self_employed, CD.region_id,
CS.segment, CS.state,CS.postal_code,RI.region  from loan_cibil_status as LCS
join customer_income as CI on LCS.loan_id = CI.loan_id
 join customer_det as CD on LCS.loan_id = CD.loan_id
 join  country_state as CS on LCS.loan_id = CS.loan_id
 join region_info as RI on CS.region_id = RI.region_id;
 
 select * from final_output_report;   -- output 1
 
 -- find the mismatch details using joins  (output)
 
 select CI.*, CS.customer_name, CS.region_id, CS.postal_code, CS.segment, CS.state,
 CD.gender,CD.age,CD.married, CD.education, CD.self_employed, CD.region_id,
  LCS.loanamount, LCS.loan_amount_term, LCS.`cibil score`, LCS.cibil_score_status
 from customer_income CI
 left join country_state as CS on CI.loan_id = CS.loan_id
 left join customer_det as CD on CS.loan_id  = CD.loan_id
 left join loan_cibil_status LCS on CI.loan_id = LCS.loan_id
 where LCS.loan_id is null;
 
 
 create table Mismatch_report
 select CI.*, CS.customer_name, CS.region_id, CS.postal_code, CS.segment, CS.state,
 CD.gender,CD.age,CD.married, CD.education, CD.self_employed,
 LCS.loanamount, LCS.loan_amount_term, LCS.`cibil score`, LCS.cibil_score_status
 from customer_income CI
 left join country_state as CS on CI.loan_id = CS.loan_id
 left join customer_det as CD on CS.loan_id  = CD.loan_id
 left join loan_cibil_status LCS on CI.loan_id = LCS.loan_id
 where LCS.loan_id is null;

 select * from Mismatch_report;  -- output 2
 
 -- Filtering information using inner join
-- Filter high cibil score 
select * from loan_cibil_status;
select * from loan_cibil_status
where cibil_score_status = 'high cibil score';     

create table High_cibil_score select * from loan_cibil_status
where cibil_score_status = 'high cibil score';     

select * from  High_cibil_score;      -- output 3

-- Filter home office and corporate
select * from country_state;
select  * from country_state
where segment in ('Home Office', 'Corporate');

create table Filter_segment 
select  * from country_state
where segment in ('Home Office', 'Corporate');

select * from Filter_segment;    -- output 4

-- Store all the outputs as procedure


delimiter //
create procedure Project_output()
begin
select * from customer_grade;
select * from customer_interest;
select * from final_output_report;   
select * from Mismatch_report;       
select * from  High_cibil_score;     
select * from Filter_segment;    
end //
delimiter ;

call Project_output;    