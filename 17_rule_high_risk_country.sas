%include "&ROOT./sas/00_setup.sas";

proc sql;
    create table work.high_risk_hits as
    select
        c.customer_id,
        c.customer_name,
        d.calendar_date as alert_date format=yymmdd10.,
        f.amount,
        f.counterparty_country
    from dw.fact_transactions as f
    inner join dw.dim_customer as c on f.customer_key = c.customer_key
    inner join dw.dim_date as d on f.date_key = d.date_key
    inner join stage.high_risk_countries as h on f.counterparty_country = h.country_name;
quit;

data work.high_risk_alerts;
    length rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.high_risk_hits;
    rule_name = "HIGH_RISK_COUNTRY";
    details = catx(" ", "Transaction of", put(amount, dollar12.), "involving high-risk country:", counterparty_country);
    keep customer_id customer_name amount alert_date details rule_name;
run;

data dw.fact_alerts;
    length alert_id $10 rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.ctr_alerts work.structuring_alerts work.high_risk_alerts;
    alert_id = cats("AL", put(_n_, z4.));
    keep alert_id rule_name customer_id customer_name amount alert_date details;
run;

proc print data=dw.fact_alerts;
run;