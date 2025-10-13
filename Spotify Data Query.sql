create table SpotifyDataSet (
UserID int,
UserGender varchar(50),
UserAge int,
CountryCode varchar(50),
SubscriptionType varchar (50),
ListeningTimePerDay int,
SongsPlayedPerDay int,
PercentageSongsSkipped decimal(5,5),
DeviceType varchar(50),
AdsListenedPerWeek int,
OfflineListening int,
Churned int
)


Bulk insert SpotifyDataSet
from 'C:\Users\USER\Downloads\spotify_churn_dataset1.csv'
with (
fieldterminator = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2 -- if your CSV has headers
    );


    select *
    from SpotifyDataSet

    -- selecting null fields

    SELECT *
FROM SpotifyDataSet
WHERE UserID is null
or UserGender is null
or UserAge is null
or CountryCode is null
or SubscriptionType is null
or ListeningTimePerDay is null
or SongsPlayedPerDay is null
or PercentageSongsSkipped is null
or DeviceType is null
or AdsListenedPerWeek is null
or OfflineListening is null
or Churned is null

--- deleting duplicates

with RowNumCTE as (select  
row_number () over ( 
partition by UserID
order by UserID) row_num
from SpotifyDataSet)

delete
from RowNumCTE
where row_num > 1


--- selecting everything
  select *
    from SpotifyDataSet

    -- data is clean, so we do not have to do much
    -- we will proceed with the analytics

    -- selecting all the genders that apply

    select distinct (UserGender)
    from SpotifyDataSet

    -- Grouping the users into age brackets
    
   select 
  concat ((UserAge/10)*10, 's') as UserAgeBracket,
  count(UserAge) NumberOfUsers
   from SpotifyDataSet
   group by  concat ((UserAge/10)*10, 's')
   order by 1

   -- selecting different subscription types

   select distinct (SubscriptionType)
   from SpotifyDataSet

   -- grouping users based on their subscription types

   select SubscriptionType, count(SubscriptionType) SubUsers
   from SpotifyDataSet
   group by SubscriptionType
   order by 2

     select *
    from SpotifyDataSet

    -- average listening time per day for premium users

    select SubscriptionType, avg(ListeningTimePerDay)
    from SpotifyDataSet
    group by SubscriptionType
    order by 2

    -- average songs played per day per age bracket per subscription type

    select SubscriptionType, concat ((UserAge/10)*10, 's') as UserAgeBracket, 
    avg(SongsPlayedPerDay)
    from SpotifyDataSet
    group by SubscriptionType, concat ((UserAge/10)*10, 's')
    order by 1, 2

    --- average ads listened by country

       select *
    from SpotifyDataSet

       select CountryCode, avg(AdsListenedPerWeek)
    from SpotifyDataSet
    where subscriptiontype = 'free'
    group by CountryCode


    --Question 1: Which subscription type has the highest churn rate?

     select SubscriptionType, cast(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0/count(*) as float) as ChurnRate
    from SpotifyDataSet
    group by SubscriptionType

    -- Question 2: At what age range do users churn the most — teens, young adults, or older users?

    select top 1 concat ((UserAge/10)*10, 's') as UserAgeBracket, cast(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0/count(*) as float) as ChurnRate
    from SpotifyDataSet
    group by concat ((UserAge/10)*10, 's')
    order by 2 desc
    
    -- Question 3: Does listening time per day correlate with lower churn?

    select Churned, avg(ListeningTimePerDay)
    from SpotifyDataSet
    group by Churned

    SELECT
    CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END AS ListeningCategory,
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
FROM SpotifyDataSet
GROUP BY 
    CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END
    order by 1


    create view ListeningChurnCorrrelation as 
        SELECT
    CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END AS ListeningCategory,
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
FROM SpotifyDataSet
GROUP BY 
    CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END
    --order by 1

    ---Question 4: Do users who skip a large percentage of songs churn more?

    select *
    from SpotifyDataSet
    --order by UserID

     select 
      CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
        END as SongsSkippedCategory,
            CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
    from SpotifyDataSet
    group by     CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
        END

        create view SongSkipChurnCorrelaton as 
             select 
      CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
        END as SongsSkippedCategory,
            CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
    from SpotifyDataSet
    group by     CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
        END


        --------------------------------------------------------------------------------
        -- Question 5: Do heavy ad listeners churn more compared to low ad listeners?

        select *
    from SpotifyDataSet

    select   CASE
        WHEN AdsListenedPerWeek between 1 and 10 THEN 'Low (1 - 10)'
        WHEN AdsListenedPerWeek BETWEEN 10 AND 20 THEN 'Medium (10 - 20)'
         WHEN AdsListenedPerWeek BETWEEN 20 AND 30 THEN 'High (20 - 30)40)'
        ELSE 'Higherrr > 40'
        END as AdsListeningCategory,
        CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
    from SpotifyDataSet
    where adslistenedperweek <> 0
    group by CASE
        WHEN AdsListenedPerWeek between 1 and 10 THEN 'Low (1 - 10)'
        WHEN AdsListenedPerWeek BETWEEN 10 AND 20 THEN 'Medium (10 - 20)'
         WHEN AdsListenedPerWeek BETWEEN 20 AND 30 THEN 'High (20 - 30)40)'
        ELSE 'Higherrr > 40'
        END


