## --Data Analysis--

#Route wise Flight Analysis
SELECT 
f.ORIGIN_AIRPORT_ID,
f.DEST_AIRPORT_ID,
a1.CITY_NAME AS ORIGIN_CITY,
a2.CITY_NAME AS DEST_CITY,
SUM(fm.PASSENGERS) AS Total_Passengers

FROM Airport as a1
JOIN Flight as f
ON a1.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN Airport as a2
ON a2.AIRPORT_ID = f.DEST_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY f.ORIGIN_AIRPORT_ID,f.DEST_AIRPORT_ID,a1.CITY_NAME,a2.CITY_NAME
ORDER BY Total_Passengers DESC
LIMIT 10;

#Total Passengers Surved In Duration.
SELECT f.YEAR,
	   f.MONTH,
	   round(SUM(fM.PASSENGERS)/100000,2) AS TOTAL_PASSENGERS
FROM Flight as f
JOIN FlightMetrics as fm
ON F.FLIGHT_ID = fm.FLIGHT_ID
GROUP BY f.YEAR,f.MONTH
ORDER BY TOTAL_PASSENGERS DESC;

#Determine average passengers per flight for various route and airports.

#Average passengers per origin city.
SELECT f.ORIGIN_AIRPORT_ID,
		a1.CITY_NAME AS ORIGIN_CITY,
		COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHT,
		ROUND(AVG(fm.PASSENGERS),2) AS AVG_PASSENGERS,
		SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS

FROM Airport as a1
JOIN Flight as f
ON a1.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY f.ORIGIN_AIRPORT_ID,a1.CITY_NAME
HAVING TOTAL_FLIGHT > 5
ORDER BY AVG_PASSENGERS DESC;

#Average passengers per destination city.

SELECT f.DEST_AIRPORT_ID,
		a2.CITY_NAME AS DEST_CITY,
		AVG(fm.PASSENGERS) AS AVG_PASSENGERS,
		COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHT,
		SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS

FROM Airport as a2
JOIN Flight as f
ON a2.AIRPORT_ID = f.DEST_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY f.DEST_AIRPORT_ID,a2.CITY_NAME 
HAVING TOTAL_FLIGHT > 5
ORDER BY AVG_PASSENGERS DESC;

### Assess flight frequency and identify high-traffic corridors.
# To assess flight frequency and identify high-traffic corridors, we will:
# 1.Count how often each route (origin → destination) appears — that’s flight frequency.
# 2.Identify routes with the highest number of flights — these are high-traffic corridors.
SELECT f.ORIGIN_AIRPORT_ID,
		f.DEST_AIRPORT_ID,
		a1.CITY_NAME AS ORIGIN_CITY,
		a.CITY_NAME AS DEST_CITY,
		COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHT
FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.DEST_AIRPORT_ID
JOIN Airport as a1
ON a1.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
GROUP BY f.ORIGIN_AIRPORT_ID,f.DEST_AIRPORT_ID,a1.CITY_NAME,a.CITY_NAME
ORDER BY TOTAL_FLIGHT DESC
LIMIT 10;

#Compare passenger number across origin city to identify top performing airport.
#Total number of passengers and Total number of flights
#Origin city
SELECT f.ORIGIN_AIRPORT_ID,
		a.CITY_NAME,
		SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
		COUNT(fm.FLIGHT_ID) AS TOTAL_FLIGHT

FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY f.ORIGIN_AIRPORT_ID,a.CITY_NAME
ORDER BY TOTAL_PASSENGERS DESC
LIMIT 10;

#Destination city
SELECT f.DEST_AIRPORT_ID,
		a.CITY_NAME,
		SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
		COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHT

FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.DEST_AIRPORT_ID
JOIN FlightMetrics AS fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY f.DEST_AIRPORT_ID,a.CITY_NAME
ORDER BY TOTAL_PASSENGERS DESC
LIMIT 10;


#Corelation Between Population and Air Traffic.
#Analysis the relation between city population and air traffic

