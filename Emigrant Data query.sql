SELECT TOP (1000) [Country]
      ,[YearInQuestion]
      ,[PopulationImmigrated]
  FROM [master].[dbo].[ImmigrantData11]

select * 
from ImmigrantData11

select sum(PopulationImmigrated) as TotalEmigrants
from ImmigrantData11

-- creating new table for emigrants

create table ImmigrantDataUpdated (
 CountryUpdated varchar(50)
      ,YearUpdated varchar(50)
      ,PopulationUpdated varchar(50)
  )

  -- ImmigrantDataUpdated is for emigrants
  insert into ImmigrantDataUpdated
select distinct Country, YearInQuestion, PopulationImmigrated
from ImmigrantData11

select *
from ImmigrantDataUpdated


    select CountryUpdated, YearUpdated, cast(PopulationUpdated as int) as PopulatedUpdatedInt
    from ImmigrantDataUpdated

    -- determining the total amount of people who were born in one country but now stay in another
    select sum(cast(PopulationUpdated as bigint)) as TotalEmigrant
    from ImmigrantDataUpdated

    -- determining total emigrants per country since 1990
    select CountryUpdated, Sum(cast(PopulationUpdated as bigint)) as EmigrantsPerCountry
from ImmigrantDataUpdated
Group by CountryUpdated
order by CountryUpdated

-- determining total emigrants for each year since 1990
select YearUpdated, Sum(cast(PopulationUpdated as bigint)) as EmigrantsPerYear
from ImmigrantDataUpdated
Group By YearUpdated
order by YearUpdated

-- creating new table for actual immigrants
-- NewImmigrantData is actually for immigrants
-- Country, YearImmigrated, PopulationImmigrated, are for immigrants
create table NewImmigrantData (
Country varchar(50)
      ,YearImmigrated varchar(50)
      ,PopulationImmigrated varchar(50)
      )

    BULK INSERT NewImmigrantData
FROM 'C:\Users\USER\Downloads\total-number-of-international-immigrants11.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2 -- if your CSV has headers
    );

    select *
    FROM  NewImmigrantData

    select *
    from ImmigrantDataUpdated

    select *
    FROM  NewImmigrantData
    inner join ImmigrantDataUpdated
    ON NewImmigrantData.Country = ImmigrantDataUpdated.CountryUpdated
    and NewImmigrantData.YearImmigrated = ImmigrantDataUpdated.YearUpdated

    -- Question 1: What is the total number of immigrants recorded across all years

    select sum(cast(PopulationImmigrated as bigint)) as TotalImmigrantsSince1990
    from NewImmigrantData

    -- Question 2: What is the total number of emigrants recorded across all years?
    select sum(cast(PopulationUpdated as bigint)) as TotalEmigrantsSince1990
    from ImmigrantDataUpdated

    -- Question 3: What was the total number of immigrants in the year 2000?
    select sum(cast(PopulationImmigrated as bigint)) as TotalImmigrantsIn2000
    from NewImmigrantData
    where YearImmigrated = '2000'

    -- Question 4: Which country had the highest number of immigrants in 2010?
    
    select Country, sum(cast(PopulationImmigrated as bigint)) as TotalImmigrantsIn2010
    from NewImmigrantData
    where country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    and YearImmigrated = '2010'
    group by Country
    order by TotalImmigrantsIn2010 desc
    
    -- Question 5: which country had the lowest number of emigrants in 1995?

      select CountryUpdated, sum(cast(PopulationUpdated as bigint)) as TotalEmigrantsIn1995
    from ImmigrantDataUpdated
    where CountryUpdated not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    and YearUpdated = '1995'
    group by CountryUpdated
    order by TotalEmigrantsIn1995 asc

    -- Question 6: Show the total immigrants per year (global level)
    select YearImmigrated, sum(cast(PopulationImmigrated as bigint)) as TotalGlobalImmigrants
    from NewImmigrantData
    group by YearImmigrated
    order by YearImmigrated

    -- Question 7: Show the total emigrants per year (global level)
    select YearUpdated, sum(cast(PopulationUpdated as bigint)) as TotalGlobalEmigrants
    from ImmigrantDataUpdated
    group by YearUpdated
    order by YearUpdated

    -- Question 8: For a given country, show the trend of emigrants over the years
    -- Nigeria
    Select YearUpdated, Sum(cast(PopulationUpdated as bigint)) as TotalCountryEmigrants
    from ImmigrantDataUpdated 
    where CountryUpdated = 'Nigeria'
    group by YearUpdated
    order by YearUpdated
   
   -- United States

   Select YearUpdated, Sum(cast(PopulationUpdated as bigint)) as TotalCountryEmigrants
    from ImmigrantDataUpdated 
    where CountryUpdated = 'United States'
    group by YearUpdated
    order by YearUpdated

    --Venezuela

    Select YearUpdated, Sum(cast(PopulationUpdated as bigint)) as TotalCountryEmigrants
    from ImmigrantDataUpdated 
    where CountryUpdated = 'Venezuela'
    group by YearUpdated
    order by YearUpdated

    -- Afghanistan
    Select YearUpdated, Sum(cast(PopulationUpdated as bigint)) as TotalCountryEmigrants
    from ImmigrantDataUpdated 
    where CountryUpdated = 'Afghanistan'
    group by YearUpdated
    order by YearUpdated