-- Question 6: Which country has the most loyal users based on churn percentage?

select top 1 CountryCode, CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
from SpotifyDataSet
group by CountryCode
order by 2 

-- Question 7: Among users who use offline listening, is churn lower compared to online-only users?

select OfflineListening, CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
from SpotifyDataSet
group by OfflineListening
order by 2

-- Question 8: What’s the average number of songs played per day among churned vs non-churned users?

select Churned, avg(Songsplayedperday)
from SpotifyDataSet
group by Churned

-- Question 9: Do users who listen for long hours but skip many songs churn more or less?
-- we will compare both 


        select *
    from SpotifyDataSet

     select
    CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
          END as SongsSkippedCategory,
  CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END AS ListeningCategory,
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
from SpotifyDataSet
group by 
 CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
          END ,
  CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END 

    create View ChurnRateVSSkippedVSListening as
         select
    CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
          END as SongsSkippedCategory,
  CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END AS ListeningCategory,
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS ChurnRate
from SpotifyDataSet
group by 
 CASE
        WHEN PercentageSongsSkipped < 0.1 THEN 'Low (< 0.1)'
        WHEN PercentageSongsSkipped BETWEEN 0.1 AND 0.2 THEN 'Medium (0.1 - 0.2)'
         WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.3 THEN 'High (0.2 - 0.3)'
          WHEN PercentageSongsSkipped BETWEEN 0.3 AND 0.4 THEN 'Higher (0.3 - 0.4)'
          WHEN PercentageSongsSkipped BETWEEN 0.4 AND 0.5 THEN 'Higherr (0.4 - 0.5)'
          WHEN PercentageSongsSkipped BETWEEN 0.5 AND 0.6 THEN 'Higherrr (0.5 - 0.6)'
        ELSE 'Higherrr (0.5 - 0.6)'
          END ,
  CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END 

    -- Question 10: Which device type (mobile, desktop, smart speaker, etc.) has the highest engagement time?

      select *
    from SpotifyDataSet

      select top 1 DeviceType, avg(listeningtimeperday)
    from SpotifyDataSet
    group by DeviceType
    order by 2 desc

