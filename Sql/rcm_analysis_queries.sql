create database rcm_healthcare;
use rcm_healthcare;
show tables;

select 'claim_line' as table_name, count(*) as total_records from claim_line
union all
select 'claims', count(*) from claims
union all
select 'encounters', count(*) from encounters
union all 
select 'facilities', count(*) from facilities
union all
select 'patients', count(*) from patients
union all
select 'payers', count(*) from payers
union all
select 'providers', count(*) from providers
union all
select 'services', count(*) from services;



SELECT COUNT(*) AS unmatched_patient_ids
FROM claims c
LEFT JOIN patients p
    ON c.patient_id = p.patient_id where c.patient_id is not null and p.patient_id is null;
    
    SELECT
    'claims -> payers' AS relationship,
    COUNT(*) AS unmatched_records
FROM claims c
LEFT JOIN payers p
    ON c.payer_id = p.payer_id
WHERE c.payer_id IS NOT NULL
AND p.payer_id IS NULL

UNION ALL

SELECT
    'claims -> providers',
    COUNT(*)
FROM claims c
LEFT JOIN providers pr
    ON c.provider_id = pr.provider_id
WHERE c.provider_id IS NOT NULL
AND pr.provider_id IS NULL

UNION ALL

SELECT
    'claims -> facilities',
    COUNT(*)
FROM claims c
LEFT JOIN facilities f
    ON c.facility_id = f.facility_id
WHERE c.facility_id IS NOT NULL
AND f.facility_id IS NULL

UNION ALL

SELECT
    'claims -> encounters',
    COUNT(*)
FROM claims c
LEFT JOIN encounters e
    ON c.encounter_id = e.encounter_id
WHERE c.encounter_id IS NOT NULL
AND e.encounter_id IS NULL;

SELECT
    'claim_line -> claims' AS relationship,
    COUNT(*) AS unmatched_records
FROM claim_line cl
LEFT JOIN claims c
    ON cl.claim_id = c.claim_id
WHERE cl.claim_id IS NOT NULL
AND c.claim_id IS NULL

UNION ALL

SELECT
    'claim_line -> services',
    COUNT(*)
FROM claim_line cl
LEFT JOIN services s
    ON cl.service_id = s.service_id
WHERE cl.service_id IS NOT NULL
AND s.service_id IS NULL

UNION ALL

SELECT
    'claim_line -> providers',
    COUNT(*)
FROM claim_line cl
LEFT JOIN providers p
    ON cl.provider_id = p.provider_id
WHERE cl.provider_id IS NOT NULL
AND p.provider_id IS NULL

UNION ALL

SELECT
    'claim_line -> facilities',
    COUNT(*)
FROM claim_line cl
LEFT JOIN facilities f
    ON cl.facility_id = f.facility_id
WHERE cl.facility_id IS NOT NULL
AND f.facility_id IS NULL

UNION ALL

SELECT
    'claim_line -> payers',
    COUNT(*)
FROM claim_line cl
LEFT JOIN payers p
    ON cl.payer_id = p.payer_id
WHERE cl.payer_id IS NOT NULL
AND p.payer_id IS NULL

UNION ALL

SELECT
    'encounters -> patients',
    COUNT(*)
FROM encounters e
LEFT JOIN patients p
    ON e.patient_id = p.patient_id
WHERE e.patient_id IS NOT NULL
AND p.patient_id IS NULL

UNION ALL

SELECT
    'encounters -> providers',
    COUNT(*)
FROM encounters e
LEFT JOIN providers p
    ON e.provider_id = p.provider_id
WHERE e.provider_id IS NOT NULL
AND p.provider_id IS NULL

UNION ALL

SELECT
    'encounters -> facilities',
    COUNT(*)
FROM encounters e
LEFT JOIN facilities f
    ON e.facility_id = f.facility_id
WHERE e.facility_id IS NOT NULL
AND f.facility_id IS NULL

UNION ALL

SELECT
    'encounters -> payers',
    COUNT(*)
FROM encounters e
LEFT JOIN payers p
    ON e.payer_id = p.payer_id
WHERE e.payer_id IS NOT NULL
AND p.payer_id IS NULL

UNION ALL

SELECT
    'providers -> facilities',
    COUNT(*)
