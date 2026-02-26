SELECT * FROM artist;
SELECT * FROM canvas_size;
SELECT * FROM image_link;
SELECT * FROM museum;
SELECT * FROM museum_hours;
SELECT * FROM product_size;
SELECT * FROM subject;
SELECT * FROM work;

--1. Fetch all the paintings which are not displayed on any museums?
	SELECT *
	FROM work 
	WHERE museum_id IS NULL;
	
--2. Are there museums without any paintings?
	SELECT m.museum_id, m.name
	FROM museum m 
	LEFT JOIN work w ON w.museum_id = m.museum_id
	WHERE w.name IS NULL;

--3. How many paintings have an asking price of more than their regular price?
	SELECT COUNT(work_id) AS count_of_paintings
	FROM product_size 
	WHERE sale_price > regular_price;
	
--4. Identify the paintings whose asking price is less than 50% of its regular price
	SELECT w.name, p.sale_price, p.regular_price
	FROM work w 
	INNER JOIN product_size p ON w.work_id = p.work_id
	WHERE sale_price < (regular_price * 0.50);
	
--5. Which canva size costs the most?
	SELECT cs.label
	FROM product_size ps
	JOIN canvas_size cs ON cs.size_id::text = ps.size_id
	WHERE ps.sale_price = 
						(SELECT MAX(sale_price) 
						FROM product_size);
						
--6. Delete duplicate records from work, product_size, subject and image_link tables
--Deleting duplicate records from work table
	DELETE FROM work
	WHERE ctid IN (
		SELECT ctid FROM(
			SELECT ctid, ROW_NUMBER() OVER(PARTITION BY work_id) AS rn
			FROM work
		) WHERE rn>1
	);
--Deleting duplicate records from product_size table
	DELETE FROM product_size
	WHERE ctid IN (
		SELECT ctid FROM(
			SELECT ctid, ROW_NUMBER() OVER(PARTITION BY work_id,size_id) AS rn
			FROM product_size
		) WHERE rn>1
	);
--Deleting duplicate records from subject table
	DELETE FROM subject
	WHERE ctid IN (
		SELECT ctid FROM(
			SELECT ctid, ROW_NUMBER() OVER(PARTITION BY work_id,subject) AS rn
			FROM subject
	    ) WHERE rn>1
	);
--Deleting duplicate records from image_link table
	DELETE FROM image_link
	WHERE ctid IN (
		SELECT ctid FROM(
			SELECT ctid, ROW_NUMBER() OVER(PARTITION BY work_id) AS rn
			FROM image_link
		) WHERE rn>1
	);

--7. Identify the museums with invalid city information in the given dataset
	SELECT *
	FROM museum
	WHERE city IS NULL
	   OR city = ''
	   OR city ~ '[0-9]';

--8. Museum_Hours table has 1 invalid entry. Identify it and remove it.
	DELETE FROM museum_hours 
	WHERE day NOT IN ('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')
	   OR open IS NULL
	   OR close IS NULL;
	   
--9. Fetch the top 10 most famous painting subject
	SELECT subject, count(subject) as num_of_paintings,
	       rank() OVER(ORDER BY count(subject) DESC)
	FROM subject 
	GROUP BY subject
	ORDER BY count(subject) DESC
	LIMIT 10;

--10. Identify the museums which are open on both Sunday and Monday. 
-- Display museum name, city.
	SELECT m.name, m.city 
	FROM museum m 
	INNER JOIN museum_hours mh ON m.museum_id = mh.museum_id
	WHERE mh.day IN ('Sunday','Monday')
	GROUP BY m.museum_id, m.name, m.city 
	HAVING COUNT(DISTINCT mh.day) = 2;

--11. How many museums are open every single day?
	SELECT COUNT(museum_id) AS count_of_museums 
	FROM(
	    SELECT museum_id, COUNT(DISTINCT day)
	    FROM museum_hours
	    GROUP BY museum_id
	    HAVING COUNT(DISTINCT day) = 7
	) t;
	
--12. Which are the top 5 most popular museum? (Popularity is defined based on most
--no of paintings in a museum)
	SELECT m.name, COUNT(w.name) AS count_of_paintings
	FROM museum m 
	INNER JOIN work w ON m.museum_id = w.museum_id
	GROUP BY m.name
	ORDER BY count(w.name) DESC
	LIMIT 5;

--13. Who are the top 5 most popular artist?(Popularity is defined based on most no of paintings done by an artist)
	SELECT a.full_name, COUNT(w.name) AS num_of_paintings
	FROM artist a 
	INNER JOIN work w ON a.artist_id = w.artist_id
	GROUP BY a.full_name
	ORDER BY count(w.name) DESC
	LIMIT 5;

--14. Display the 3 least popular canva sizes
	SELECT label, count_of_paintings, rank 
	FROM( 
	    SELECT cs.label, COUNT(w.name) AS count_of_paintings,
	           DENSE_RANK() OVER(ORDER BY COUNT(w.name)) AS rank
	    FROM canvas_size cs 
	    LEFT JOIN product_size p ON cs.size_id::text = p.size_id
	    INNER JOIN work w ON p.work_id = w.work_id
	    GROUP BY label
	) 
	WHERE rank <=3;

--15. Which museum is open for the longest during a day. 
--Dispay museum name, state and hours open and which day?
	SELECT name, duration, rank 
	FROM(
	    SELECT m.name, MAX(mh.close::time - mh.open::time) AS duration,
	           DENSE_RANK() OVER(ORDER BY MAX(mh.close::time - mh.open::time) DESC) AS rank
	    FROM museum m 
	    INNER JOIN museum_hours mh ON m.museum_id = mh.museum_id
	    GROUP BY m.name
	) 
	WHERE rank = 1;