#ORIGIN CITY
SELECT c.City_name,
		c.Population,
		sum(fm.PASSENGERS) AS TOTAL_PASSENGER, 
		round((sum(fm.PASSENGERS) /c.Population)*100,2) AS Pass_Pop_percentage,
		COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHT

FROM City_New as c
JOIN Airport as a
ON c.City_name = a.CITY_NAME
JOIN Flight as f
ON f.ORIGIN_AIRPORT_ID = a.AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY c.City_name,c.Population
ORDER BY Pass_Pop_percentage DESC;

#DESTINATION CITY
SELECT c.City_name,
		c.Population,
		SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
		ROUND((SUM(fm.PASSENGERS) / c.Population * 100),2) AS PASS_POP_RATIO,
		COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHT

FROM City_New as c
JOIN Airport as a
ON c.City_name = a.CITY_NAME
JOIN Flight as f
ON f.DEST_AIRPORT_ID = a.AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY c.City_name,c.Population
ORDER BY TOTAL_PASSENGERS DESC;

#--Questions--

#. Find the top 3 airlines (UNIQUE_CARRIER_NAME) that carried the highest total passengers in each year.
SELECT a.UNIQUE_CARRIER_NAME,
		f.YEAR,
		SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS
        
FROM Airline as a
JOIN Flight as f
ON a.AIRLINE_ID = f.AIRLINE_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY a.UNIQUE_CARRIER_NAME,f.YEAR 
ORDER BY TOTAL_PASSENGERS DESC
LIMIT 3;


#. For each city, find the airport that handled the highest number of flights (origin + destination combined).
WITH TOTAL_FLIGHT_ORIGIN_DEST AS
(
SELECT a.AIRPORT_ID,a.CITY_NAME,

(SELECT COUNT(f.FLIGHT_ID) AS ORIGIN_CITY
FROM Flight as f
WHERE a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID)

+

(SELECT COUNT(f1.FLIGHT_ID) AS DEST_CITY
FROM Flight as f1
WHERE a.AIRPORT_ID = f1.DEST_AIRPORT_ID) AS TOTAL_FLIGHT_COUNT

FROM Airport AS a),

HIGHEST_RANK_CITY AS
(SELECT AIRPORT_ID,CITY_NAME,TOTAL_FLIGHT_COUNT,
dense_rank() OVER(partition by CITY_NAME ORDER BY TOTAL_FLIGHT_COUNT DESC) AS RANKS
FROM TOTAL_FLIGHT_ORIGIN_DEST)

SELECT AIRPORT_ID,CITY_NAME,TOTAL_FLIGHT_COUNT
FROM HIGHEST_RANK_CITY
WHERE RANKS = 1
ORDER BY TOTAL_FLIGHT_COUNT DESC;

#. Identify flights where the number of passengers was above the yearly average for that airline.

WITH AVG_PASSENGER AS
(SELECT f.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.YEAR,ROUND(AVG(fm.PASSENGERS),2) AS AVERAGE_PASSENGERS
FROM Airline as a
JOIN Flight as f
ON a.AIRLINE_ID = f.AIRLINE_ID
JOIN FlightMetrics as fm
ON f.FLIGHT_ID = fm.FLIGHT_ID
GROUP BY f.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.YEAR),

FLIGHT_PASSENGER AS

(SELECT f.FLIGHT_ID as FLIGHT_ID,f.AIRLINE_ID,f.YEAR, fm.PASSENGERS as PASSENGERS
FROM Flight as f
JOIN FlightMetrics as fm
ON f.FLIGHT_ID = fm.FLIGHT_ID)

SELECT fp.FLIGHT_ID,ap.AIRLINE_ID,ap.UNIQUE_CARRIER_NAME,fp.PASSENGERS,ap.AVERAGE_PASSENGERS
FROM AVG_PASSENGER AS ap
JOIN FLIGHT_PASSENGER AS fp
ON ap.AIRLINE_ID = fp.AIRLINE_ID
AND ap.YEAR = fp.YEAR
WHERE fp.PASSENGERS > ap.AVERAGE_PASSENGERS
ORDER BY fp.PASSENGERS DESC;


