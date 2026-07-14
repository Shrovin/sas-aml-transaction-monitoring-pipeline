%include "&ROOT./sas/00_setup.sas";

data dw.dim_customer;
    set stage.customers;
    customer_key   = _n_;
    effective_date = onboarding_date;
    end_date       = "31dec9999"d;
    is_current     = 1;
    format effective_date end_date yymmdd10.;
run;

proc print data=dw.dim_customer;
run;