-- 1
SELECT c.name AS coach, t.name AS team, s.name AS sport, ci.name AS city
FROM Coach c
JOIN Team t 
    ON t.team_id = c.team_id
JOIN Sport s 
    ON s.sport_id = t.sport_id
JOIN Franchise f 
    ON f.franchise_id = t.franchise_id
JOIN City ci 
    ON ci.city_id = f.city_id
WHERE ci.name = 'Chicago';

-- 2
SELECT t.name AS team, s.name AS sport, s.roster_size, ci.name AS city
FROM Team t
JOIN Sport s 
    ON s.sport_id = t.sport_id
JOIN Franchise f 
    ON f.franchise_id = t.franchise_id
JOIN City ci 
    ON ci.city_id = f.city_id;

-- 3
SELECT t.name AS team, COUNT(p.player_id) as playerCount
FROM Team t
JOIN Player p
    ON p.team_id = t.team_id
GROUP BY t.team_id
HAVING COUNT(p.player_id) > 20
ORDER BY playerCount;

-- 4
SELECT t.team_id, t.name AS team, COUNT(tg.game_id) AS games_played
FROM Team t
JOIN Team_Game tg 
    ON tg.team_id = t.team_id
GROUP BY t.team_id, t.name
HAVING COUNT(tg.game_id) >= 2
ORDER BY t.team_id;

-- 5
WITH team_record AS (
    SELECT t.team_id, t.name AS team,
           COUNT(*) AS completed_games,
           SUM(CASE WHEN g.winner = t.name THEN 1 ELSE 0 END) AS wins
    FROM Team t
    JOIN Team_Game tg ON tg.team_id = t.team_id
    JOIN Game g ON g.game_id = tg.game_id
    WHERE t.team_id = 1 AND g.status = 'completed'
    GROUP BY t.team_id, t.name
)
SELECT team, completed_games, wins,
       ROUND(100.0 * wins / NULLIF(completed_games, 0), 2) AS win_rate_pct
FROM team_record;

-- 6
SELECT g.game_id, g.start_time, g.status, v.venue_name
FROM Game g
JOIN Venue v ON v.venue_id = g.venue_id
WHERE g.game_id IN (
    SELECT tg.game_id
    FROM Team_Game tg
    WHERE tg.team_id IN (1, 4)
    GROUP BY tg.game_id
    HAVING COUNT(DISTINCT tg.team_id) = 2
)
ORDER BY g.start_time;

-- 7
WITH win_counts AS (
    SELECT t.team_id, t.name AS team,
           s.sport_id, s.name AS sport,
           SUM(CASE WHEN g.status = 'completed' AND g.winner = t.name
                    THEN 1 ELSE 0 END) AS wins
    FROM Team t
    JOIN Sport s ON s.sport_id = t.sport_id
    LEFT JOIN Team_Game tg ON tg.team_id = t.team_id
    LEFT JOIN Game g ON g.game_id = tg.game_id
    GROUP BY t.team_id, t.name, s.sport_id, s.name
)
SELECT team, sport, wins,
       DENSE_RANK() OVER (PARTITION BY sport_id ORDER BY wins DESC) AS win_rank
FROM win_counts
ORDER BY sport, win_rank, team;

-- 8
WITH numbered_players AS (
    SELECT p.team_id, t.name AS team, p.name AS player,
           p.number AS jersey_number,
           ROW_NUMBER() OVER (
               PARTITION BY p.team_id
               ORDER BY p.number, p.player_id
           ) AS jersey_rank
    FROM Player p
    JOIN Team t ON t.team_id = p.team_id
)
SELECT team, player, jersey_number, jersey_rank
FROM numbered_players
WHERE jersey_rank <= 3
ORDER BY team_id, jersey_rank;

-- 9
SELECT v.venue_id, v.venue_name, v.location,
       COUNT(g.game_id) AS cancelled_games
FROM Venue v
LEFT JOIN Game g
    ON g.venue_id = v.venue_id AND g.status = 'cancelled'
GROUP BY v.venue_id, v.venue_name, v.location
ORDER BY v.venue_id;

-- 10
START TRANSACTION;
SELECT player_id, name, team_id FROM Player WHERE player_id = 101;
UPDATE Player SET team_id = 4 WHERE player_id = 101;
SELECT player_id, name, team_id FROM Player WHERE player_id = 101;
ROLLBACK;
SELECT player_id, name, team_id FROM Player WHERE player_id = 101;

-- 11
CREATE OR REPLACE VIEW MatchupSchedule AS
SELECT g.game_id, g.start_time, g.end_time,
       home_t.name AS home_team, away_t.name AS away_team,
       htg.score AS home_score, atg.score AS away_score,
       v.venue_name, v.location AS city, g.status
FROM Game g
JOIN Team_Game htg ON htg.game_id = g.game_id AND htg.home_away = TRUE
JOIN Team home_t ON home_t.team_id = htg.team_id
JOIN Team_Game atg ON atg.game_id = g.game_id AND atg.home_away = FALSE
JOIN Team away_t ON away_t.team_id = atg.team_id
JOIN Venue v ON v.venue_id = g.venue_id;

SELECT game_id, start_time, home_team, away_team,
       venue_name, city, status, home_score, away_score
FROM MatchupSchedule
WHERE (home_team = 'NY Blaze Hoops' AND away_team = 'LA Comets Hoops')
   OR (home_team = 'LA Comets Hoops' AND away_team = 'NY Blaze Hoops')
ORDER BY start_time;

-- 12
START TRANSACTION;
UPDATE Game
SET status = 'completed', winner = 'PHI Thunder Hoops'
WHERE game_id = 2016 AND status = 'scheduled';
UPDATE Team_Game
SET score = CASE
                WHEN team_id = 16 THEN 105
                WHEN team_id = 13 THEN 97
            END
WHERE game_id = 2016 AND team_id IN (16, 13);