#. Compute the month-wise percentage contribution of each airline to total passengers in that month (across all airlines).
with Airline_TOTAL_PASSENGER AS
(SELECT a.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.MONTH,sum(fm.PASSENGERS) AS AIRLINE_TOTAL
FROM Airline as a
JOIN Flight as f
ON a.AIRLINE_ID = f.AIRLINE_ID
JOIN FlightMetrics AS fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY a.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.MONTH),

MONTH_TOTAL AS

(SELECT f.MONTH,SUM(fm.PASSENGERS) as MONTH_TOTAL
FROM Flight as f
JOIN FlightMetrics as fm
ON f.FLIGHT_ID = fm.FLIGHT_ID
GROUP BY f.MONTH)

SELECT atp.AIRLINE_ID,atp.UNIQUE_CARRIER_NAME,atp.AIRLINE_TOTAL,mp.MONTH_TOTAL,
mp.MONTH,ROUND((AIRLINE_TOTAL / MONTH_TOTAL)*100,2) AS PERCENT_CONTRIBUTION
FROM Airline_TOTAL_PASSENGER AS atp
JOIN MONTH_TOTAL AS mp
ON atp.MONTH = mp.MONTH
ORDER BY PERCENT_CONTRIBUTION DESC;


#. Find the city pairs (Origin City → Destination City) with the longest average flight distance, considering only routes flown at least 20 times.
SELECT a.AIRPORT_ID AS ORIGIN_ID,
		a1.AIRPORT_ID AS DEST_ID,
		a.CITY_NAME AS ORIGIN_CITY,
		a1.CITY_NAME AS DEST_CITY,
		COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHT,
		AVG(f.DISTANCE) AS AVERAGE_DISTANCE
        
FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN Airport as a1
ON a1.AIRPORT_ID = f.DEST_AIRPORT_ID
GROUP BY ORIGIN_ID,DEST_ID,ORIGIN_CITY,DEST_CITY
HAVING TOTAL_FLIGHT >= 20
ORDER BY AVERAGE_DISTANCE DESC;


#. For each airline, find the flight ID that carried the maximum total cargo (FREIGHT + MAIL).

WITH AIRLINE_CARGO AS
(SELECT a.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.FLIGHT_ID,ifnull(fm.FREIGHT,0) as FREIGHTS,ifnull(fm.MAIL,0) AS MAILS
FROM AIRLINE AS a
JOIN Flight as f
ON a.AIRLINE_ID = f.AIRLINE_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID),

AIRLINE_TOTAL_CARGO AS

(SELECT AIRLINE_ID,UNIQUE_CARRIER_NAME,FLIGHT_ID,(FREIGHTS + MAILS) AS TOTAL_CARGO
FROM AIRLINE_CARGO),

RANKS_TOTAL_CARGO AS

(SELECT AIRLINE_ID,UNIQUE_CARRIER_NAME,FLIGHT_ID,TOTAL_CARGO,
dense_rank() over(partition by UNIQUE_CARRIER_NAME order by TOTAL_CARGO desc) as ranks
FROM AIRLINE_TOTAL_CARGO)

SELECT *
FROM RANKS_TOTAL_CARGO
WHERE ranks = 1 AND TOTAL_CARGO <> 0;

#. Calculate the rolling 3-month moving average of total passengers for each airline (ordered by YEAR, MONTH)
WITH Rolling_AVG AS
(SELECT a.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.YEAR,F.MONTH,ROUND(sum(fm.PASSENGERS),2) AS TOTAL_PASSENGER
FROM Airline as a
JOIN Flight as f
ON a.AIRLINE_ID = f.AIRLINE_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY a.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.YEAR,F.MONTH)

SELECT AIRLINE_ID,UNIQUE_CARRIER_NAME,YEAR,MONTH,TOTAL_PASSENGER,
AVG(TOTAL_PASSENGER) OVER(partition by UNIQUE_CARRIER_NAME ORDER BY YEAR,MONTH ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
) AS ROLL_AVG
FROM Rolling_AVG
ORDER BY AIRLINE_ID,YEAR,MONTH;

