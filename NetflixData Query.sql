DROP TABLE IF EXISTS NetflixData

CREATE TABLE NetflixData (
MovieID nvarchar(50),
MovieType nvarchar(50),
MovieTitle nvarchar(500),
MovieDirector nvarchar(500),
MovieCast nvarchar(max),
MovieCountry nvarchar(max),
MovieYear nvarchar(50),
MovieDuration nvarchar(50),
MovieCategory nvarchar(max),
)

------------------------------------------------------------------------------------------------------

-- creating a temporary staging table
CREATE TABLE Staging (
Col1 nvarchar(max),
Col2 nvarchar(max),
Col3 nvarchar(max),
Col4 nvarchar(max),
Col5 nvarchar(max),
Col6 nvarchar(max),
Col7 nvarchar(max),
Col8 nvarchar(max),
Col9 nvarchar(max)
)

------------------------------------------------------------------------------------------------------

-- insert from csv to Netflix table
    BULK INSERT NetflixData
FROM 'C:\Users\USER\Downloads\netflix_titles_new_TXT.txt'
WITH (
    FIELDTERMINATOR = '\t',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2 -- if your CSV has headers,
    );

-- importing from staging table to Netflixdata table

--INSERT INTO NetflixData
--select *
--from Staging

-- selecting all from NetflixData table
select *
from NetflixData

------------------------------------------------------------------------------------------------------

-- removing the 's' from the movie ID

select MovieID, SUBSTRING(MovieID, 2, LEN(MovieID)) as NewMovieID
from NetflixData

alter table master..NetflixData
add NewMovieID int

update master..NetflixData
set NewMovieID = SUBSTRING(MovieID, 2, LEN(MovieID))

select *
from NetflixData

------------------------------------------------------------------------------------------------------
-- selecting and deleting all data where there is a null cell

with Netflix_CTE as(
select *
from NetflixData
where MovieID is null
or MovieType is null
or MovieTitle is null
or MovieDirector is null
or MovieCast is null
or MovieCountry is null
or MovieCategory is null
or MovieYear is null
or MovieDuration is null
)
delete
from Netflix_CTE

------------------------------------------------------------------------------------------------------
-- determining how many distinct movie directors are present

select distinct(MovieDirector)
from NetflixData

------------------------------------------------------------------------------------------------------
--determining how many movies each director group has directed
select MovieDirector, count(MovieDirector) as DirectorCount
from NetflixData
group by MovieDirector
order by 2

select *
from NetflixData
------------------------------------------------------------------------------------------------------
-- cleaning up the MovieDirector columns(removing the quotes)

select MovieDirector, Replace(MovieDirector, '"', '') as NewMovieDirector
from NetflixData

alter table NetflixData
add NewMovieDirector varchar(max)

update NetflixData
set NewMovieDirector = Replace(MovieDirector, '"', '')

select *
from NetflixData

------------------------------------------------------------------------------------------------------
-- separating directors into individual columns where there is more than 1 director

select NewMovieDirector, SUBSTRING(NewMovieDirector, 1, CHARINDEX(',', NewMovieDirector + ',') -1 ) as Director1,
SUBSTRING(NewMovieDirector, CHARINDEX(',', NewMovieDirector + ',') +1 , len(NewMovieDirector)) as OtherDirector
from NetflixData

alter table NetflixData
add Director1 varchar(50)

update NetflixData
set Director1 = SUBSTRING(NewMovieDirector, 1, CHARINDEX(',', NewMovieDirector + ',') -1 )

alter table NetflixData
add SecondDirector varchar(50)

alter table NetflixData
alter column SecondDirector nvarchar(max)

update NetflixData
set SecondDirector = SUBSTRING(NewMovieDirector, CHARINDEX(',', NewMovieDirector + ',') +1 , len(NewMovieDirector))

select SecondDirector
from NetflixData



    -- selecting duplicate entries and deleting them

   with RowNumCTE as( Select *, 
    ROW_NUMBER () over (
    partition by MovieTitle, MovieType, MovieCast, MovieCountry, MovieYear
    order by MovieID) row_num
    from NetflixData
   -- order by MovieTitle
   )
   delete
   from RowNumCTE
   where row_num > 1

 
   select *
   from NetflixData



   ------------------------------------------------------------------------------------------------------

   -- cleaning up the MovieTitle columns(removing the quotes)

   select MovieTitle, Replace(MovieTitle, '"', '') as NewMovieTitle
from NetflixData

alter table NetflixData
add NewMovieTitle nvarchar(max)

update NetflixData
set NewMovieTitle = Replace(MovieTitle, '"', '')


  -- cleaning up the MovieCountry columns(removing the quotes)

    select MovieCountry, Replace(MovieCountry, '"', '') as NewMovieCountry
from NetflixData

alter table NetflixData
add NewMovieCountry nvarchar(max)

