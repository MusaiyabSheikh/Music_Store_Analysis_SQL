-- Q1:Who is the senior most employee

Select * From employee
ORDER by levels desc
Limit 1;

-- Q2:Which countries have the most invoices?

Select Count(*) as C,billing_country 
From invoice
group by billing_country
order by c desc;

-- Q3:Top 3 values of total invoice?

Select invoice_id,total as value
from invoice
order by value desc
Limit 3;

-- Q4:Which city has the best customers?

Select billing_city,sum(total) as revenue 
from invoice
group by billing_city
order by revenue desc
limit 1
;

-- Q5:Who is the best customer?

select customer.customer_id,customer.first_name,customer.last_name,sum(invoice.total) as revenue
from customer 
Join invoice on customer.customer_id= invoice.customer_id
group by customer.customer_id
order by revenue desc
limit 1;

-- Q6:return email,first name,last name and genre of all rock music listeners?

select Distinct email,first_name,last_name
from customer
Join invoice on customer.customer_id = invoice.customer_id
Join invoice_line on invoice.invoice_id = invoice_line.invoice_id
Where track_id IN(
        Select track_id From track
		Join genre on track.genre_id = genre.genre_id
		Where genre.name LIKE 'Rock'
)		
order by email;

-- Q7:invite artist who have written most rock music.

Select artist.artist_id,artist.name,Count(artist.artist_id) as number_of_songs 
from track
Join album on track.album_id= album.album_id
Join artist on album.artist_id= artist.artist_id
Join genre on track.genre_id= genre.genre_id
where genre.name LIKE 'Rock'
Group BY artist.artist_id
Order by number_of_songs desc
Limit 10;


-- Q8:return song name that have lenght longer than average song lenght

Select name,milliseconds 
from track
Where milliseconds > (
          Select AVG(milliseconds) as avg_track_lenght
		  From track)
order by milliseconds desc;		  


-- Q9:How much each customer spent on each artist?

With best_selling_artist As (
     Select artist.artist_id As artist_id,artist.name as artist_name, 
	 Sum(invoice_line.unit_price*invoice_line.quantity) as total_sales
	 from invoice_line
	 join track on track.track_id = invoice_line.track_id
	 join album on album.album_id = track.album_id
	 join artist on artist.artist_id =album.artist_id
	 group by 1
	 order by 3 desc
	 limit 1
)
Select c.customer_id,c.first_name,c.last_name,bsa.artist_name,Sum(il.unit_price*il.quantity) as amount_spent
from invoice i
join customer c on c.customer_id = i.customer_id
join invoice_line il on il.invoice_id = i.invoice_id
join track t on t.track_id = il.track_id
join album alb on alb.album_id=t.album_id
join best_selling_artist bsa on bsa.artist_id = alb.artist_id
group by 1,2,3,4
order by 5 desc;

-- Q10:most popular genre country wise in terms of sales


WITH popular_genre AS 
(
    SELECT COUNT(invoice_line.quantity) AS purchases, customer.country, genre.name, genre.genre_id, 
	ROW_NUMBER() OVER(PARTITION BY customer.country ORDER BY COUNT(invoice_line.quantity) DESC) AS RowNo 
    FROM invoice_line 
	JOIN invoice ON invoice.invoice_id = invoice_line.invoice_id
	JOIN customer ON customer.customer_id = invoice.customer_id
	JOIN track ON track.track_id = invoice_line.track_id
	JOIN genre ON genre.genre_id = track.genre_id
	GROUP BY 2,3,4
	ORDER BY 2 ASC, 1 DESC
)
SELECT * FROM popular_genre WHERE RowNo <= 1;


select * from invoice_line;



/* Q3: Write a query that determines the customer that has spent the most on music for each country. 
Write a query that returns the country along with the top customer and how much they spent. 
For countries where the top amount spent is shared, provide all customers who spent this amount. */


WITH Customter_with_country AS (
		SELECT customer.customer_id,first_name,last_name,billing_country,SUM(total) AS total_spending,
	    ROW_NUMBER() OVER(PARTITION BY billing_country ORDER BY SUM(total) DESC) AS RowNo 
		FROM invoice
		JOIN customer ON customer.customer_id = invoice.customer_id
		GROUP BY 1,2,3,4
		ORDER BY 4 ASC,5 DESC)
SELECT * FROM Customter_with_country WHERE RowNo <= 1