-------------------------------------------------------------------------------------------
   ----Question 11: Which user group listens the most ads but still doesn’t churn — and why?

        select *
    from SpotifyDataSet

       select top 1 UserGender, concat ((UserAge/10)*10, 's') as UserAgeBracket, CountryCode, avg(adslistenedperweek),
           CAST(SUM(CASE WHEN Churned = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS FLOAT) AS NoChurnRate
    from SpotifyDataSet
where SubscriptionType = 'free'
group by UserGender, concat ((UserAge/10)*10, 's'), CountryCode
order by 4 desc, 5 desc

--------------------------------------------------------------------------------------
-- Question 12: What percentage of users churn despite high daily listening time (e.g. over 3 hours/day)?
--comparing high listening time with churn

  select 
    CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END AS ListeningCategory,
     COUNT(*) AS TotalUsers,
    SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) AS ChurnedUsers,
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ChurnRatePercent
    from SpotifyDataSet
    --where Churned = 1
    group by 
      CASE
        WHEN ListeningTimePerDay < 30 THEN 'Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Medium (30–90 mins)'
         WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'High (90–180 mins)'
          WHEN ListeningTimePerDay BETWEEN 180 AND 270 THEN 'Higher (180–270 mins)'
        ELSE 'Very High (>270 mins)'
    END

----------------------------------------------------------------------------------------
    -- Question 13: Profile the ideal loyal user: what gender, age, subscription type, listening habits define them?
-- let us define the metrics for a loyal user. 
-- lisetnign time of over 90 mins daily
-- not a free user
---not churned
-- very low skipping percentage < 0.2

   select *
    from SpotifyDataSet

   select concat ((UserAge/10)*10, 's') as UserAgeBracket,
   UserGender, 
   CountryCode, 
   SubscriptionType, 
   avg(ListeningTimePerDay),
   avg(PercentageSongsSkipped),
   count(*) as LoyalUserCOunt
    from SpotifyDataSet
    where 
   Churned = 0
    AND ListeningTimePerDay > 90
    AND SubscriptionType <> 'Free'
    AND PercentageSongsSkipped < 0.2
    group by concat ((UserAge/10)*10, 's'), UserGender, CountryCode, SubscriptionType
    order by 7 desc


----------------------------------------------------------------------------------
    -- Question 14: Is there a combination of behaviors that almost guarantees churn? (e.g. low listening + high skips + no offline listening)

    select *
    from SpotifyDataSet


WITH BehaviorBuckets AS (
    SELECT
        SubscriptionType,
        CASE 
            WHEN ListeningTimePerDay < 30 THEN 'Low'
            WHEN ListeningTimePerDay BETWEEN 30 AND 120 THEN 'Medium'
            ELSE 'High'
        END AS ListeningLevel,
        CASE 
            WHEN SongsPlayedPerDay < 5 THEN 'Low'
            WHEN SongsPlayedPerDay BETWEEN 5 AND 20 THEN 'Medium'
            ELSE 'High'
        END AS SongPlayLevel,
        CASE 
            WHEN PercentageSongsSkipped < 0.10 THEN 'Low'      -- <10% skipped
            WHEN PercentageSongsSkipped BETWEEN 0.10 AND 0.30 THEN 'Medium' -- 10-30%
            ELSE 'High'                                       -- >30% skipped
        END AS SkipLevel,
        CASE 
            WHEN OfflineListening = 1 THEN 'Yes'
            ELSE 'No'
        END AS OfflineUsage,
        Churned
    FROM SpotifyDataSet
)

SELECT 
    SubscriptionType,
    ListeningLevel,
    SongPlayLevel,
    SkipLevel,
    OfflineUsage,
    COUNT(*) AS UserCount,
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ChurnRatePercent
FROM BehaviorBuckets
GROUP BY SubscriptionType, ListeningLevel, SongPlayLevel, SkipLevel, OfflineUsage
HAVING COUNT(*) > 10  -- avoid misleading small groups
ORDER BY ChurnRatePercent DESC, UserCount DESC;


