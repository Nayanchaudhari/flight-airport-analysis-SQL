# --Create view-- and -- Stored Procedure

#Busy Flight Route Create View

CREATE VIEW Busy_Flight_Route AS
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
LIMIT 1;

SELECT *
FROM Busy_Flight_Route;

#--Stored Procedure--

Delimiter //
CREATE procedure Traffic()
BEGIN
SELECT f.ORIGIN_AIRPORT_ID,a.CITY_NAME,
SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,COUNT(fm.FLIGHT_ID) AS TOTAL_FLIGHT

FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY f.ORIGIN_AIRPORT_ID,a.CITY_NAME
ORDER BY TOTAL_PASSENGERS DESC
LIMIT 10;
END //
Delimiter ;

CALL traffic();

#-------------#

Delimiter //
create procedure State_Level_Traffic(IN STATE VARCHAR(30))
BEGIN
SELECT f.ORIGIN_AIRPORT_ID,a.CITY_NAME,
SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,COUNT(fm.FLIGHT_ID) AS TOTAL_FLIGHT

FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID
WHERE a.STATE_ABR = STATE

GROUP BY f.ORIGIN_AIRPORT_ID,a.CITY_NAME
ORDER BY TOTAL_PASSENGERS DESC;
END //
Delimiter ;

CALL State_Level_Traffic("FL");

#------------------------------------#

Delimiter //
create procedure ap_top_routes_by_passenger(IN threshold INT)
BEGIN
SELECT f.ORIGIN_AIRPORT_ID,a.CITY_NAME,
SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,COUNT(fm.FLIGHT_ID) AS TOTAL_FLIGHT

FROM Airport as a
JOIN Flight as f
ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN FlightMetrics as fm
ON fm.FLIGHT_ID = f.FLIGHT_ID

GROUP BY f.ORIGIN_AIRPORT_ID,a.CITY_NAME
HAVING TOTAL_PASSENGERS > threshold
ORDER BY TOTAL_PASSENGERS DESC;
END //

Delimiter ;
call ap_top_routes_by_passenger(10000);