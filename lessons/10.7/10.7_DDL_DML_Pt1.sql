--.read lessons/10.7/10.7_DDL_DML_Pt1.sql

use data_jobs;

drop database if exists TableFlip;

Create database  if not exists TableFlip;

show databases;

--drop database if exists TableFlip;

select *
from information_schema.schemata;

use TableFlip;

create schema if not exists staging;

--drop schema staging;

create table if not exists staging.preferred_roles (
    role_id INTEGER PRIMARY KEY,
    role_name VARCHAR
);

select *
from information_schema.tables   
where table_catalog = 'TableFlip';

--drop table main.preferred_roles;

insert into staging.preferred_roles (role_id, role_name)
VALUES
    (1, 'Data Engineer'),
    (2, 'Senior Data Engineer'),
    (3, 'Software Engineer');

select *
from staging.preferred_roles;

alter table staging.preferred_roles
ADD column preferred_role BOOLEAN;

update staging.preferred_roles
set preferred_role = TRUE
where role_id = 1 or role_id = 2;

update staging.preferred_roles
set preferred_role = FALSE
where role_id = 3;

alter table staging.preferred_roles
rename to priority_roles;


alter table staging.priority_roles
rename column preferred_role to priority_lvl;

alter table staging.priority_roles
alter column priority_lvl type integer;

update staging.priority_roles
set priority_lvl = 3
where role_id = 3;

select *
from staging.priority_roles;

