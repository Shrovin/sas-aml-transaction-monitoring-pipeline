%include "&ROOT./sas/00_setup.sas";

/* Step 1: close out John Smith's current row */
data dw.dim_customer;
    set dw.dim_customer;
    if customer_id = "C0001" and is_current = 1 then do;
        end_date   = today() - 1;
        is_current = 0;
    end;
    format effective_date end_date yymmdd10.;
run;

/* Step 2: figure out the next available surrogate key */
proc sql noprint;
    select max(customer_key) into :max_key trimmed from dw.dim_customer;
quit;

/* Step 3: insert his new, updated version */
data _new_version;
    set stage.customers (where=(customer_id = "C0001"));
    customer_key   = &max_key + 1;
    risk_rating    = "High";
    effective_date = today();
    end_date       = "31dec9999"d;
    is_current     = 1;
    format effective_date end_date yymmdd10.;
run;

proc append base=dw.dim_customer data=_new_version force;
run;

proc print data=dw.dim_customer;
    where customer_id = "C0001";
run;