SET search_path TO public;


--Выведем для каждого покупателя его адрес проживания, 
--город и страну проживания.

select concat(c.first_name, ' ', c.last_name) as "Фамилия и имя покупателя", 
a.address as "Адрес", c2.city as "Город" , 
c3.country as "Страна"
from customer c 
join address a on c.address_id = a.address_id
join city c2 on a.city_id = c2.city_id 
join country c3 on c2.country_id = c3.country_id 

--Посчитаем для каждого магазина количество его покупателей.


--№1
select store_id as "ID магазина", count(*) as "Количество покупателей"
from customer c 
group by store_id


--№2

select distinct 
(select count(*)
 from customer c 
 where store_id =1) as "Магазин 1", 
 (select count(*)
from customer c 
where store_id =2) as "Магазин 2"
from customer c 
group by store_id



--Выведем только те магазины, 
--у которых количество покупателей больше 300-от.
--Используем фильтрацию по сгруппированным строкам и функции агрегации.

select store_id as "ID магазина", count(*) as "Количество покупателей"
from customer c 
group by store_id
having  count(*)>300



-- Добавим информацию о городе, а также фамилию и имя продавца, который работает в этом магазине

select t1."ID магазина", t1."Количество покупателей", t2.city as "Город", concat(s.first_name, ' ', s.last_name) as "Имя сотрудника" 
from (select store_id as "ID магазина", count(*) as "Количество покупателей"
 from customer c 
 group by store_id
 having  count(*)>300) t1
join (select *
  from store s
  join address a on s.address_id = a.address_id 
  join city c on a.city_id = c.city_id 
  where store_id=1) t2 on t2.store_id = t2.store_id
join staff s on s.staff_id=t1."ID магазина"


--Выведем ТОП-5 покупателей, 
--которые взяли в аренду за всё время наибольшее количество фильмов

select concat(t1.first_name, ' ', t1.last_name) as "Фамилия и имя покупателя", t1.count "Количество фильмов"
from (select r.customer_id, c.first_name, c.last_name, count(*)
 from rental r 
 left join customer c on r.customer_id = c.customer_id 
 group by r.customer_id, c.first_name, c.last_name
 order by "count" desc 
 limit 5) t1



--Посчитаем для каждого покупателя 4 аналитических показателя:
--  1. количество фильмов, которые он взял в аренду
--  2. общую стоимость платежей за аренду всех фильмов, округлим до целого числа. 
--  3. минимальное значение платежа за аренду фильма
--  4. максимальное значение платежа за аренду фильма

select c.customer_id as "ID покупателя", concat(c.first_name, ' ', c.last_name) as "Фамилия Имя покупателя", 
 count(*) as "Кол-во фильмов",
 sum(round(p.amount,0)) as "Общая стоимость платежей",
 min(p.amount) as "Минимальная стоимость платежей", 
 max(p.amount) "Максимальная стоимость платежей"  
from customer c
join payment p on c.customer_id = p.customer_id 
group by c.customer_id
order by c.customer_id


--Составим все возможные пары городов так, чтобы 
--в результате не было пар с одинаковыми названиями городов. Представим через Декартово произведение.


select Город_1, Город_2
from(select distinct t1.city as "Город_1", t2.city as "Город_2"
from city t1 
cross join (select city_id, city from city) as t2)
where Город_1 != Город_2
group by Город_1, Город_2
order by Город_1, Город_2



--ЗАДАНИЕ №6
--Вычислим для каждого покупателя среднее количество 
--дней, за которые он возвращает фильмы. В результате будут дробные значения, а не интервал.

--Для этого используем данные из таблицы rental о дате выдачи фильма в аренду (поле rental_date) и 
--дату возврата (поле return_date), 

 select distinct (customer_id) as "ID покупателя", round(avg(return_date::date-rental_date::date), 2) as "Среднее кол-во дней на возврат"
 from rental
 group by customer_id
 order by customer_id asc
