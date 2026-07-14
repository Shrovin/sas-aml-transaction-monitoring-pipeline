%include "&ROOT./sas/00_setup.sas";

proc sql;
    create table work.monthly_totals as
    select
        c.customer_id,
        c.customer_name,
        c.expected_monthly_volume,
        d.month_num,
        d.year_num,
        sum(f.amount) as actual_volume
    from dw.fact_transactions as f
    inner join dw.dim_customer as c on f.customer_key = c.customer_key
    inner join dw.dim_date as d on f.date_key = d.date_key
    group by c.customer_id, c.customer_name, c.expected_monthly_volume, d.month_num, d.year_num;
quit;

proc sql;
    create table work.velocity_hits as
    select
        customer_id,
        customer_name,
        expected_monthly_volume,
        actual_volume,
        actual_volume / expected_monthly_volume as volume_ratio
    from work.monthly_totals
    having calculated volume_ratio >= 3;
quit;

data work.velocity_alerts;
    length rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.velocity_hits;
    amount = actual_volume;
    rule_name = "VELOCITY_ANOMALY";
    details = catx(" ", "Actual monthly volume", put(actual_volume, dollar12.), "is", put(volume_ratio, 4.1),
                   "x expected volume of", put(expected_monthly_volume, dollar12.));
    keep customer_id customer_name amount details rule_name;
run;

data dw.fact_alerts;
    length alert_id $10 rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.ctr_alerts work.structuring_alerts work.high_risk_alerts work.rapid_movement_alerts work.velocity_alerts;
    alert_id = cats("AL", put(_n_, z4.));
    keep alert_id rule_name customer_id customer_name amount alert_date details;
run;

proc print data=dw.fact_alerts;
run;