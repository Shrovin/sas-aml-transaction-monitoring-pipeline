%include "&ROOT./sas/00_setup.sas";

proc sql;
    create table work.near_threshold as
    select f.transaction_id, c.customer_id, c.customer_name, d.calendar_date, f.amount
    from dw.fact_transactions as f
    inner join dw.dim_customer as c on f.customer_key = c.customer_key
    inner join dw.dim_date as d on f.date_key = d.date_key
    where f.transaction_type = "Cash Deposit" and f.amount >= 7500 and f.amount < 10000;
quit;

proc sql;
    create table work.structuring_hits as
    select
        customer_id,
        customer_name,
        count(*) as num_transactions,
        sum(amount) as total_amount,
        min(calendar_date) as first_date format=yymmdd10.,
        max(calendar_date) as last_date format=yymmdd10.,
        calculated last_date - calculated first_date as day_span
    from work.near_threshold
    group by customer_id, customer_name
    having calculated num_transactions >= 3 and calculated day_span <= 6;
quit;

data work.structuring_alerts;
    length alert_id $10 rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.structuring_hits;
    alert_id  = cats("AL", put(_n_ + 100, z4.));
    rule_name = "STRUCTURING";
    details   = catx(" ", put(num_transactions, 2.), "cash deposits totaling", put(total_amount, dollar12.), "within", put(day_span, 3.), "days - all under $10,000");
    keep alert_id rule_name customer_id customer_name total_amount details;
run;

proc append base=dw.fact_alerts data=work.structuring_alerts force;
run;

proc print data=dw.fact_alerts;
run;