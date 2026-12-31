with spine as (
    {{ dbt.date_spine(
        datepart="day",
        start_date="cast('" ~ var('date_spine_start') ~ "' as date)",
        end_date="cast('" ~ var('date_spine_end') ~ "' as date)"
    ) }}
)

select
    cast(date_day as date)        as date_day,
    extract(year from date_day)    as year_number,
    extract(quarter from date_day) as quarter_number,
    extract(month from date_day)   as month_number,
    cast({{ dbt.date_trunc('month', 'date_day') }} as date) as month_start,
    {{ day_name('date_day') }}     as day_name
from spine
