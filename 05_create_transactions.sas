%include "&ROOT./sas/00_setup.sas";

data raw.transactions;
    infile datalines dlm=',';
    length transaction_id $10 account_id $10 transaction_type $16 counterparty_country $30;
    input transaction_id $ account_id $ transaction_date :mmddyy10. transaction_type $ amount counterparty_country $;
    format transaction_date yymmdd10.;
    datalines;
T20001,A1001,06/02/2026,Cash Deposit,9000,United States
T20002,A1001,06/03/2026,Cash Deposit,8700,United States
T20003,A1001,06/04/2026,Cash Deposit,9300,United States
T20004,A1002,06/05/2026,ACH,4000,United States
T20005,A1002,06/20/2026,Cash Deposit,3500,United States
T20006,A1003,06/06/2026,Wire Out,20000,United Arab Emirates
T20007,A1003,06/18/2026,Wire In,15000,United Arab Emirates
T20008,A1004,06/05/2026,Wire Out,50000,Russia
T20009,A1005,06/06/2026,Wire In,10000,Russia
T20010,A1006,06/10/2026,Cash Deposit,12000,United States
T20011,A1006,06/25/2026,ACH,3000,United States
T20012,A1007,06/09/2026,Wire In,20000,United States
T20013,A1007,06/22/2026,Cash Withdrawal,4000,United States
T20014,A1008,06/07/2026,ACH,7000,China
T20015,A1008,06/21/2026,Cash Deposit,1000,United States
T20016,A1009,06/08/2026,Wire Out,25000,Iran
T20017,A1009,06/09/2026,Wire Out,4500,Iran
T20018,A1010,06/15/2026,Cash Deposit,6000,United States
T20019,A1010,06/15/2026,Cash Deposit,5000,United States
T20020,A1011,06/03/2026,ACH,5000,United States
T20021,A1011,06/07/2026,ACH,6000,United States
T20022,A1011,06/14/2026,Cash Deposit,9500,United States
T20023,A1012,06/01/2026,Wire In,45000,United States
T20024,A1012,06/02/2026,Wire Out,44000,Cayman Islands
T20025,A1012,06/19/2026,ACH,3000,United States
T20026,A1013,06/04/2026,Wire In,18000,Mali
T20027,A1013,06/20/2026,Cash Withdrawal,2000,United States
T20028,A1014,06/05/2026,ACH,2500,United States
T20029,A1014,06/19/2026,Cash Deposit,500,United States
T20030,A1015,06/06/2026,ACH,8500,United States
T20031,A1015,06/20/2026,Cash Deposit,1000,United States
T20032,A1016,06/12/2026,Wire Out,60000,North Korea
T20033,A1016,06/13/2026,Cash Withdrawal,5000,United States
T20034,A1002,2026-07-01,ACH,-1500,United States
T20003,A1001,06/04/2026,Cash Deposit,9300,United States
;
run;

proc print data=raw.transactions;
run;