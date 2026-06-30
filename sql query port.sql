
--select data we are going to do
select location,date,total_cases,new_cases,total_deaths,population 
from CovidDeaths$
order by location,date

-- total cases VS deaths in Egypt

select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as death_perc
from CovidDeaths$
where location ='Egypt'
order by location,date

-- total cases VS population in Egypt
select location,date,total_cases,population,(total_cases/population)*100 as cases_perc
from CovidDeaths$
where location ='Egypt'
order by date

-- showing countries with the highest infection rete
select location  ,max(total_cases)as highest_num_of_cases,population,max((total_cases/population)*100)as highest_country_infection
from CovidDeaths$
group by location,population
order by highest_country_infection desc

-- countries with the highest deaths count 
select location,max(cast(total_deaths as int))as total_dea
from CovidDeaths$
where continent is not null
group by location 
order by total_dea desc

-- continet with the highest deaths count
select continent,max(cast(total_deaths as int))as total_death
from CovidDeaths$
where continent is not null
group by continent
order by total_death desc


--some global numbers
select date ,sum(new_cases)as tot_cases,sum(cast(new_deaths as int))as tot_deaths,
 sum(cast(new_deaths as int))/sum(new_cases)*100as perc_of_deaths
from CovidDeaths$
where continent is not null
group by date 
order by date

-- the whole number 
select  sum(new_cases)as tot_cases,sum(cast(new_deaths as int))as tot_deaths,
 sum(cast(new_deaths as int))/sum(new_cases)*100as perc_of_deaths
from CovidDeaths$
where continent is not null

----------------
select *
from CovidVaccinations$

--total vaccination VS population
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
 sum(cast(vac.new_vaccinations as int))over (partition by dea.location order by dea.location,dea.date)as total_
from CovidDeaths$ dea
join CovidVaccinations$ vac
on dea.location=vac.location 
and dea.date=vac.date
where dea.continent is not null
order by dea.location ,dea.date



-----
with popVSvac (continent,location,date,population,new_vaccination,total_)
as 
(
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
 sum(cast(vac.new_vaccinations as int))over (partition by dea.location order by dea.location,dea.date)as total_
from CovidDeaths$ dea
join CovidVaccinations$ vac
on dea.location=vac.location 
and dea.date=vac.date
where dea.continent is not null
)
select *, (total_/population)*100 as vac_perc
from popVSvac
order by vac_perc desc




-- temp table


create table #perc_pop_vaccinated
(
 continent nvarchar(255),
 location nvarchar(255),
 date datetime,
 population numeric,
 new_vaccination numeric,
 total_ numeric
)
 insert into #perc_pop_vaccinated
 select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
 sum(cast(vac.new_vaccinations as int))over (partition by dea.location order by dea.location,dea.date)as total_
from CovidDeaths$ dea
join CovidVaccinations$ vac
on dea.location=vac.location 
and dea.date=vac.date
where dea.continent is not null

select * 
from #perc_pop_vaccinated




--view

create view  percent_population_vaccinateds
as 
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
 sum(cast(vac.new_vaccinations as int))over (partition by dea.location order by dea.location,dea.date)as total_
from CovidDeaths$ dea
join CovidVaccinations$ vac
on dea.location=vac.location 
and dea.date=vac.date
where dea.continent is not null

select *
from percent_population_vaccinateds
