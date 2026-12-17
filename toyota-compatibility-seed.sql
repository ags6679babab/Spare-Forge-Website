-- Spare Forge Toyota compatibility starter dataset
-- Source basis: Naseeb Trading Co. public Japanese model-code and engine-code tables:
-- https://www.ntcmotors.com/tools.html
-- Engine capacities cross-checked against the engine-code table on that source.
-- These are reference records, not a guarantee that every trim/market variant is identical.
-- Gearbox codes are intentionally left NULL where the source does not specify an exact transmission.
-- Safe to run more than once: duplicate make/model/year/engine combinations are skipped.

with seed(make,model,vehicle_type,year_from,year_to,engine_code,engine_cc,fuel_type,transmission,gearbox_code,drivetrain,notes) as (
 values
 ('Toyota','Aqua','Hatchback',2011,2021,'1NZ-FXE',1496,'Hybrid petrol',null,null,null,'NHP10 family; confirm exact grade and hybrid system before parts ordering.'),
 ('Toyota','Aqua','Hatchback',2021,null,'M15A-FXE',1490,'Hybrid petrol',null,null,null,'MXPK10/MXPK11/MXPK15/MXPK16 family; confirm exact grade.'),
 ('Toyota','Prius','Hatchback',2003,2011,'1NZ-FXE',1496,'Hybrid petrol',null,null,null,'NHW20 family.'),
 ('Toyota','Prius','Hatchback',2009,2015,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZVW30 family.'),
 ('Toyota','Prius','Hatchback',2015,2022,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZVW50/ZVW51/ZVW55 family.'),
 ('Toyota','Prius','Hatchback',2023,null,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZVW60/ZVW65 family.'),
 ('Toyota','Prius','Hatchback',2023,null,'M20A-FXS',1986,'Hybrid petrol',null,null,null,'MXWH60/MXWH61 family; confirm exact variant.'),
 ('Toyota','Prius Plug-in Hybrid','Hatchback',2012,2015,'2ZR-FXE',1797,'Plug-in hybrid petrol',null,null,null,'ZVW35 family.'),
 ('Toyota','Prius Alpha','Wagon',2011,2021,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZVW40/ZVW41 family.'),
 ('Toyota','Vitz','Hatchback',2010,2020,'1NR-FE',1329,'Petrol',null,null,null,'NSP130/NSP135 family.'),
 ('Toyota','Vitz','Hatchback',2010,2020,'1KR-FE',996,'Petrol',null,null,null,'KSP130 family.'),
 ('Toyota','Vitz','Hatchback',2010,2020,'1NZ-FE',1496,'Petrol',null,null,null,'NCP131 family.'),
 ('Toyota','Vitz Hybrid','Hatchback',2017,2020,'1NZ-FXE',1496,'Hybrid petrol',null,null,null,'NHP130 family.'),
 ('Toyota','Yaris','Hatchback',2020,null,'M15A-FKS',1490,'Petrol',null,null,null,'MXPA10/MXPA15 family.'),
 ('Toyota','Yaris Hybrid','Hatchback',2020,null,'M15A-FXE',1490,'Hybrid petrol',null,null,null,'MXPH10/MXPH15 family.'),
 ('Toyota','Yaris','Hatchback',2020,null,'1KR-FE',996,'Petrol',null,null,null,'KSP210 family.'),
 ('Toyota','Corolla Axio','Sedan',2012,null,'1NZ-FE',1496,'Petrol',null,null,null,'NZE161/NZE164 family.'),
 ('Toyota','Corolla Fielder','Wagon',2012,null,'1NZ-FE',1496,'Petrol',null,null,null,'NZE161G/NZE164G family.'),
 ('Toyota','Corolla Axio Hybrid','Sedan',2013,null,'1NZ-FXE',1496,'Hybrid petrol',null,null,null,'NKE165 family.'),
 ('Toyota','Corolla Fielder Hybrid','Wagon',2013,null,'1NZ-FXE',1496,'Hybrid petrol',null,null,null,'NKE165G family.'),
 ('Toyota','Corolla Fielder','Wagon',2012,null,'2ZR-FAE',1797,'Petrol',null,null,null,'ZRE162/ZRE162G family.'),
 ('Toyota','Corolla Axio','Sedan',2006,2012,'1NZ-FE',1496,'Petrol',null,null,null,'NZE141/NZE144 family.'),
 ('Toyota','Corolla Fielder','Wagon',2006,2012,'1NZ-FE',1496,'Petrol',null,null,null,'NZE141G/NZE144G family.'),
 ('Toyota','Corolla Axio','Sedan',2006,2012,'2ZR-FE',1797,'Petrol',null,null,null,'ZRE142/ZRE144 family.'),
 ('Toyota','Corolla Fielder','Wagon',2006,2012,'2ZR-FE',1797,'Petrol',null,null,null,'ZRE142G/ZRE144G family.'),
 ('Toyota','Corolla','Sedan',2000,2006,'1NZ-FE',1496,'Petrol',null,null,null,'NZE121/NZE124 family; some related RunX/Allex applications differ by grade.'),
 ('Toyota','Corolla','Sedan',2000,2006,'1ZZ-FE',1794,'Petrol',null,null,null,'ZZE122/ZZE124 family.'),
 ('Toyota','Corolla Runx / Allex','Hatchback',2001,2006,'2ZZ-GE',1796,'Petrol',null,null,null,'ZZE123 family.'),
 ('Toyota','Corolla Hybrid','Sedan',2019,null,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZWE211/ZWE214/ZWE219 family.'),
 ('Toyota','Corolla Touring Hybrid','Wagon',2019,null,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZWE211W/ZWE214W/ZWE219W family.'),
 ('Toyota','Probox / Succeed','Van',2014,null,'1NZ-FE',1496,'Petrol',null,null,null,'NCP160/NCP165 family.'),
 ('Toyota','Probox / Succeed','Van',2014,null,'1NR-FE',1329,'Petrol',null,null,null,'NSP160 family.'),
 ('Toyota','Probox Hybrid','Van',2018,null,'1NZ-FXE',1496,'Hybrid petrol',null,null,null,'NHP160 family.'),
 ('Toyota','Probox / Succeed','Van',2002,2014,'1NZ-FE',1496,'Petrol',null,null,null,'NCP51/NCP55 family.'),
 ('Toyota','HiAce','Van',2004,null,'1TR-FE',1998,'Petrol',null,null,null,'TRH200 family.'),
 ('Toyota','HiAce','Van',2004,null,'2TR-FE',2693,'Petrol',null,null,null,'TRH211/TRH214/TRH219/TRH221/TRH224/TRH226 family.'),
 ('Toyota','HiAce','Van',2004,2017,'2KD-FTV',2494,'Diesel',null,null,null,'KDH200/KDH205 family.'),
 ('Toyota','HiAce','Van',2004,2017,'1KD-FTV',2982,'Diesel',null,null,null,'KDH201/KDH206/KDH211/KDH221/KDH223 family.'),
 ('Toyota','HiAce','Van',2017,null,'1GD-FTV',2755,'Diesel',null,null,null,'GDH201/GDH206/GDH211/GDH221/GDH226 family.'),
 ('Toyota','Noah / Voxy','MPV',2007,2014,'3ZR-FAE',1986,'Petrol',null,null,null,'ZRR70/ZRR75 family.'),
 ('Toyota','Noah / Voxy / Esquire','MPV',2014,2021,'3ZR-FAE',1986,'Petrol',null,null,null,'ZRR80/ZRR85 family.'),
 ('Toyota','Noah / Voxy / Esquire Hybrid','MPV',2014,2021,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZWR80 family.'),
 ('Toyota','Noah / Voxy','MPV',2022,null,'M20A-FKS',1986,'Petrol',null,null,null,'MZRA90/MZRA95 family.'),
 ('Toyota','Noah / Voxy Hybrid','MPV',2022,null,'2ZR-FXE',1797,'Hybrid petrol',null,null,null,'ZWR90/ZWR95 family.'),
 ('Toyota','Alphard / Vellfire','MPV',2008,2015,'2AZ-FE',2362,'Petrol',null,null,null,'ANH20/ANH25 family.'),
 ('Toyota','Alphard / Vellfire','MPV',2008,2015,'2GR-FE',3456,'Petrol',null,null,null,'GGH20/GGH25 family.'),
 ('Toyota','Alphard / Vellfire','MPV',2015,2023,'2AR-FE',2494,'Petrol',null,null,null,'AGH30/AGH35 family.'),
 ('Toyota','Alphard / Vellfire','MPV',2015,2023,'2GR-FE',3456,'Petrol',null,null,null,'GGH30/GGH35 family.'),
 ('Toyota','Alphard / Vellfire Hybrid','MPV',2015,2023,'2AR-FXE',2494,'Hybrid petrol',null,null,null,'AYH30 family.'),
 ('Toyota','Sienta','MPV',2003,2015,'1NZ-FE',1496,'Petrol',null,null,null,'NCP81/NCP85 family.'),
 ('Toyota','Sienta','MPV',2015,2022,'2NR-FKE',1496,'Petrol',null,null,null,'NSP170/NSP172 family.'),
 ('Toyota','Sienta','MPV',2015,2022,'1NZ-FE',1496,'Petrol',null,null,null,'NCP175 family.'),
 ('Toyota','Sienta Hybrid','MPV',2015,2022,'1NZ-FXE',1496,'Hybrid petrol',null,null,null,'NHP170 family.'),
 ('Toyota','Allion / Premio','Sedan',2007,2021,'1NZ-FE',1496,'Petrol',null,null,null,'NZT260 family.'),
 ('Toyota','Allion / Premio','Sedan',2007,2021,'2ZR-FE',1797,'Petrol',null,null,null,'ZRT260/ZRT265 family.'),
 ('Toyota','Allion / Premio','Sedan',2007,2021,'3ZR-FAE',1986,'Petrol',null,null,null,'ZRT261 family.'),
 ('Toyota','Allion / Premio','Sedan',2001,2007,'1NZ-FE',1496,'Petrol',null,null,null,'NZT240 family.'),
 ('Toyota','Allion / Premio','Sedan',2001,2007,'1ZZ-FE',1794,'Petrol',null,null,null,'ZZT240 family.'),
 ('Toyota','Allion / Premio','Sedan',2001,2007,'1AZ-FSE',1998,'Petrol',null,null,null,'AZT240 family.'),
 ('Toyota','Harrier','SUV',2013,2020,'3ZR-FAE',1986,'Petrol',null,null,null,'ZSU60/ZSU65 family.'),
 ('Toyota','Harrier Hybrid','SUV',2014,2020,'2AR-FXE',2494,'Hybrid petrol',null,null,null,'AVU65 family.'),
 ('Toyota','RAV4','SUV',2005,2016,'2AZ-FE',2362,'Petrol',null,null,null,'ACA31/ACA36 family.'),
 ('Toyota','Land Cruiser Prado','SUV',2009,2024,'2TR-FE',2693,'Petrol',null,null,null,'TRJ150 family.'),
 ('Toyota','Land Cruiser Prado','SUV',2015,2024,'1GD-FTV',2755,'Diesel',null,null,null,'GDJ150/GDJ151 family.'),
 ('Toyota','Land Cruiser 200','SUV',2007,2021,'1UR-FE',4608,'Petrol',null,null,null,'URJ202 family.'),
 ('Toyota','Hilux','Pickup',2017,null,'2GD-FTV',2393,'Diesel',null,null,null,'GUN125 family; confirm exact trim and drivetrain.')
)
insert into public.vehicle_compatibility
(make,model,vehicle_type,year_from,year_to,engine_code,engine_cc,fuel_type,transmission,gearbox_code,drivetrain,notes,active)
select s.make,s.model,s.vehicle_type,s.year_from,s.year_to,s.engine_code,s.engine_cc,s.fuel_type,s.transmission,s.gearbox_code,s.drivetrain,s.notes,true
from seed s
where not exists (
 select 1 from public.vehicle_compatibility v
 where lower(v.make)=lower(s.make)
 and lower(v.model)=lower(s.model)
 and v.year_from is not distinct from s.year_from
 and v.year_to is not distinct from s.year_to
 and lower(coalesce(v.engine_code,''))=lower(coalesce(s.engine_code,''))
);