FROM providers pr
LEFT JOIN facilities f
    ON pr.facility_id = f.facility_id
WHERE pr.facility_id IS NOT NULL
AND f.facility_id IS NULL

UNION ALL

SELECT
    'patients -> payers',
    COUNT(*)
FROM patients pt
LEFT JOIN payers p
    ON pt.payer_id = p.payer_id
WHERE pt.payer_id IS NOT NULL
AND p.payer_id IS NULL;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT claim_id) AS unique_claims,
    COUNT(DISTINCT patient_id) AS total_patients,
    COUNT(DISTINCT payer_id) AS total_payers,
    COUNT(DISTINCT provider_id) AS total_providers,
    COUNT(DISTINCT facility_id) AS total_facilities
FROM claims;

SELECT
    submitted,
    CASE
        WHEN submitted = 1 THEN 'Submitted'
        WHEN submitted = 0 THEN 'Not Submitted'
        ELSE 'Unknown'
    END AS submission_status,
    COUNT(*) AS total_claims
FROM claims
GROUP BY submitted
ORDER BY total_claims DESC;

select encounter_type, count(*) as total_claims from claims group by encounter_type order by total_claims desc;


select p.payer_id, p.payer_code, p.payer_type, count(c.claim_id) as total_claims from payers p left join claims c on p.payer_id = c.payer_id 
group by p.payer_id, p.payer_code, p.payer_type
order by payer_code asc;

select p.payer_code, count(distinct c.claim_id)
as total_claims, count(distinct case when c.submitted = 1 then c.claim_id end) as submitted_claims,
count(distinct case when c.submitted = 0 then c.claim_id end) as not_submitted_claims
from payers p left join claims c on p.payer_id = c.payer_id
group by p.payer_code order by total_claims desc;

select payer_type, count(distinct p.payer_id) as total_payers,
count(distinct c.claim_id) as total_claims, count(distinct case when c.submitted = 1 then c.claim_id end) as submitted_claims, count(distinct case when c.submitted = 0 then c.claim_id end) as notsubmitted_claims from payers p
left join claims c on p.payer_id = c.payer_id group by p.payer_type order by total_claims desc;

select payer_code, payer_type, timely_filing_days from payers order by timely_filing_days asc;

#Denial finding

Select  line_denied, count(*) as total_rec from claim_line group by line_denied;

select line_carc_code , count(*) as total_rec from claim_line group by line_carc_code order by total_rec;

select line_denied, line_carc_code, count(*) as total_records from claim_line group by line_denied, line_carc_code order by total_records;

select p.payer_code, count(cl.line_id) as total_service,
sum(case when cl.line_denied ='1' then 1 else 0 end) as denied_lines,
sum(case when cl.line_denied = '0' then 1 else 0 end) as non_denied_lines,
sum(case when cl.line_denied = 'Pending' then 1 else 0 end) as pending_lines,

Round(100.0 * sum(case when cl.line_denied = '1' then 1 else 0 end)/
nullif(sum(case when cl.line_denied in ('0','1') then 1 else 0 end),0),2)
as denial_rate_percentage
from claim_line cl 
left join payers p on cl.payer_id = p.payer_id
group by p.payer_id, p.payer_code
order by denied_lines desc;

# provider wise denial analysis 

select pr.provider_id, pr.provider_code, pr.specialty, 
count (cl.line_id) as total_services,

sum(case when cl.line_denied = '1' then 1 else 0 end) as denied_lines,
sum(case when cl.line_denied = '0' then 1 else 0 end) as not_denied_lines,
sum(case when cl.line_denied = 'Pending' then 1 else 0 end) pending_lines,

round(100.0 * sum(case when cl.line_denied ='1' then 1 else 0 end) / nullif(sum(case when cl.line_denied in ('0','1') then 1 else 0 end),0),2) as denial_percentage
from providers pr left join claim_line cl on pr.provider_id = cl.provider_id
group by pr.provider_id, pr.provider_code, pr.specialty 
order by denial_percentage desc;