---- Automatically Returns Only the Single Most Dangerous Behavior Combo
WITH BehaviorBuckets AS (
    SELECT
        SubscriptionType,
        CASE 
            WHEN ListeningTimePerDay < 30 THEN 'Low Listening (<30 mins)'
            WHEN ListeningTimePerDay BETWEEN 30 AND 120 THEN 'Medium Listening (30-120 mins)'
            ELSE 'High Listening (>120 mins)'
        END AS ListeningLevel,
        CASE 
            WHEN SongsPlayedPerDay < 5 THEN 'Low Activity (<5 songs)'
            WHEN SongsPlayedPerDay BETWEEN 5 AND 20 THEN 'Medium Activity (5-20 songs)'
            ELSE 'High Activity (>20 songs)'
        END AS SongPlayLevel,
        CASE 
            WHEN PercentageSongsSkipped < 0.10 THEN 'Low Skips (<10%)'
            WHEN PercentageSongsSkipped BETWEEN 0.10 AND 0.30 THEN 'Medium Skips (10-30%)'
            ELSE 'High Skips (>30%)'
        END AS SkipLevel,
        CASE 
            WHEN OfflineListening = 1 THEN 'Offline User'
            ELSE 'No Offline'
        END AS OfflineUsage,
        Churned
    FROM SpotifyDataSet
),

ChurnRates AS (
    SELECT 
        SubscriptionType,
        ListeningLevel,
        SongPlayLevel,
        SkipLevel,
        OfflineUsage,
        COUNT(*) AS UserCount,
        CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ChurnRatePercent
    FROM BehaviorBuckets
    GROUP BY SubscriptionType, ListeningLevel, SongPlayLevel, SkipLevel, OfflineUsage
    HAVING COUNT(*) > 10  -- avoid unreliable small samples
)

SELECT TOP 1 *
FROM ChurnRates
ORDER BY ChurnRatePercent DESC, UserCount DESC;


---- Add Human-Readable Persona Names to Each Behavior Segment

WITH BehaviorBuckets AS (
    SELECT
        SubscriptionType,
        CASE 
            WHEN ListeningTimePerDay < 30 THEN 'Low Listening (<30 mins)'
            WHEN ListeningTimePerDay BETWEEN 30 AND 120 THEN 'Medium Listening (30-120 mins)'
            ELSE 'High Listening (>120 mins)'
        END AS ListeningLevel,
        CASE 
            WHEN SongsPlayedPerDay < 5 THEN 'Low Activity (<5 songs)'
            WHEN SongsPlayedPerDay BETWEEN 5 AND 20 THEN 'Medium Activity (5-20 songs)'
            ELSE 'High Activity (>20 songs)'
        END AS SongPlayLevel,
        CASE 
            WHEN PercentageSongsSkipped < 0.10 THEN 'Low Skips (<10%)'
            WHEN PercentageSongsSkipped BETWEEN 0.10 AND 0.30 THEN 'Medium Skips (10-30%)'
            ELSE 'High Skips (>30%)'
        END AS SkipLevel,
        CASE 
            WHEN OfflineListening = 1 THEN 'Offline User'
            ELSE 'No Offline'
        END AS OfflineUsage,
        Churned
    FROM SpotifyDataSet
),

ChurnRates AS (
    SELECT 
        SubscriptionType,
        ListeningLevel,
        SongPlayLevel,
        SkipLevel,
        OfflineUsage,
        COUNT(*) AS UserCount,
        CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ChurnRatePercent
    FROM BehaviorBuckets
    GROUP BY SubscriptionType, ListeningLevel, SongPlayLevel, SkipLevel, OfflineUsage
    HAVING COUNT(*) > 10  -- avoid unreliable small samples
)

SELECT  *,
    CASE
        WHEN ListeningLevel LIKE '%Low%' AND SkipLevel LIKE '%High%' AND OfflineUsage = 'No Offline'
             THEN '🚪 Silent Quitters (Low Listening, High Skips, Zero Commitment)'
        WHEN ListeningLevel LIKE '%Medium%' AND SkipLevel LIKE '%High%' 
             THEN '⚠️ Frustrated Skippers'
        WHEN ListeningLevel LIKE '%High%' AND SkipLevel LIKE '%High%' 
             THEN '😤 Power Users Losing Patience'
        ELSE '🧐 Undefined Persona'
    END AS ChurnPersona
