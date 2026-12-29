create database if not exists medical_appointment;
use medical_appointment;
select count(*) as row_count from appointment_data;
select * from appointment_data limit 10;

#adding lead_days column
alter table appointment_data
add column lead_time_days INT;
update appointment_data
set lead_time_days = datediff(date(AppointmentDay), date(ScheduledDay));

#deleting negative lead_time_days
select min(lead_time_days) as min_lead,max(lead_time_days) as max_lead from appointment_data;
select * from appointment_data where lead_time_days<0;
delete from appointment_data where lead_time_days<0;

#overall No_show rate
select No_show,
count(*) as total_appointmnet,
round(count(*)*100/(select count(*)from appointment_data),2) as percentage_of_table
from appointment_data group by No_show;

#No_show rate of neighbourhood
select Neighbourhood,
count(*) as total_appointment,
round(sum(case when No_show='Yes' then 1 else 0 end)*100/count(*),2)as no_show_rate,
rank() over(order by round(sum(case when No_show='Yes' then 1 else 0 end)*100/count(*),2)desc)as risk_rank
from appointment_data group by Neighbourhood
having count(*)>=100
order by no_show_rate desc
limit 15;

#weekdays affecting No_show
select 
dayname(AppointmentDay) as appointment_day,
count(*) as total_appointment,
sum(case when No_show='Yes' then 1 else 0 end) as no_show,
round(sum(case when No_show='Yes' then 1 else 0 end)*100/count(*),2) as rate_of_no_show
from appointment_data
group by dayname(AppointmentDay)
order by rate_of_no_show desc;

#No_show_rate by patient age
select
case
when Age between 0 and 12 then 'child'
when Age between 13 and 19 then 'teen'
when Age between 20 and 39 then 'young adult'
when Age between 40 and 59 then 'adult'
else 'senior' end as age_group,
count(*) as total_appointment,
round(sum(case when No_show='Yes' then 1 else 0 end)*100/count(*),2) as no_show_rate
from appointment_data
group by age_group
order by no_show_rate desc;

#no_show_rate by lead_time_days
select case
when lead_time_days =0 then 'same day'
when lead_time_days between 1 and 3 then 'short(1-3 days)'
when lead_time_days between 4 and 7 then 'in a week(4-7 days)'
else 'long(8+ days)'
end as lead_days_group,
count(*)as total_appointment,
round(sum(case when No_show='Yes' then 1 else 0 end)*100/count(*),2) as no_show_rate
from appointment_data
group by lead_days_group
order by no_show_rate desc;

#No_show by sms_recevied
select case
when SMS_received=1 then 'SMS received'
else 'no SMS'
end as sms_status,
count(*) as total_appointmnet,
round(sum(case when No_show='Yes' then 1 else 0 end)*100/count(*),2) as no_show_rate
from appointment_data
group by sms_status;

select * from appointment_data;

#patient risk scoring

create view appointment_risk as with  patient_history as(
select
PatientId,
AppointmentID,
AppointmentDay,
Neighbourhood,
lead_time_days,
SMS_received,
Scholarship,
No_show,
count(*) over(
partition by PatientId
order by AppointmentDay
rows between unbounded preceding and 1 preceding)as prior_appointment,
sum(case when No_show='Yes'then 1 else 0 end) over(
partition by PatientId
Order by AppointmentDay
rows between unbounded preceding and 1 preceding) as prior_no_show
from appointment_data
)
select
PatientId,
AppointmentID,
AppointmentDay,
Neighbourhood,
lead_time_days,
prior_appointment,
prior_no_show,
round(prior_no_show/nullif(prior_appointment,0),2)as prior_no_show_rate,
case
when prior_appointment=0 then 'new_patient-monitor'
when(prior_no_show/nullif(prior_appointment,0))>=0.5 or lead_time_days>=8 then 'High_risk'
when(prior_no_show/nullif(prior_appointment,0))>=0.2 or lead_time_days between 4 and 7 then 'Medium_risk'
else'Low_risk'
end as risk_tier
from patient_history;

select * from appointment_risk;