SELECT
    pr.provider_id,
    pr.provider_code,
    pr.specialty,

    COUNT(cl.line_id) AS total_service_lines,

    SUM(CASE
        WHEN cl.line_denied = '1' THEN 1
        ELSE 0
    END) AS denied_lines,

    SUM(CASE
        WHEN cl.line_denied = '0' THEN 1
        ELSE 0
    END) AS non_denied_lines,

    SUM(CASE
        WHEN cl.line_denied = 'Pending' THEN 1
        ELSE 0
    END) AS pending_lines,

    ROUND(
        100.0 * SUM(CASE
            WHEN cl.line_denied = '1' THEN 1
            ELSE 0
        END)
        /
        NULLIF(SUM(CASE
            WHEN cl.line_denied IN ('0', '1') THEN 1
            ELSE 0
        END), 0),
        2
    ) AS denial_rate_percentage

FROM providers pr

LEFT JOIN claim_line cl
    ON pr.provider_id = cl.provider_id

GROUP BY
    pr.provider_id,
    pr.provider_code,
    pr.specialty

ORDER BY denial_rate_percentage DESC;

# specialty wise analysis 

SELECT
    pr.specialty,

    COUNT(cl.line_id) AS total_service_lines,

    SUM(CASE
        WHEN cl.line_denied = '1' THEN 1
        ELSE 0
    END) AS denied_lines,

    SUM(CASE
        WHEN cl.line_denied = '0' THEN 1
        ELSE 0
    END) AS non_denied_lines,

    SUM(CASE
        WHEN cl.line_denied = 'Pending' THEN 1
        ELSE 0
    END) AS pending_lines,

    ROUND(
        100.0 * SUM(CASE
            WHEN cl.line_denied = '1' THEN 1
            ELSE 0
        END)
        /
        NULLIF(SUM(CASE
            WHEN cl.line_denied IN ('0', '1') THEN 1
            ELSE 0
        END), 0),
        2
    ) AS denial_rate_percentage

FROM providers pr

LEFT JOIN claim_line cl
    ON pr.provider_id = cl.provider_id

GROUP BY pr.specialty

ORDER BY denial_rate_percentage DESC;

select
pr.provider_code,
pr.specialty,
pr.coding_error_rate,

count(cl.line_id) as total_service,

sum(case
when cl.line_denied ='1' then 1
else 0
end) as denied_lines,

round(
100.0 * sum(case
when cl.line_denied ='1' then 1
else 0
end)
/
nullif(sum(case when cl.line_denied in ('0', '1') then 1 
else 0
end), 0),
2
)as actual_denial_rate

from providers pr
left join claim_line cl
on pr.provider_id = cl.provider_id 

group by
pr.provider_id,
pr.provider_code,
pr.specialty,
pr.coding_error_rate

order by pr.coding_error_rate desc;

#Claim Submission & Timely Filing Analysis

select count(*) as total_claims,

sum(case when submitted = '1' then 1 else 0 end) as submitted_claims,
sum(case when submitted = '0' then 1 else 0 end) as not_submitted_claims,

round( 100.0 * sum(case when submitted = '1' then 1 else 0 end) / count(*), 2) as submission_percent from claims;

#claim submission by payer

select p.payer_code, count(c.claim_id) as total_claims,
sum(case when c.submitted = 1 then 1 else 0 end) as submitted_claims,
sum(case when c.submitted = 0 then 1 else 0 end) as not_submitted_claims 
from claims c
left join payers p on c.payer_id = p.payer_id
group by p.payer_id, p.payer_code
order by not_submitted_claims desc;

#Timely filing limit comparison

select p.payer_code, p.timely_filing_days,
count(c.claim_id) as total_claims,
sum(case when c.charge_lag_days > p.timely_filing_days then 1 else 0 end) as beyond_tfl,
sum(case when c.charge_lag_days <= p.timely_filing_days then 1 else 0 end) as within_tfl
from claims c
left join payers p
on c.payer_id = p.payer_id
where c.charge_lag_days is not null and 
p.timely_filing_days is not null  
group by p.payer_id, p.payer_code, p.timely_filing_days
order by beyond_tfl desc;

#Facility Performance Analysis

select f.facility_code, f.facility_type, f.state,
count(c.claim_id) as total_claims,
sum(case when c.submitted = 1 then 1 else 0 end) as submitted_claims,
sum(case when c.submitted = 0 then 1 else 0 end) as not_submitted_claims,