#. Find all cities that have 2 or more airports but where one airport handles at least 5× more flights than another.

WITH TOTAL_FLIGHT_CITYS AS
(select a.AIRPORT_ID,a.CITY_NAME,
(select count(f.FLIGHT_ID) FROM Flight as f where a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID) 
+
(select count(f1.FLIGHT_ID) FROM Flight as f1 where a.AIRPORT_ID = f1.DEST_AIRPORT_ID) AS TOTAL_FLIGHT
FROM Airport as a),

CITY_FLIGHTS AS

(SELECT CITY_NAME,
COUNT(AIRPORT_ID) TOTAL_AIRPORTS,MAX(TOTAL_FLIGHT) AS MAX_FLIGHTS,MIN(TOTAL_FLIGHT) AS MIN_FLIGHTS
FROM TOTAL_FLIGHT_CITYS
GROUP BY CITY_NAME)

SELECT *
FROM CITY_FLIGHTS
WHERE TOTAL_AIRPORTS >= 2
  AND MAX_FLIGHTS >= 5 * MIN_FLIGHTS;

#. For every quarter, list the airline that transported the highest percentage of total passengers.

WITH Airline_passenger as
(SELECT a.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.QUARTER,SUM(fm.PASSENGERS) as TOTAL_PASSENGER
FROM Airline as A
JOIN Flight as f
ON a.AIRLINE_ID = f.AIRLINE_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY a.AIRLINE_ID,a.UNIQUE_CARRIER_NAME,f.QUARTER),

Quarter_Total AS 

(SELECT QUARTER,sum(TOTAL_PASSENGER) AS QUARTER_TOTAL_PASS
FROM Airline_passenger
GROUP BY QUARTER),

Rank_quarter AS

(SELECT ap.AIRLINE_ID,ap.UNIQUE_CARRIER_NAME,ap.QUARTER,
round((TOTAL_PASSENGER /  QUARTER_TOTAL_PASS) * 100 ,2) as Quarter_percetage
FROM Airline_passenger as ap
JOIN Quarter_Total as qt
ON ap.QUARTER = qt.QUARTER),

Highest_rank as

(SELECT AIRLINE_ID,UNIQUE_CARRIER_NAME,QUARTER,Quarter_percetage,
rank() OVER(partition by QUARTER ORDER BY Quarter_percetage DESC) AS highest_quarter
FROM Rank_quarter)

select *
from Highest_rank
where highest_quarter = 1;


#. Detect all airports from which flights depart but no flights ever arrive (zero inbound flights).

select distinct a.CITY_NAME AS ORIGIN_CITY
from airport as a
join flight as f
on a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID 
where a.AIRPORT_ID not in  (select a1.AIRPORT_ID
							from airport as a1
							join flight as f1
							on a1.AIRPORT_ID = f1.DEST_AIRPORT_ID);                            

#. Find “triangle routes”:
-- Airline flies:
-- A → B
-- B → C
-- C → A
-- All in the same year.
SELECT f1.AIRLINE_ID,
	   f1.YEAR,
	   f1.ORIGIN_AIRPORT_ID AS A,
	   f1.DEST_AIRPORT_ID AS B,
       f2.DEST_AIRPORT_ID AS C, 
	   f3.ORIGIN_AIRPORT_ID AS C_to_A_Start,
       f3.DEST_AIRPORT_ID AS C_to_A_End
       
FROM FLIGHT AS f1
JOIN FLIGHT AS f2
ON f1.AIRLINE_ID = f2.AIRLINE_ID
AND f1.YEAR = f2.YEAR
AND f1.DEST_AIRPORT_ID = f2.ORIGIN_AIRPORT_ID #--B -> C

JOIN FLIGHT AS f3
ON f3.AIRLINE_ID = f1.AIRLINE_ID
AND f3.YEAR = f1.YEAR
AND f2.DEST_AIRPORT_ID = f3.ORIGIN_AIRPORT_ID #--C -> A
AND f3.DEST_AIRPORT_ID = f1.ORIGIN_AIRPORT_ID; #return to A

