TABLE stations;

FROM stations
SELECT name;

FROM stations
|> WHERE capacity > 15
|> SELECT name, capacity;
