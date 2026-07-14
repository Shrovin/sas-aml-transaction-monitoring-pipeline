%include "&ROOT./sas/00_setup.sas";  /* re-runs libname assignments so this program works standalone */

data raw.customers;
    infile datalines dlm=',';
    length customer_id $10 customer_name $40 country_of_residence $30
           citizenship_country $30 occupation $30 is_pep $1 risk_rating $6;
    input customer_id $ customer_name $ country_of_residence $ citizenship_country $
          occupation $ is_pep $ expected_monthly_volume risk_rating $
          onboarding_date :mmddyy10.;
    format onboarding_date yymmdd10.;
    datalines;
C0001,John Smith,United States,United States,Teacher,N,4000,Low,03/15/2019
C0002,Maria Garcia,Spain,Spain,Accountant,N,6000,Low,06/01/2020
C0003,Ahmed Al-Farsi,United Arab Emirates,United Arab Emirates,Business Owner,N,25000,Medium,01/10/2018
C0004,Elena Petrova,Russia,Russia,Import Export Trader,N,40000,High,09/23/2021
C0005,David Okafor,Nigeria,Nigeria,Consultant,N,15000,Medium,05/14/2022
C0006,Sarah Johnson,United States,United States,Senator,Y,20000,High,02/02/2015
C0007,Li Wei,China,China,Software Engineer,N,8000,Low,11/11/2020
C0008,Fatima Noor,Iran,Iran,Trader,N,30000,High,07/07/2019
C0009,Carlos Mendes,Brazil,Brazil,Doctor,N,7000,Low,04/04/2021
C0010,Grace Kim,South Korea,South Korea,Student,N,1500,Low,08/19/2023
C0011,Robert Chen,United States,China,Real Estate Investor,N,50000,Medium,12/01/2017
C0012,Amara Diallo,Mali,Mali,Government Official,Y,18000,High,03/03/2016
C0013,James Park,United States,United States,Retired,N,3000,Low,10/10/2014
C0014,Yuki Tanaka,Japan,Japan,Engineer,N,9000,Low,06/06/2020
C0015,Viktor Ivanov,North Korea,North Korea,Trader,N,60000,High,01/01/2022
;
run;

proc print data=raw.customers;
run;