-- Question 9: For a given country, show the total number of immigrants over the years
-- Europe
    select YearImmigrated, sum(cast(PopulationImmigrated as bigint)) as TotalCountryImmigrants
    from NewImmigrantData
    where Country = 'Europe'
    Group by YearImmigrated
    order by YearImmigrated

    -- United Kingdom
    select YearImmigrated, sum(cast(PopulationImmigrated as bigint)) as TotalCountryImmigrants
    from NewImmigrantData
    where Country = 'United Kingdom'
    Group by YearImmigrated
    order by YearImmigrated

    -- United States
    select YearImmigrated, sum(cast(PopulationImmigrated as bigint)) as TotalCountryImmigrants
    from NewImmigrantData
    where Country = 'United States'
    Group by YearImmigrated
    order by YearImmigrated

    -- Nigeria
    select YearImmigrated, sum(cast(PopulationImmigrated as bigint)) as TotalCountryImmigrants
    from NewImmigrantData
    where Country = 'Nigeria'
    Group by YearImmigrated
    order by YearImmigrated

    -- Question 10: which 5 countries had the highest total immigrants between 2000-2010?
    select top 5 Country, sum(cast(PopulationImmigrated as bigint)) as TotalCountryImmigrants
    from NewImmigrantData
    where YearImmigrated between 2000 and 2010
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    group by Country
    order by TotalCountryImmigrants desc

    -- Question 11: For Each country, calculate net migration = immigrants - emigrants
    -- Nigeria
    select 
    imm.Country, imm.YearImmigrated, sum(cast(PopulationImmigrated as bigint)) - sum(cast(PopulationUpdated as bigint)) as NetImmigration
    from NewImmigrantData imm
    join ImmigrantDataUpdated emm
    on imm.Country = emm.CountryUpdated
    and imm.YearImmigrated = emm.YearUpdated
    where imm.Country = 'Nigeria'
    group by imm.Country, imm.YearImmigrated
    order by imm.YearImmigrated

    -- Senegal
    select 
    imm.Country, imm.YearImmigrated, sum(cast(PopulationImmigrated as bigint)) - sum(cast(PopulationUpdated as bigint)) as NetImmigration
    from NewImmigrantData imm
    join ImmigrantDataUpdated emm
    on imm.Country = emm.CountryUpdated
    and imm.YearImmigrated = emm.YearUpdated
    where imm.Country = 'Senegal'
    group by imm.Country, imm.YearImmigrated
    order by imm.YearImmigrated

    --United Kingdom
    select 
    imm.Country, imm.YearImmigrated, sum(cast(PopulationImmigrated as bigint)) - sum(cast(PopulationUpdated as bigint)) as NetImmigration
    from NewImmigrantData imm
    join ImmigrantDataUpdated emm
    on imm.Country = emm.CountryUpdated
    and imm.YearImmigrated = emm.YearUpdated
    where imm.Country = 'United Kingdom'
    group by imm.Country, imm.YearImmigrated
    order by imm.YearImmigrated

  --  Question 12: Which country had the highest net positive migration in 2015?
   select 
   top 5 imm.Country, sum(cast(PopulationImmigrated as bigint)) - sum(cast(PopulationUpdated as bigint)) as NetImmigration
    from NewImmigrantData imm
    join ImmigrantDataUpdated emm
    on imm.Country = emm.CountryUpdated
    and imm.YearImmigrated = emm.YearUpdated
    where imm.YearImmigrated = '2015' 
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    group by imm.Country
    order by NetImmigration desc

     --  Question 13: Which country had the highest net negative migration in 2015?
     select
     top 20 imm.Country, sum(cast(PopulationImmigrated as bigint)) - sum(cast(PopulationUpdated as bigint)) as NetImmigration
    from NewImmigrantData imm
    join ImmigrantDataUpdated emm
    on imm.Country = emm.CountryUpdated
    and imm.YearImmigrated = emm.YearUpdated
    where imm.YearImmigrated = '2015' 
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    group by imm.Country
    order by NetImmigration asc

    -- Question 14: For each year, find the top 3 countries with the highest immigrants
    -- 1990

    select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn1990
    from NewImmigrantData
    where YearImmigrated = '1990'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn1990 desc

    -- 1995

     select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn1995
    from NewImmigrantData
    where YearImmigrated = '1995'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn1995 desc

    -- 2000

     select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn2000
    from NewImmigrantData
    where YearImmigrated = '2000'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn2000 desc

    -- 2005

     select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn2005
    from NewImmigrantData
    where YearImmigrated = '2005'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn2005 desc

    -- 2010

     select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn2010
    from NewImmigrantData
    where YearImmigrated = '2010'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn2010 desc

    -- 2015

     select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn2015
    from NewImmigrantData
    where YearImmigrated = '2015'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn2015 desc

    -- 2020

     select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn2020
    from NewImmigrantData
    where YearImmigrated = '2020'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn2020 desc


    -- 2024

     select Country, cast(PopulationImmigrated as bigint) as ImmigrantsIn2024
    from NewImmigrantData
    where YearImmigrated = '2024'
    and Country not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by ImmigrantsIn2024 desc

    -- Question 15: For each year, find the top 3 countries with the top highest emigrants
    --1990

    select CountryUpdated, cast(PopulationUpdated as bigint) as EmigrantsIn1990
    from ImmigrantDataUpdated
     where YearUpdated = '1990'
    and CountryUpdated not in ('world', 'europe', 'asia', 'High-income countries', 'Europe and Northern America (UN)', 'North America',
    'Northern America (UN)', 'European Union', 'Northern Africa and Western Asia(UN)', 'Upper-middle-income Countries',
    'Western Asia(UN)', 'Lower-middle-income countries', 'Western Europe(UN)', 'Eastern Europe(UN)')
    order by EmigrantsIn1990 desc

   -- Question 16: Join immigrants and emigrants tables → show immigrants, emigrants, and net migration for each country & year.
   select imm.Country, imm.YearImmigrated, imm.PopulationImmigrated, emm.PopulationUpdated,
   sum(cast(imm.PopulationImmigrated as bigint)) - sum(cast(PopulationUpdated as bigint)) as NetMigration
   from NewImmigrantData imm
   join ImmigrantDataUpdated emm
   on imm.Country = emm.CountryUpdated
   and imm.YearImmigrated = emm.YearUpdated
    Group by imm.Country, imm.YearImmigrated, imm.PopulationImmigrated, emm.PopulationUpdated
    order by imm.Country

    -- Question 17: Which country had the largest year-over-year increase in immigrants?

  
