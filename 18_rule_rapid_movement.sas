%include "&ROOT./sas/00_setup.sas";

proc sql;
    create table work.rapid_movement as
    select
        cin.customer_id,
        cin.customer_name,
        din.calendar_date  as inflow_date  format=yymmdd10.,
        fin.amount         as inflow_amount,
        dout.calendar_date as outflow_date format=yymmdd10.,
        fout.amount        as outflow_amount,
        dout.calendar_date - din.calendar_date as days_between
    from dw.fact_transactions as fin
    inner join dw.dim_customer as cin on fin.customer_key = cin.customer_key
    inner join dw.dim_date as din on fin.date_key = din.date_key
    inner join dw.fact_transactions as fout on fin.customer_key = fout.customer_key
    inner join dw.dim_date as dout on fout.date_key = dout.date_key
    where fin.transaction_type in ("Wire In", "Cash Deposit")
      and fout.transaction_type in ("Wire Out", "Cash Withdrawal")
      and fin.amount >= 20000
      and fout.amount >= 0.8 * fin.amount
      and dout.calendar_date > din.calendar_date
      and dout.calendar_date - din.calendar_date <= 3;
quit;

data work.rapid_movement_alerts;
    length rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.rapid_movement;
    amount     = outflow_amount;
    alert_date = outflow_date;
    rule_name  = "RAPID_MOVEMENT";
    details = catx(" ", "Inflow of", put(inflow_amount, dollar12.), "followed by outflow of",
                   put(outflow_amount, dollar12.), "just", put(days_between, 3.), "day(s) later");
    keep customer_id customer_name amount alert_date details rule_name;
run;

data dw.fact_alerts;
    length alert_id $10 rule_name $20 customer_id $10 customer_name $40 details $200;
    set work.ctr_alerts work.structuring_alerts work.high_risk_alerts work.rapid_movement_alerts;
    alert_id = cats("AL", put(_n_, z4.));
    keep alert_id rule_name customer_id customer_name amount alert_date details;
run;

proc print data=dw.fact_alerts;
run;