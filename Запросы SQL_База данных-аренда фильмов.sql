
SET search_path TO public;

--Выведем уникальные названия городов из таблицы городов.
select distinct (city)
from city c;


--А теперь выведем только те города,
--названия которых начинаются на “L” и заканчиваются на “a”, и названия не содержат пробелов.


select (city)
from city c
where city like 'L%' and city like '%a' and not city ::text like '% %'
order by city


--Получим из таблицы платежей за прокат фильмов информацию по платежам, которые выполнялись 
--в промежуток с 17 июня 2005 года по 19 июня 2005 года включительно, 
--и стоимость которых превышает 1.00.
--Платежи отсортируем по дате платежа.

select payment_id, payment_date, amount 
from payment p 
where payment_date :: date between '06-17-2005' and '06-19-2005' and amount >=1.00
order by payment_date desc 




-- Выведем информацию о 10-ти последних платежах за прокат фильмов.

select payment_id, payment_date, amount 
from payment p 
order by payment_date desc 
limit 10



--Выведем следующую информацию по покупателям:
--  1. Фамилия и имя (в одной колонке через пробел)
--  2. Электронная почта
--  3. Длину значения поля email
--  4. Дату последнего обновления записи о покупателе (без времени)
--Каждой колонке зададим наименование на русском языке.

select concat(first_name,' ',last_name)"Имя Фамилия", email Емейл, char_length(email) "Длина Email", last_update::date "Дата"
from customer


--Выведим одним запросом только активных покупателей, имена которых KELLY или WILLIE.
--Все буквы в фамилии и имени из верхнего регистра переведем в нижний регистр.

select lower(first_name) first_name, (select lower(last_name) last_name), active
from customer
where activebool is true and (first_name='KELLY' or first_name='WILLIE')
order by first_name


--Выведем информацию о фильмах, у которых рейтинг “R” и стоимость аренды указана от 
--0.00 до 3.00 включительно, а также фильмы c рейтингом “PG-13” и стоимостью аренды больше или равной 4.00.

select film_id, title, rating, description, rental_rate
from film f 
where rating = 'R' and (rental_rate>=0.00 or rental_rate<=3.00) or (rating = 'PG-13' and (rental_rate>=4.00))
order by film_id asc  

--Получим информацию о трёх фильмах с самым длинным описанием фильма.

select film_id, title, (select character_length(description) description)
from film f 
order by description desc 
limit 3


-- Выведите Email каждого покупателя, разделив значение Email на 2 отдельных колонки:
--в первой колонке значение, указанное до @, 
--во второй колонке значение, указанное после @.

select split_part(email, '@', 1) "Email before @", (select split_part(email, '@', 2) "Email after @"), customer_id, email
from customer c 
order by customer_id


--Скорректируем значения в новых колонках: 
--первая буква строки будет заглавной, остальные строчными.

select customer_id, email,
	concat(upper(left(split_part(email, '@', 1), 1)), lower(right(split_part(email, '@', 1), -1))) "Email before @",
	concat(upper(left(split_part(email, '@', 2), 1)), lower(right(split_part(email, '@', 2), -1))) "Email after @"
from customer 
order by customer_id
