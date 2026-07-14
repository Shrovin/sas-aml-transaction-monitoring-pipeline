%include "&ROOT./sas/00_setup.sas";

proc sql;
    create table work.ctr_hits as
    select
        c.customer_id,
        c.customer_name,
        f.date_key,
        sum(f.amount) as daily_cash_total
    from dw.fact_transactions as f
    inner join dw.dim_customer as c on f.customer_key = c.customer_key
    where f.transaction_type in ("Cash Deposit", "Cash Withdrawal")
    group by c.customer_id, c.customer_name, f.date_key
    having calculated daily_cash_total >= 10000;
quit;

data dw.fact_alerts;
    length alert_id $10 rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.ctr_hits;
    alert_id  = cats("AL", put(_n_, z4.));
    rule_name = "CTR_THRESHOLD";
    details   = catx(" ", "Same-day cash total of $", put(daily_cash_total, dollar12.), "on date_key", put(date_key, 8.));
    keep alert_id rule_name customer_id customer_name date_key daily_cash_total details;
run;

proc print data=dw.fact_alerts;
run;