%include "&ROOT./sas/00_setup.sas";

data raw.accounts;
    infile datalines dlm=',';
    length account_id $10 customer_id $10 account_type $12 branch_id $6;
    input account_id $ customer_id $ account_type $ branch_id $ open_date :mmddyy10.;
    format open_date yymmdd10.;
    datalines;
A1001,C0001,Checking,BR01,03/16/2019
A1002,C0002,Savings,BR02,06/02/2020
A1003,C0003,Business,BR01,01/11/2018
A1004,C0004,Checking,BR03,09/24/2021
A1005,C0004,Business,BR03,09/24/2021
A1006,C0005,Checking,BR02,05/15/2022
A1007,C0006,Checking,BR01,02/03/2015
A1008,C0007,Savings,BR04,11/12/2020
A1009,C0008,Business,BR03,07/08/2019
A1010,C0009,Checking,BR02,04/05/2021
A1011,C0010,Savings,BR04,08/20/2023
A1012,C0011,Business,BR01,12/02/2017
A1013,C0012,Checking,BR03,03/04/2016
A1014,C0013,Savings,BR02,10/11/2014
A1015,C0014,Checking,BR04,06/07/2020
A1016,C0015,Business,BR03,01/02/2022
;
run;

proc print data=raw.accounts;
run;