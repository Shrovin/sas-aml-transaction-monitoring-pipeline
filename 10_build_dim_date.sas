%include "&ROOT./sas/00_setup.sas";

data dw.dim_date;
    format calendar_date yymmdd10.;
    do calendar_date = "01may2026"d to "31aug2026"d;
        date_key    = input(put(calendar_date, yymmddn8.), 8.);
        day_of_week = put(calendar_date, downame9.);
        day_num     = day(calendar_date);
        month_num   = month(calendar_date);
        month_name  = put(calendar_date, monname9.);
        year_num    = year(calendar_date);
        is_weekend  = (weekday(calendar_date) in (1,7));
        output;
    end;
run;

proc print data=dw.dim_date (obs=10);
run;