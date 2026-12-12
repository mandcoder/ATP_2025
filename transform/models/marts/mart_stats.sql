with statistics as (
    select * from {{ref('fct_stats')}}
),
matches as (
     select * from {{ref('fct_matches')}}
),

players as (
    select * from {{ref('dim_players')}}
),

rounds as (
    select * from {{ref('dim_round')}}
),

tournaments as (
    select * from {{ref('dim_tournament')}}
),

dates as (
    select * from {{ref('dim_date')}}
),

     -- Räknar ut motståndarens id för varje spelare i varje match

opponents as (

    select 
        statistics.match_id,
        statistics.player_id,
        -- Van spelaren är motsåndaren förloraren, annars vinnaren
        case 
            when statistics.is_winner then matches.loser_id
            else matches.winner_id
        end as opponent_id
    from statistics
    left join matches on matches.match_id = statistics.match_id
),

    -- slå ihop datan
final as (

    select -- select satsen bestämmer vilka kolumner som hamnar i den färdig tabellen

    --statistics

    statistics.match_id,
    statistics.player_id, 
    statistics.tournament_id, 
    statistics.date_id, 
    statistics.round_id, 
    statistics.aces, 
    statistics.average_first_serve_speed, 
    statistics.average_second_serve_speed, 
    statistics.break_points_chance, 
    statistics.break_points_saved, 
    statistics.break_points_faced, 
    statistics.break_points_won, 
    statistics.double_faults, 
    statistics.fastest_serve, 
    statistics.first_serves_in,
    statistics.first_serves_total, 
    statistics.first_serves_won,  
    statistics.net_approaches_won,  
    statistics.net_approaches_total,  
    statistics.total_points_won, 
    statistics.unforced_errors, 
    statistics.winners, 
    statistics.second_serves_won,  
    statistics.second_serves_in, 
    statistics.is_winner,

    -- matches

    matches.winner_id,
    matches.loser_id,
    matches.result,
    matches.result_type,

    -- players

    players.player_name,
    players.player_country,

    -- opponent

    opponents.opponent_id,
    opponent_players.player_name        as opponent_name,
    opponent_players.player_country     as opponent_country,



    -- rounds

    -- finns inte något ännu för rounds

    -- tournaments

    tournaments.tournament_name,
    tournaments.country,
    tournaments.surface,
    tournaments.tournament_type,
    tournaments.city,

    -- dates

    dates.full_date

    from statistics

    left join matches               on  matches.match_id            = statistics.match_id                
    left join players               on  players.player_id           = statistics.player_id
    left join rounds                on  rounds.round_id             = statistics.round_id
    left join tournaments           on  tournaments.tournament_id   = statistics.tournament_id
    left join dates                 on  dates.date_id               = statistics.date_id 

    -- kopplar på moståndarens id. 
    left join opponents             on opponents.match_id           = statistics.match_id
                                    and opponents.player_id         = statistics.player_id

    left join players as opponent_players on opponent_players.player_id = opponents.opponent_id


)

select * 
from final