FROM ChurnRates
ORDER BY ChurnRatePercent DESC, UserCount DESC;


----------------------------------------------------------------------------------------------------
--Question 15: Are younger users more tolerant of ads or do they churn faster when exposed to many ads?

 select *
    from SpotifyDataSet

   SELECT 
    CONCAT((UserAge/10)*10, 's') AS UserAgeRange,
    CASE
        WHEN AdsListenedPerWeek < 5 THEN 'Low Ads (<5)'
        WHEN AdsListenedPerWeek BETWEEN 5 AND 15 THEN 'Medium Ads (5-15)'
        ELSE 'High Ads (>15)'
    END AS AdExposureLevel,
    COUNT(*) AS TotalUsers,
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ChurnRatePercent
FROM SpotifyDataSet
WHERE SubscriptionType = 'free'
GROUP BY 
    CONCAT((UserAge/10)*10, 's'),
    CASE
        WHEN AdsListenedPerWeek < 5 THEN 'Low Ads (<5)'
        WHEN AdsListenedPerWeek BETWEEN 5 AND 15 THEN 'Medium Ads (5-15)'
        ELSE 'High Ads (>15)'
    END
ORDER BY UserAgeRange, AdExposureLevel;


   --- question 16: Which segment should Spotify target for upselling to premium — users with high listening time but many ads?

    select *
    from SpotifyDataSet

SELECT 
    UserGender, 
    CONCAT((UserAge/10)*10, 's') AS UserAgeRange, 
    CountryCode,
    COUNT(*) AS UserCount,
    AVG(ListeningTimePerDay) AS AvgListeningTime,
    AVG(AdsListenedPerWeek) AS AvgAds
FROM SpotifyDataSet
WHERE SubscriptionType = 'free'
  AND ListeningTimePerDay > 90        -- High engagement
  AND AdsListenedPerWeek > 10         -- High ad tolerance/pain
GROUP BY UserGender, CONCAT((UserAge/10)*10, 's'), CountryCode
ORDER BY AvgListeningTime DESC, AvgAds DESC;


            -- based on just gender

       select UserGender, 
     avg(listeningtimeperday) as avgtime,
     avg(adslistenedperweek) as avgads
    from SpotifyDataSet
    where SubscriptionType = 'free'
    group by UserGender
    order by 2 desc, 3 desc

            -- based on age range
       select concat ((UserAge/10)*10, 's') as UserAgeRange, 
     avg(listeningtimeperday) as avgtime,
     avg(adslistenedperweek) as avgads
    from SpotifyDataSet
    where SubscriptionType = 'free'
    group by concat ((UserAge/10)*10, 's')
    order by 2 desc, 3 desc

            -- based on country code
            select CountryCode, 
     avg(listeningtimeperday) as avgtime,
     avg(adslistenedperweek) as avgads
    from SpotifyDataSet
    where SubscriptionType = 'free'
    group by  CountryCode
    order by 2 desc, 3 desc


    -- Question 17: Which users would most benefit from personalized retention campaigns?

        select *
    from SpotifyDataSet

    SELECT 
    UserGender, 
    CONCAT((UserAge/10)*10, 's') AS UserAgeRange, 
    SubscriptionType,
    AVG(ListeningTimePerDay) AS AvgListening,
    AVG(PercentageSongsSkipped) AS AvgSkipRate,
    AVG(AdsListenedPerWeek) AS AvgAds
FROM SpotifyDataSet
WHERE Churned = 0                                  -- Still active
  AND ListeningTimePerDay BETWEEN 30 AND 90        -- Medium engagement → can be saved
  AND PercentageSongsSkipped BETWEEN 0.3 AND 0.6    -- Frustrated but still trying