round(avg(c.charge_lag_days),2) as avg_charge_lag_days,
f.registration_error_rate, f.auth_capture_rate,f.billing_backlog_factor
from facilities f left join claims c on f.facility_id = c.facility_id

group by f.facility_id,f.facility_code, f.facility_type, f.state, f.registration_error_rate, f.auth_capture_rate, f.billing_backlog_factor
order by total_claims desc;

#Service-wise claim volume
select s.service_code, s.service_name, s.service_category,
count(cl.line_id) as total_service_lines,
sum(cl.units) as total_units
from services s
left join claim_line cl on s.service_id = cl.service_id
group by s.service_id, s.service_code, s.service_name, s.service_category
order by total_service_lines desc;

#Service-wise financial analysis

select s.service_category,
count(cl.line_id) as total_service_lines,

round(sum(cl.charge_amount),2) as total_charge_amount,
round(sum(cl.allowed_amount),2) as total_allowed_amount,
round(avg(cl.charge_amount),2) as avg_charge_amount,
round(avg(cl.allowed_amount),2) as avg_allowed_amount

from services s
left join claim_line cl on s.service_id = cl.service_id
group by s.service_category
order by total_charge_amount desc;


#Service-wise denial analysis
#Business question: Which medical service categories have higher denial rates?

SELECT
    s.service_category,

    COUNT(cl.line_id) AS total_service_lines,

    SUM(CASE
        WHEN cl.line_denied = '1' THEN 1
        ELSE 0
    END) AS denied_lines,

    SUM(CASE
        WHEN cl.line_denied = '0' THEN 1
        ELSE 0
    END) AS non_denied_lines,

    SUM(CASE
        WHEN cl.line_denied = 'Pending' THEN 1
        ELSE 0
    END) AS pending_lines,

    ROUND(
        100.0 * SUM(CASE
            WHEN cl.line_denied = '1' THEN 1
            ELSE 0
        END)
        /
        NULLIF(SUM(CASE
            WHEN cl.line_denied IN ('0', '1') THEN 1
            ELSE 0
        END), 0),
        2
    ) AS denial_rate_percentage

FROM services s

LEFT JOIN claim_line cl
    ON s.service_id = cl.service_id

GROUP BY s.service_category

ORDER BY denial_rate_percentage DESC;

#Modifier and Coding Analysis

select 	s.service_category, 
count(cl.line_id) as total_service,
sum(case when s.needs_modifier = 1 then 1 else 0 end) as Mod_required,
sum(case when s.needs_modifier =1 and cl.modifier_missing = 1 then 1 else 0 end) as missing_mod,

ROUND(
100.0 * SUM(
CASE 
     WHEN s.needs_modifier = 1 
     AND cl.modifier_missing = 1 THEN 1 
     ELSE 0 
     END
)
/
NULLIF(
SUM(
    CASE
    
        WHEN s.needs_modifier = 1 THEN 1 
        ELSE 0 
        END 
      ),0
	),
    2) as missing_modifier_percent

from claim_line cl
left join services s on cl.service_id = s.service_id
group by s.service_category 
order by missing_modifier_percent desc;

#Monthly claim volume
#Business question: How many claims are generated each month?alter

select date_format(service_date, '%Y-%M') as claim_month,
count(claim_id) as total_claims,
sum(case when submitted = 1 then 1 else 0 end) as submitted_claims,
sum(case when submitted = 0 then 1 else 0 end) as not_submitted_claims
from claims
group by date_format(service_date, '%Y-%M')
order by not_submitted_claims desc;


#Monthly billed charges

select date_format(c.service_date, '%y-%m') as claim_month,
count(distinct c.claim_id) as total_claims,
round(sum(cl.charge_amount),2) as total_charge_amount,
round(sum(cl.allowed_amount),2) as total_allowed_amount

from claims c left join claim_line cl on c.claim_id = cl.claim_id
group by claim_month
order by total_charge_amount desc;

Select claim_status, count(*) as Total_claims, sum(case when claim_status = "denied" then 1 else 0 end) as Fully_denied_claims,
sum(case when claim_status ="partially denied" then 1 else 0 end) as Partially_denied
from claims GROUP BY claim_status;

select  count(distinct service_id) as Total_service from  services;