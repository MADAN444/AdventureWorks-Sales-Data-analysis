-- exploratory data analysis

select count(`Order Quantity`),sum(`sales amount`)
from sales_data;

select * from products;
select * from sales_data;


/*Identifies top-performing products by total revenue to prioritize high-value inventory and marketing focus.*/

select p.product,sum(s.`sales amount`) as revenue
from sales_data s
join products p on s.productkey = p.productkey
group by product
order by revenue desc ;


/* Analyzes product demand and pricing to evaluate how unit costs influence order volume and total revenue contribution.*/

select p.product,sum(s.`Order Quantity`) orderquantity ,round(sum(s.`sales amount`)) as revenue,s.`Unit Price`
from sales_data s
join products p on s.productkey = p.productkey
group by product,`Unit Price`
order by sum(`Order Quantity`) desc ;


/*Aggregates total revenue by fiscal year to monitor long-term financial performance and track annual growth trends.*/

select 
round(sum(s.`sales amount`)) total_revenue,
c.fiscal_year
from sales_data s
join calendar c on s.`orderdatekey`= c.datekey
group by fiscal_year
order by total_revenue desc;


/*Segments total revenue by product price tiers to evaluate the performance of budget, mid-range, and luxury market categories.*/

 with budget_category as 
 (
 select 
 s.`sales amount` revenue,
 s.`unit price` cost
from sales_data s
 )
 select sum(revenue) total_rev,
 case 
	when cost < 500 then 'budget'
    when cost between 500 and 2000 then 'mid_range'
    when cost > 2000 then 'luxury'
 end as category
 from budget_category
 group by category;
 
 
 /*Identifies the top 5 highest-grossing products within each price tier (Budget, Mid-Range, Luxury) to pinpoint market leaders across different price points.*/
 
 
 with product_sale as 
 (
 select p.product,
 sum(s.`sales amount`) revenue,
  s.`Unit Price`,
 case 
	when s.`Unit Price` < 500 then 'budget'
    when s.`Unit Price` between 500 and 2000 then 'mid_range'
    when s.`Unit Price` > 2000 then 'luxury'
 end as category
from sales_data s 
join products p on s.productkey = p.productkey
group by product,s.`Unit Price`),ranking as
(
select *,
dense_rank()over(partition by category order by revenue desc) as ranks
from product_sale
)
select * from ranking
where ranks <= 5;


/*Filters transactions that exceed the average sales value to isolate high-impact individual orders for further analysis.*/


select product,
s.`sales amount` 
from sales_data s 
join products p on s.productkey = p.productkey
where `sales amount` >=
(select 
round(avg(`sales amount`))
from sales_data);


/*Provides a detailed list of product sales sorted by individual unit price to analyze the impact of high-cost items on the overall sales mix.*/


select 
p.product,
s.`Unit Price` cost,
s.`sales amount`
from sales_data s 
join products p on s.productkey = p.productkey
order by cost desc;


/*Calculates Month-over-Month (MoM) revenue variance using window functions to track short-term performance shifts and growth trends.*/


with monthly_revenue as 
(select
date_format(OrderDateKey,'%Y-%m') as months ,
sum(`sales amount`) as revenue
from sales_data
where date_format(OrderDateKey,'%Y-%m') in ('2020-04' , '2020-05')
group by months
order by months
)
select *,
lag(revenue)over(order by months) as previous_month ,
revenue - lag(revenue)over(order by months)
from
monthly_revenue;


/*Calculates month-over-month (MoM) percentage growth for the 2020 fiscal year to quantify performance momentum and identify seasonal volatility.*/



with growth_percentage as 
(select
date_format(OrderDateKey,'%Y-%m') as months ,
round(sum(`sales amount`))as revenue
from sales_data
where date_format(OrderDateKey,'%Y-%m') like '2020%'
group by months
order by months
)
select *,
lag(revenue)over(order by months) as previous_month ,
round((revenue - lag(revenue)over(order by months))/lag(revenue)over(order by months) * 100,2) as growth_pct
from
growth_percentage;



/*Performs Year-over-Year (YoY) growth analysis by comparing monthly revenue to the same period in the previous year, accounting for seasonality.*/


with yoy_report as 
(select
date_format(OrderDateKey,'%Y-%m')  year_months ,
round(sum(`sales amount`)) current_year_rev,
year(orderdatekey) years
from sales_data 
join calendar on sales_data.OrderDateKey = calendar.dateKey
group by year_months,years
order by year_months
)
select *,
lag(current_year_rev,12)over(order by year_months) as previous_year_rev,
round((current_year_rev - lag(current_year_rev,12)over(order by year_months))/nullif(lag(current_year_rev,12)over(order by year_months),2)* 100,2) as growth_pct
from
yoy_report
where years in (2018,2019);



/*Generates a comprehensive YoY performance report, including monthly growth percentages and Year-to-Date (YTD) running totals to track cumulative annual progress.*/


with yoy_report as 
(select
date_format(OrderDateKey,'%Y-%m')  year_months ,
round(sum(`sales amount`)) current_year_rev,
year(orderdatekey) years
from sales_data 
join calendar on sales_data.OrderDateKey = calendar.dateKey
group by year_months,years
order by year_months
)
select *,
lag(current_year_rev,12)over(order by year_months) as previous_year_rev,
round((current_year_rev - lag(current_year_rev,12)over(order by year_months))/nullif(lag(current_year_rev,12)over(order by year_months),0)* 100,2) as growth_pct,
sum(current_year_rev)over(partition by years order by  year_months) as ytd_revenue
from
yoy_report
where years in (2018,2019);



/*Aggregates total revenue by customer acquisition status to compare the financial contribution of first-time buyers against repeat customers, 
highlighting the business's reliance on retention.*/




with monthly_customers as 
(
select 
min(s.OrderDateKey) as firstever_date,
s.ResellerKey as unique_resellerkey
from sales_data s
join resellers r on s.ResellerKey = r.resellerKey
group by s.ResellerKey
order by firstever_date
),  category_revenue as
(select s.OrderDateKey,
s.resellerkey,
s.`sales amount`,
case
	when s.orderdatekey = firstever_date then 'new'
    else 'returning'
end as customer_type
from sales_data s
join monthly_customers on s.ResellerKey = unique_resellerkey)
select customer_type,sum(`sales amount`) total_revenue
from category_revenue
group by customer_type;


















 







 
 
 












