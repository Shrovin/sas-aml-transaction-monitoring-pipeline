%include "&ROOT./sas/00_setup.sas";

data raw.high_risk_countries;
    infile datalines dlm=',';
    length country_name $30 risk_level $6;
    input country_name $ risk_level $;
    datalines;
Iran,High
North Korea,High
Russia,High
Myanmar,High
Afghanistan,High
Syria,High
Yemen,High
;
run;

proc print data=raw.high_risk_countries;
run;