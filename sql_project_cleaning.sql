create database dbproject;
use dbproject;

SELECT * FROM layoffs;
-- duplicate the table
create table layoffs_stage
like layoffs;

insert layoffs_stage
SELECT * FROM layoffs;

SELECT * FROM layoffs_stage;


-- finding dulp row
use dbproject;
select *,
row_number() over(partition by company,location,industry,total_laid_off,percentage_laid_off,'date',stage,country,funds_raised_millions) as row_num
from layoffs_stage;

-- cte
use dbproject;
with duplicate_cte as(
select *,
row_number() over(partition by company,location,industry,total_laid_off,percentage_laid_off,date,stage,country,funds_raised_millions) as row_num
from layoffs_stage
)
select * from duplicate_cte
where row_num >1;

SELECT * FROM layoffs_stage
where company='Ola';

-- create new table for cleaned data
CREATE TABLE `layoffs_stage2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from layoffs_stage2;

insert into layoffs_stage2
select *,
row_number() over(partition by company,location,industry,total_laid_off,percentage_laid_off,date,stage,country,funds_raised_millions) as row_num
from layoffs_stage;

select * from layoffs_stage2
where row_num >1;

-- delete dupl
delete 
from layoffs_stage2
where row_num >1;

select * from layoffs_stage2;
-- check for space
select company,trim(company)
from layoffs_stage2;
-- delete whitespace
update layoffs_stage2
set company=trim(company);

select distinct(industry)
from layoffs_stage2 order by 1;

select industry from layoffs_stage2 
where industry like 'crypto%';

update layoffs_stage2
set industry='Crypto'
where industry like 'Crypto%';

select distinct(country)
from layoffs_stage2 order by 1;

update layoffs_stage2
set country='United States'
where country like 'United States%';

select date ,str_to_date(date,'%m/%d/%Y') 
from layoffs_stage2;

update layoffs_stage2
set date=str_to_date(date,'%m/%d/%Y');

 -- type change
ALTER TABLE layoffs_stage2
MODIFY COLUMN date DATE;

select * from layoffs_stage2
where industry is null
or industry='';

 -- convert into null bcuz '' have issue
update layoffs_stage2
set industry = null
where industry='';

select * from layoffs_stage2
where company='Airbnb';

 select * from layoffs_stage2 l1
 join layoffs_stage2 l2
 on l1.company=l2.company
 where (l1.industry is null or l1.industry='') 
 and l2.industry is not null;

-- update null with coresponding industry 
 update layoffs_stage2 l1
 join layoffs_stage2 l2
	on l1.company=l2.company
 set l1.industry=l2.industry
where l1.industry is null  
 and l2.industry is not null;
 
 -- find and del whivh have both ttl and per laid_off null
select * from layoffs_stage2
where total_laid_off is null
 and percentage_laid_off is null;
 
delete from layoffs_stage2
where total_laid_off is null
 and percentage_laid_off is null;
 
 -- remove row_num col
alter table layoffs_stage2
drop column row_num;

select max(total_laid_off),max(percentage_laid_off)
from layoffs_stage2;

 select total_laid_off,percentage_laid_off
from layoffs_stage2
order by percentage_laid_off desc;

 select total_laid_off,company
from layoffs_stage2
order by total_laid_off desc;

select company, YEAR(date) ,sum(total_laid_off)
from layoffs_stage2
group by company,YEAR(date)
order by 3 desc;

with company_yr as(
select company, YEAR(date) as years ,sum(total_laid_off) as total_laid_off
from layoffs_stage2
group by company,YEAR(date)
), 
company_yr_rank as(
select * ,dense_rank() over(partition by years order by total_laid_off desc) as ranking
from company_yr
where years is not null
)
select * from company_yr_rank;