GROUP BY UserGender, CONCAT((UserAge/10)*10, 's'), SubscriptionType
ORDER BY AvgSkipRate DESC, AvgAds DESC;


    --Question 18: If Spotify reduced ads for a specific group, which segment would likely churn far less?
    -- the logic here is to find users who have high ads and high churn rate

    select CONCAT((UserAge/10)*10, 's') AS UserAgeRange,
    UserGender, CountryCode,
     AVG(ListeningTimePerDay) AS AvgListening,
     avg(adslistenedperweek) AvgAds,
     count(*) TotalUserCount,
     cast(sum(case when churned = 1 then 1 else 0 end) * 100/count(*) as float) as ChurnRate
    from SpotifyDataSet
    where 
     SubscriptionType = 'free'
    group by CONCAT((UserAge/10)*10, 's'),
    UserGender, CountryCode
    having AVG(ListeningTimePerDay) > 30
        and avg(adslistenedperweek) > 10



        -- Question 19: Can we identify “fake premium users” — those with premium subscriptions but behaviors similar to free users?
        -- behaviours of ideal premium users - high listening time, low skipping, high offline, many songs per day
        -- behaviour of free users - low listening time, high skipping, no offline, few songs per day
        -- fake premium users - have premium subscription but behave like free users

        select *
        from SpotifyDataSet

           select CONCAT((UserAge/10)*10, 's') AS UserAgeRange,
    UserGender, CountryCode,
     AVG(ListeningTimePerDay) AS AvgListening,
     avg(PercentageSongsSkipped) as SkipRate,
     avg (SongsPlayedPerDay) as SongsPerDay,
     count(*) TotalUserCount
    -- cast(sum(case when churned = 0 then 1 else 0 end) * 100/count(*) as float) as ChurnRate
    from SpotifyDataSet
    where 
     SubscriptionType <>'free'
     and Churned  = 0
    group by CONCAT((UserAge/10)*10, 's'),
    UserGender, CountryCode
    having AVG(ListeningTimePerDay) < 30
       and avg(SongsPlayedPerDay) < 10

       --QUestion 20: What user behaviors predict churn earliest — do churned users show warning signs in their listening habits?


       SELECT
    CASE
        WHEN ListeningTimePerDay < 30 THEN 'Very Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Low (30–90 mins)'
        WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'Medium (90–180 mins)'
        ELSE 'High (>180 mins)'
    END AS ListeningCategory,

    CASE
        WHEN PercentageSongsSkipped > 0.5 THEN 'High Skips (>50%)'
        WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.5 THEN 'Medium Skips (20–50%)'
        ELSE 'Low Skips (<20%)'
    END AS SkipCategory,

    CASE
        WHEN OfflineListening = 1 THEN 'Uses Offline'
        ELSE 'No Offline'
    END AS OfflineUsage,

    COUNT(*) AS TotalUsers,

    -- Churn Rate
    CAST(SUM(CASE WHEN Churned = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ChurnRatePercent
FROM SpotifyDataSet
GROUP BY
    CASE
        WHEN ListeningTimePerDay < 30 THEN 'Very Low (<30 mins)'
        WHEN ListeningTimePerDay BETWEEN 30 AND 90 THEN 'Low (30–90 mins)'
        WHEN ListeningTimePerDay BETWEEN 90 AND 180 THEN 'Medium (90–180 mins)'
        ELSE 'High (>180 mins)'
    END,
    CASE
        WHEN PercentageSongsSkipped > 0.5 THEN 'High Skips (>50%)'
        WHEN PercentageSongsSkipped BETWEEN 0.2 AND 0.5 THEN 'Medium Skips (20–50%)'
        ELSE 'Low Skips (<20%)'
    END,
    CASE
        WHEN OfflineListening = 1 THEN 'Uses Offline'
        ELSE 'No Offline'
    END
ORDER BY ChurnRatePercent DESC;

--- select the groups with high churn rates, they are the red flags