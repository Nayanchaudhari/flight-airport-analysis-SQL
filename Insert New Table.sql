#Add new file with city_name and poulation.
select * from city;
select * from all_city_pop;

SELECT City_id,substring_index(CityName,',',1) as City_name,STATE_ABR,State_NM,cp.Population
FROM city as c
left join all_city_pop as cp
on c.CityName = cp.city_name;


SET SQL_SAFE_UPDATES = 0;

UPDATE city
SET CityName = substring_index(CityName,',',1);

CREATE TABLE City_New
(SELECT City_id,substring_index(CityName,',',1) as City_name,STATE_ABR,State_NM,cp.Population
FROM city as c
left join all_city_pop as cp
on c.CityName = cp.city_name);

SELECT * 
FROM City_New;

#--Update Airport table
SELECT *
FROM Airport;

UPDATE Airport
SET CITY_NAME = substring_index(CITY_NAME,',',1);