#. Calculate the year-over-year growth rate in total passengers for each city (based on airport passengers).

WITH City_year as 
(SELECT a.CITY_NAME,f.YEAR,sum(fm.PASSENGERS) AS TOTAL_PASSENGER
FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN Airport as a1
ON a1.AIRPORT_ID = f.DEST_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY a.CITY_NAME,f.YEAR),

YOY AS 

(SELECT CITY_NAME,YEAR,TOTAL_PASSENGER,
lag(TOTAL_PASSENGER) OVER(partition by CITY_NAME ORDER BY YEAR) AS PREV_YEAR_TOTAL
FROM City_year)

SELECT CITY_NAME,YEAR,TOTAL_PASSENGER,PREV_YEAR_TOTAL,
CASE
WHEN PREV_YEAR_TOTAL IS NULL THEN NULL
ELSE ROUND(((TOTAL_PASSENGER - PREV_YEAR_TOTAL) / PREV_YEAR_TOTAL) * 100,2)
END AS YOY_GROWTH
FROM YOY;

#. List all flights where the passenger count is below the median passenger count for that particular distance group.(SELECT f.FLIGHT_ID,f.DISTANCE,sum(fm.PASSENGERS)  AS Total_passenger

WITH PASSENGERS as
(SELECT f.FLIGHT_ID,f.DISTANCE,SUM(fm.PASSENGERS) AS PASSENGER_COUNT
FROM Flight as f
JOIN FlightMetrics as fm
ON f.FLIGHT_ID = fm.FLIGHT_ID
group by f.FLIGHT_ID,f.DISTANCE),

Ranked as 

(SELECT FLIGHT_ID,DISTANCE,PASSENGER_COUNT,
row_number() over(partition by DISTANCE order by PASSENGER_COUNT) AS RANKS,
COUNT(*) OVER(partition by DISTANCE) AS TOTAL_ROW
FROM PASSENGERS),

Median as

(SELECT DISTANCE,AVG(PASSENGER_COUNT) as Median_passenger
FROM Ranked
WHERE RANKS IN (FLOOR((TOTAL_ROW + 1) / 2),CEIL((TOTAL_ROW + 1) / 2))
GROUP BY DISTANCE)

SELECT *
FROM PASSENGERS as p
JOIN Median as m
ON p.DISTANCE = m.DISTANCE
WHERE p.PASSENGER_COUNT < m.Median_passenger;

#. Find cities where more than 40% of total passengers are carried by a single airline (dominant airline per city).

WITH CITY_PASSENGERS as
(SELECT a.CITY_NAME,SUM(fm.PASSENGERS) AS CITY_TOTAL_PASSENGERS
FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY a.CITY_NAME),

AIRLINE_PASSENGERS as

(select a1.CITY_NAME,a.UNIQUE_CARRIER_NAME,sum(fm.PASSENGERS) as AIRLINE_CITY_PASSENGERS
FROM Airline as a
JOIN flight as f
on a.AIRLINE_ID = f.AIRLINE_ID
JOIN flightmetrics as fm
on fm.FLIGHT_ID = f.FLIGHT_ID
JOIN Airport as a1
ON a1.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
GROUP BY a1.CITY_NAME,a.UNIQUE_CARRIER_NAME)

SELECT cp.CITY_NAME,ap.UNIQUE_CARRIER_NAME,ap.AIRLINE_CITY_PASSENGERS,cp.CITY_TOTAL_PASSENGERS,
ROUND((ap.AIRLINE_CITY_PASSENGERS / cp.CITY_TOTAL_PASSENGERS) * 100,2) as percentage
FROM CITY_PASSENGERS AS cp
JOIN AIRLINE_PASSENGERS AS ap
ON cp.CITY_NAME = ap.CITY_NAME
WHERE ROUND((ap.AIRLINE_CITY_PASSENGERS / cp.CITY_TOTAL_PASSENGERS) * 100,2) > 40;