update NetflixData
set NewMovieCountry = Replace(MovieCountry, '"', '')


  -- cleaning up the MovieCategory columns(removing the quotes)

  select MovieCategory, Replace(MovieCategory, '"', '') as NewMovieCategory
from NetflixData

alter table NetflixData
add NewMovieCategory nvarchar(max)

update NetflixData
set NewMovieCategory = Replace(MovieCategory, '"', '')

 select *
   from NetflixData

    -- cleaning up the MovieCast columns(removing the quotes)
      select MovieCast, Replace(MovieCast, '"', '') as NewMovieCast
from NetflixData

alter table NetflixData
add NewMovieCast nvarchar(max)

update NetflixData
set NewMovieCast = Replace(MovieCast, '"', '')

-- separating genres into different fields

SELECT 
  NewMovieCategory,
  CASE 
    WHEN CHARINDEX(',', NewMovieCategory) > 0 
      THEN SUBSTRING(NewMovieCategory, 1, CHARINDEX(',', NewMovieCategory) - 1)
    ELSE NewMovieCategory
  END AS FirstCategory
FROM NetflixData;

alter table NetflixData
add FirstCategory nvarchar(max)

update NetflixData
set FirstCategory = 
CASE 
    WHEN CHARINDEX(',', NewMovieCategory) > 0 
      THEN SUBSTRING(NewMovieCategory, 1, CHARINDEX(',', NewMovieCategory) - 1)
    ELSE NewMovieCategory
  END



  select NewMovieCategory, SUBSTRING(NewMovieCategory, CHARINDEX(',', NewMovieCategory + ',') +1 , len(NewMovieCategory))
  from NetflixData

  alter table NetflixData
  add OtherCategories nvarchar(max)

  update NetflixData
  set OtherCategories = SUBSTRING(NewMovieCategory, CHARINDEX(',', NewMovieCategory + ',') +1 , len(NewMovieCategory))


  -- selecting just the first country on the list of coutries in the country column
  -- we will have to assume that the first country in each row on the country column, is the main
  -- country where the movie or series were produced

  select NewMovieCountry, SUBSTRING( NewMovieCountry, 1, CHARINDEX(',', NewMovieCountry + ',') -1)
  from NetflixData

  alter table NetflixData
  add MainMovieCountry varchar(50)

  Update NetflixData
  set MainMovieCountry = SUBSTRING( NewMovieCountry, 1, CHARINDEX(',', NewMovieCountry + ',') -1)

  ------------------------------------------------------------------------------------------------

  -- selecting the major columns we need for the analysis

  select *
  from NetflixData

  select NewMovieID, MovieType, NewMovieTitle, Director1, SecondDirector, NewMovieCast, MainMovieCountry,
  MovieYear, MovieDuration, FirstCategory
  from NetflixData


---------------------------------------------------------------------------------------------------
--STARTING THE ANALYSES PROPER
-- Question 1: how many movie tites are in the dataset?

select Count(NewMovieTitle)
from NetflixData

--- Question 2: how many are movies vs tv shows

select MovieType, Count(MovieType) MovieTypeCount
from NetflixData
Group by MovieType

--- Question 3: what are the top 10 countries producing the most titles?

select top 10 MainMovieCountry, count(MainMovieCountry)
from NetflixData
group by MainMovieCountry
order by 2 desc

-- QUestion 4: which directors have the most titles on Netflix?

select Director1, count(Director1)
from NetflixData
group by Director1
order by 2 desc

-- Question 5: Which release year had the highest number of new titles?

select top 1 MovieYear, count(MovieYear)
from NetflixData
group by MovieYear
order by 2 desc

-- Question 6: How many titles were released per decade?

SELECT 
    CONCAT((MovieYear / 10) * 10, 's') AS Decade,
    COUNT(*) AS TotalTitles
FROM NetflixData
WHERE MovieYear IS NOT NULL
GROUP BY (MovieYear / 10) * 10
ORDER BY Decade;

-- Question 7: What’s the average duration of movies?

Select MovieDuration, Replace(MovieDuration, ' min', '') as NewMovieDuration
from NetflixData


select MovieType, avg(cast(Replace(MovieDuration, ' min', '') as int)) as AvgDuration
from NetflixData
where MovieType = 'Movie'
group by MovieType

-- QUestion 8: What’s the average number of seasons for TV Shows?



SELECT 
    MovieType, 
    AVG(CAST(REPLACE(REPLACE(MovieDuration, ' seasons', ''), ' season', '') AS FLOAT)) AS AvgSeasons
FROM NetflixData
WHERE MovieType = 'TV Show'
  AND MovieDuration LIKE '%season%'  -- ensures we’re only counting TV seasons
GROUP BY MovieType;




-- QUestion 9: How many titles have missing or unknown directors?


-- Question 10: Which country has the highest number of TV Shows specifically?
select top 1 MainMovieCountry, count(MovieType)
from NetflixData
where MovieType = 'TV show'
group by MainMovieCountry
order by 2 desc


