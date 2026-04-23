
--Looking at total Cases vs Total Deaths
--Shows likelihood of dying for contracting covid
SELECT Location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 AS DeathPercentage FROM
CovidDeaths$
--WHERE Location like 'Romania'


--Looking at Total Cases vs Population
--Shows % of population that got covid
SELECT Location,date,total_cases,population,(total_cases/population)*100 AS DeathPercentage FROM
CovidDeaths$
--WHERE Location like 'Romania'


--Countries with highest Infection Rate ranked
SELECT Location,latest_total_cases,DENSE_RANK() OVER(ORDER BY latest_total_cases DESC) ranking FROM
(SELECT Location,MAX(total_cases) latest_total_cases FROM CovidDeaths$
GROUP BY Location)t
ORDER BY ranking 

--Countries with highest Infection Rate compared to population
SELECT Location,MAX(total_cases) AS infected_total,population,MAX((total_cases/population))*100 AS PercentPopulationInfected FROM
CovidDeaths$
GROUP BY Location,population
ORDER BY infected_total DESC


--Showing Countries with highest Death Count per location
SELECT Location,Max(CAST(total_deaths AS INT)) AS deaths FROM CovidDeaths$
WHERE continent is not null
GROUP BY Location
ORDER BY deaths DESC


--Same thing per continent
SELECT continent,Max(CAST(total_deaths AS INT)) AS deaths FROM CovidDeaths$
WHERE continent is not null
GROUP BY continent
ORDER BY deaths DESC


-- GLOBAL NUMBERS

SELECT 
    SUM(CAST(total_deaths AS INT)) * 100.0 / SUM(CAST(total_cases AS INT)) AS DeathPercentage
FROM
(
    SELECT location,
           MAX(total_cases) AS total_cases,
           MAX(total_deaths) AS total_deaths
    FROM CovidDeaths$
    WHERE continent IS NULL
    GROUP BY location
) t;

--Looking at total population vs vaccinations



--USE CTE
WITH  PopVsVac AS (

SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,SUM((CAST(ROUND(vac.new_vaccinations,2) AS INT))) OVER
(PARTITION BY dea.Location ORDER BY dea.location,dea.date) AS RollingPeopleVaccinated
FROM CovidDeaths$ dea
JOIN CovidVaccinations vac
ON dea.location = vac.location
and dea.date = vac.date
WHERE dea.continent is not null
)
SELECT *,(RollingPeopleVaccinated/population)*100 PercentOfPeopleVaccinated FROM PopVsVac


--Views for data visualisation

CREATE VIEW NumberOfDeathsPerContinent AS (
    SELECT continent,Max(CAST(total_deaths AS INT)) AS deaths FROM CovidDeaths$
WHERE continent is not null
GROUP BY continent
);

CREATE VIEW PercentOfPeopleVaccinated AS
WITH PopVsVac AS (
    SELECT 
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CAST(vac.new_vaccinations AS BIGINT)) OVER (
            PARTITION BY dea.location 
            ORDER BY dea.location, dea.date
        ) AS RollingPeopleVaccinated
    FROM CovidDeaths$ dea
    JOIN CovidVaccinations vac
        ON dea.location = vac.location
       AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT *,
       (RollingPeopleVaccinated * 100.0 / population) AS PercentOfPeopleVaccinated
FROM PopVsVac;




CREATE VIEW CountriesWithHighestInfectionRateComparedToPopulation AS
SELECT Location,MAX(total_cases) AS infected_total,population,MAX((total_cases/population))*100 AS PercentPopulationInfected FROM
CovidDeaths$
GROUP BY Location,population

CREATE VIEW GlobalVaccinationProgress AS
WITH VaccinationProgress AS (
    SELECT 
        dea.continent,
        dea.location,
        dea.population,
        SUM(CAST(vac.new_vaccinations AS BIGINT)) OVER (
            PARTITION BY dea.location 
            ORDER BY dea.location, dea.date
        ) AS TotalVaccinated
    FROM CovidDeaths$ dea
    JOIN CovidVaccinations vac
        ON dea.location = vac.location
       AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT 
    continent,
    location,
    population,
    TotalVaccinated,
    (TotalVaccinated * 100.0 / population) AS PercentVaccinated
FROM VaccinationProgress;