--16. Which museum has the most no of most popular painting style?
	WITH most_popular_style AS (
	    SELECT style
	    FROM work
	    GROUP BY style
	    ORDER BY COUNT(*) DESC
	    LIMIT 1
	)
	SELECT m.name, COUNT(*) AS num_of_paintings
	FROM museum m
	JOIN work w ON m.museum_id = w.museum_id
	JOIN most_popular_style s ON w.style = s.style
	GROUP BY m.name
	ORDER BY COUNT(*) DESC
	LIMIT 1;

--17. Identify the artists whose paintings are displayed in multiple countries.
	SELECT a.full_name, COUNT(DISTINCT m.country) AS count_of_countries 
	FROM artist a
	INNER JOIN work w ON a.artist_id = w.artist_id
	INNER JOIN museum m ON w.museum_id = m.museum_id
	GROUP BY a.full_name
	HAVING COUNT(DISTINCT m.country) > 1
	ORDER BY count_of_countries DESC;

--18. Display the country and the city with most no of museums. 
--Output 2 seperate columns to mention the city and country. 
--If there are multiple value, seperate them with comma.
	WITH country_count AS(
	    SELECT country, COUNT(*) AS no_of_museumsincountry
	    FROM museum
	    GROUP BY country
	), 
	city_count AS(
	    SELECT city, COUNT(*) AS no_of_museumswithcity
	    FROM museum
	    GROUP BY city
	)
	SELECT 
	    (SELECT STRING_AGG(country, ', ') 
	     FROM country_count
	     WHERE no_of_museumsincountry = (SELECT MAX(no_of_museumsincountry) FROM country_count)
	    ) AS country_with_most_museums,
	    
	    (SELECT STRING_AGG(city, ', ') 
	     FROM city_count
	     WHERE no_of_museumswithcity = (SELECT MAX(no_of_museumswithcity) FROM city_count)
	    ) AS city_with_most_museums;

--19. Identify the artist and the museum where the most expensive and least expensive painting is placed. 
--Display the artist name, sale_price, painting name, museum name, museum city and canvas label
	WITH expensive_painting AS (
	    SELECT a.full_name AS artist_name, m.name AS museum_name,
	           ps.sale_price AS saleprice, w.name AS painting_name,
	           m.city AS museum_city, cs.label AS canvas_label
	    FROM artist a
	    INNER JOIN work w ON a.artist_id = w.artist_id
	    INNER JOIN museum m ON m.museum_id = w.museum_id
	    INNER JOIN product_size ps ON ps.work_id = w.work_id
	    INNER JOIN canvas_size cs ON cs.size_id::text = ps.size_id
	    WHERE ps.sale_price = (SELECT MAX(sale_price) FROM product_size)
	),
	least_expensive_painting AS (
	    SELECT a.full_name AS artist_name, m.name AS museum_name,
	           ps.sale_price AS saleprice, w.name AS painting_name,
	           m.city AS museum_city, cs.label AS canvas_label
	    FROM artist a
	    INNER JOIN work w ON a.artist_id = w.artist_id
	    INNER JOIN museum m ON m.museum_id = w.museum_id
	    INNER JOIN product_size ps ON ps.work_id = w.work_id
	    INNER JOIN canvas_size cs ON cs.size_id::text = ps.size_id
	    WHERE ps.sale_price = (SELECT MIN(sale_price) FROM product_size)
	)
	SELECT artist_name, museum_name, saleprice, painting_name, museum_city, canvas_label
	FROM expensive_painting
	UNION ALL
	SELECT artist_name, museum_name, saleprice, painting_name, museum_city, canvas_label
	FROM least_expensive_painting;
	
--20. Which country has the 5th highest no of paintings?
	SELECT country, num_of_paintings 
	FROM(
	    SELECT m.country, COUNT(w.name) AS num_of_paintings,
	           DENSE_RANK() OVER(ORDER BY COUNT(w.name) DESC) AS rank
	    FROM museum m 
	    INNER JOIN work w ON m.museum_id = w.museum_id
	    GROUP BY m.country
	) 
	WHERE rank = 5;
	
--21. Which are the 3 most popular and 3 least popular painting styles?
	WITH popular_style AS(
	    SELECT * FROM(
	        SELECT style, COUNT(*) AS count_of_styles,
	               DENSE_RANK() OVER(ORDER BY COUNT(*) DESC) AS rank
	        FROM work
	        GROUP BY style
	    ) WHERE rank <=3
	),
	least_popular_style AS(
	    SELECT * FROM(
	        SELECT style, COUNT(*) AS count_of_styles,
	               DENSE_RANK() OVER(ORDER BY COUNT(*)) AS rank
	        FROM work
	        GROUP BY style
	    ) WHERE rank <=3
	)
	SELECT style,
	       'Most Popular' AS remarks
	FROM popular_style
	UNION ALL
	SELECT style,
	       'Least Popular' AS remarks
	FROM least_popular_style;
	
--22. Which artist has the most no of Portraits paintings outside USA?. 
--Display artist name, no of paintings and the artist nationality
	SELECT artist_name, artist_nationality, numofpaintings 
	FROM(
	    SELECT a.full_name AS artist_name,
	           a.nationality AS artist_nationality, 
	           COUNT(w.name) AS numofpaintings,
	           DENSE_RANK() OVER(ORDER BY COUNT(w.name) DESC) AS rank
	    FROM artist a
	    INNER JOIN work w ON a.artist_id = w.artist_id
	    INNER JOIN museum m ON m.museum_id = w.museum_id
	    INNER JOIN subject s ON s.work_id = w.work_id
	    WHERE m.country != 'USA' 
	      AND s.subject = 'Portraits'
	    GROUP BY a.full_name, a.nationality
	) 
	WHERE rank = 1;