-- Question 11: Which 10 actors/actresses appear most frequently across all titles?
SELECT 
    TRIM(value) AS ActorName,
    COUNT(*) AS Total_Appearances
FROM NetflixData
CROSS APPLY STRING_SPLIT(NewMovieCast, ',')
GROUP BY TRIM(value)
ORDER BY Total_Appearances DESC;

-- Question 12: What genres appear most often in Movies vs TV Shows?
    --our main columns
 select NewMovieID, MovieType, NewMovieTitle, Director1, SecondDirector, NewMovieCast, MainMovieCountry,
  MovieYear, MovieDuration, FirstCategory
  from NetflixData

  select FirstCategory, Count(FirstCategory) GenreCount
  from NetflixData
  where MovieType = 'Movie'
  group by FirstCategory
  order by 2 desc

    select FirstCategory, Count(FirstCategory) GenreCount
  from NetflixData
  where MovieType = 'TV Show'
  group by FirstCategory
  order by 2 desc

  -- Question 13: For each country, how many Movies vs TV Shows are produced?

  select MainMovieCountry, count(MovieTitle)
  from NetflixData
  where MovieType = 'Movie'
  group by MainMovieCountry
  order by 2 desc

    select MainMovieCountry, count(MovieTitle)
  from NetflixData
  where MovieType = 'Tv show'
  group by MainMovieCountry
  order by 2 desc

  -- Question 14: Which directors have worked across the most genres?

  select Director1, count(FirstCategory)
  from NetflixData
  group by Director1
  order by 2 desc

  -- Question 15: Which year had the highest average movie duration?

  select top 1 MovieYear, avg(cast(Replace(MovieDuration, ' min', '') as float)) AvgDuration
  from NetflixData
  where MovieType = 'Movie'
  group by MovieYear
  order by 2 desc

  -- Question 16: What’s the trend of Netflix content count by year (2000–2025)?

  select MovieYear, FirstCategory, count(NewMovieTitle) MoviesReleases
  from NetflixData
  where MovieYear between 2000 and 2025
  group by MovieYear, FirstCategory
  order by 1 

  -- Question 17: How many titles per genre were released in the last 5 years?

    select FirstCategory, count(NewMovieTitle) MoviesReleases
  from NetflixData
  where MovieYear between 2020 and 2025
  group by FirstCategory
  order by 2 desc

  -- Question 18: What’s the most common duration category (e.g., <60 mins, 60–120 mins, >120 mins)?

  select 
  case
  when cast(replace(MovieDuration, ' min', '') as int) < 60 then '<60 mins'
       when cast(replace(MovieDuration, ' min', '') as int) between 60 and 120 then '60 - 120 mins'
       when cast(replace(MovieDuration, ' min', '') as int) between 120 and 180 then '120 - 180 mins'
       else 'above 180 mins'
       end as MovieDurationRange,
       count(NewMovieTitle)
  from NetflixData
  where MovieType = 'Movie'
  group by case
  when cast(replace(MovieDuration, ' min', '') as int) < 60 then '<60 mins'
       when cast(replace(MovieDuration, ' min', '') as int) between 60 and 120 then '60 - 120 mins'
       when cast(replace(MovieDuration, ' min', '') as int) between 120 and 180 then '120 - 180 mins'
       else 'above 180 mins'
       end 
  order by 1

  -- Question 19: Which countries dominate Netflix in terms of diversity of genres?

   select MainMovieCountry, count(Distinct(FirstCategory))
   from NetflixData
   group by MainMovieCountry
   order by 2 desc

   -- Question 30: Who are the top 5 most consistent directors (released at least one title every 2–3 years)?

 -- ✅ SQL Strategy (Step-by-Step)
--Get list of release years per director
--Find gaps between each director’s releases
--Calculate the largest gap
--Keep directors whose max gap ≤ 3 years
--Pick top 5 with longest active career span
 
 WITH DirectorYears AS (
    SELECT 
        Director1,
        CAST(MovieYear AS INT) AS Year
    FROM NetflixData
    WHERE Director1 IS NOT NULL
    GROUP BY Director1, MovieYear
),
YearGaps AS (
    SELECT Director1,
        Year,
        LAG(Year) OVER (PARTITION BY Director1 ORDER BY Year) AS PrevYear
    FROM DirectorYears
),
GapAnalysis AS (
    SELECT 
        Director1,
        MAX(Year - PrevYear) AS MaxGap,
        MIN(Year) AS FirstYear,
        MAX(Year) AS LastYear,
        COUNT(*) AS TotalReleases
    FROM YearGaps
    GROUP BY Director1
)
SELECT TOP 5 *
FROM GapAnalysis
WHERE MaxGap <= 3  -- consistent releases within 2–3 years
ORDER BY (LastYear - FirstYear) DESC, TotalReleases DESC;