with immdata as (select Country,
        YearImmigrated,
        PopulationImmigrated,
        cast(PopulationImmigrated as bigint)- LAG(cast(PopulationImmigrated as bigint)) OVER (PARTITION BY Country order by YearImmigrated) AS yoy_increase
    FROM NewImmigrantData
)
select *
from immdata
    where yoy_increase is not null
    order by Country, YearImmigrated desc

    -- Question 18: Which country had the largest year-over-year increase in emigrants?

    with emmdata as ( select CountryUpdated,
    YearUpdated,
    PopulationUpdated,
    cast(PopulationUpdated as bigint) - LAG(cast(PopulationUpdated as bigint)) OVER (Partition BY CountryUpdated order by YearUpdated) as yoy_emm_increase
    from ImmigrantDataUpdated
    )

    select *
    from emmdata
    where yoy_emm_increase is not null
    order by CountryUpdated, YearUpdated desc

     -- Question 19: Calculate the average annual immigrants per country across the dataset.

     select Country, AVG(cast(PopulationImmigrated as bigint)) as AvgAnnualImmigration
     from NewImmigrantData
     Group by Country
     order by AvgAnnualImmigration

     -- Question 20: Which country had the most consistent net migration (least variation across years)?
     -- a. calculate net migration
     select Country, YearImmigrated, cast(imm.PopulationImmigrated as bigint) - cast(emm.PopulationUpdated as bigint) as NetMigration
     from NewImmigrantData imm
     join ImmigrantDataUpdated emm
     on imm.Country = emm.CountryUpdated
     and imm.YearImmigrated = emm.YearUpdated
     order by Country, NetMigration;

     with Mig_var as (select Country, YearImmigrated, NetMigration - LAG(NetMigration) OVER (Partition By Country order by YearImmigrated) as NetMigVariation
     from NewImmigrantData imm
     join ImmigrantDataUpdated emm
     on imm.Country = emm.CountryUpdated
     and imm.YearImmigrated = emm.YearUpdated
     )

     select * 
     from Mig_var
     where NetMigVariation is not null
     order by NetMigVariation 

     -- corrected code with chatgpt
     -- Step 1
     WITH Mig_var AS (
    SELECT 
        imm.Country,
        imm.YearImmigrated,
        CAST(imm.PopulationImmigrated AS bigint) - CAST(emm.PopulationUpdated AS bigint) AS NetMigration,
        (CAST(imm.PopulationImmigrated AS bigint) - CAST(emm.PopulationUpdated AS bigint))
          - LAG(CAST(imm.PopulationImmigrated AS bigint) - CAST(emm.PopulationUpdated AS bigint)) 
            OVER (PARTITION BY imm.Country ORDER BY imm.YearImmigrated) AS NetMigVariation
    FROM NewImmigrantData imm
    JOIN ImmigrantDataUpdated emm
      ON imm.Country = emm.CountryUpdated
     AND imm.YearImmigrated = emm.YearUpdated
)

-- Step 2: Filter out null variations
SELECT *
FROM Mig_var
WHERE NetMigVariation IS NOT NULL
ORDER BY Country, YearImmigrated, NetMigVariation;

-- b. calculate variation in net migration

WITH NetMigrationData AS (
    SELECT 
        imm.Country,
        imm.YearImmigrated,
        CAST(imm.PopulationImmigrated AS bigint) - CAST(emm.PopulationUpdated AS bigint) AS NetMigration
    FROM NewImmigrantData imm
    JOIN ImmigrantDataUpdated emm
      ON imm.Country = emm.CountryUpdated
     AND imm.YearImmigrated = emm.YearUpdated
)
SELECT 
    Country,
    STDEV(NetMigration) AS NetMigrationStdDev,   -- measure of variation
    VAR(NetMigration)   AS NetMigrationVariance  -- optional, same story but squared
FROM NetMigrationData
GROUP BY Country
ORDER BY NetMigrationStdDev ASC;  -- least variation comes first