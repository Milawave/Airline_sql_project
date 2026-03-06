1.Выведите название самолетов, которые имеют менее 50 посадочных мест?

select a.model, count (s.seat_no) as "количество мест"
from seats s
join aircrafts a on a.aircraft_code = s.aircraft_code 
group by a.model
having count (s.seat_no) < 50
order by "количество мест"

2.Выведите процентное изменение ежемесячной суммы бронирования билетов, округленной до сотых.

select date_trunc ('month', book_date), sum(total_amount),  lag(sum(total_amount)) over(order by 'month'),
round((sum(total_amount) - lag(sum(total_amount))over (order by 'month'))*100/lag(sum(total_amount)) over (order by 'month'), 2)
from bookings b 
group by "date_trunc"
order by "date_trunc"

3.Выведите названия самолетов не имеющих бизнес - класс. Решение должно быть через функцию array_agg.

select a.model, array_agg(s.fare_conditions)
from aircrafts a 
join seats s on a.aircraft_code = s.aircraft_code
group by  a.model
having 'Business' != all (array_agg(s.fare_conditions))


4.Найдите процентное соотношение перелетов по маршрутам от общего количества перелетов.
Выведите в результат названия аэропортов и процентное отношение.
Решение должно быть через оконную функцию.
 
select f.departure_airport,f.arrival_airport, concat (a.airport_name,'', air.airport_name) as "Название аэропортов", 
count(f.flight_id) as "Количество рейсов", 
count(f.flight_no)*100/ sum(count (f.flight_no)) over() as "Отношение"
from flights f 
join airports a on f.departure_airport = a.airport_code
join airports air on air.airport_code = f.arrival_airport
group by f.departure_airport,f.arrival_airport, a.airport_name, air.airport_name

5.Выведите количество пассажиров по каждому коду сотового оператора, если учесть, что код оператора - это три символа после +7

select substring ((contact_data->>'phone'), 3, 3), count (passenger_name) 
from tickets 
group by (substring ((contact_data->>'phone'), 3, 3))


6.Классифицируйте финансовые обороты (сумма стоимости перелетов) по маршрутам:
 До 50 млн - low
 От 50 млн включительно до 150 млн - middle
 От 150 млн включительно - high
 Выведите в результат количество маршрутов в каждом полученном классе
 
select "case", count(*)
from(
select concat(f.departure_airport,f.arrival_airport),  sum(tf.amount),
case
when sum(tf.amount) < 50000000 then 'low'
when sum(tf.amount) >= 50000000 and sum(tf.amount) < 150000000 then 'middle'
when sum(tf.amount) >= 150000000 then 'high'
end
from flights f 
join ticket_flights tf on f.flight_id = tf.flight_id 
group by f.departure_airport,f.arrival_airport)
group by "case"

7.Вычислите медиану стоимости перелетов, медиану размера бронирования и отношение медианы бронирования
к медиане стоимости перелетов, округленной до сотых

select "медиана бронирования", "медиана перелетов", round (("медиана бронирования"/"медиана перелетов")::numeric, 2)
from(
select percentile_cont (0.5) WITHIN GROUP (ORDER BY b.total_amount) as "медиана бронирования"
from bookings b)
cross join (select percentile_cont (0.5) WITHIN GROUP (ORDER BY tf.amount) as "медиана перелетов"
from ticket_flights tf) 
