CREATE TABLE City(
    city_id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE Sport (
    sport_id INT PRIMARY KEY,
    name VARCHAR(20),
    roster_size INT NOT NULL,
    CHECK (roster_size > 0)
);

CREATE TABLE Franchise(
    franchise_id INT PRIMARY KEY,
    fran_name VARCHAR(20),
    city_id INT NOT NULL UNIQUE,
    FOREIGN KEY (city_id) REFERENCES City(city_id)
        ON DELETE RESTRICT
);

CREATE TABLE Team (
    team_id INT PRIMARY KEY,
    name VARCHAR(20),
    franchise_id INT NOT NULL,
    sport_id INT NOT NULL,
    UNIQUE (franchise_id, sport_id),
    FOREIGN KEY (franchise_id) REFERENCES Franchise(franchise_id)
        ON DELETE RESTRICT,
    FOREIGN KEY (sport_id) REFERENCES Sport(sport_id)
        ON DELETE RESTRICT
);

CREATE TABLE Player(
    player_id INT PRIMARY KEY,
    name VARCHAR(60),
    number INT NOT NULL,
    position VARCHAR(20),
    team_id INT NOT NULL,
    FOREIGN KEY (team_id) REFERENCES Team(team_id)
        ON DELETE RESTRICT
);

CREATE TABLE Coach(
    coach_id INT PRIMARY KEY,
    name VARCHAR(20),
    team_id INT UNIQUE NOT NULL,
    FOREIGN KEY (team_id) REFERENCES Team(team_id)
        ON DELETE RESTRICT
);

CREATE TABLE Venue(
    venue_id INT PRIMARY KEY,
    venue_name VARCHAR(20),
    location VARCHAR(20),
    seating_cap INT,
    team_id INT NOT NULL UNIQUE,
    FOREIGN KEY (team_id) REFERENCES Team(team_id)
        ON DELETE RESTRICT,
    CHECK (seating_cap >= 0)
);

CREATE TABLE Game(
    game_id INT PRIMARY KEY, 
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    venue_id INT NOT NULL,
    winner VARCHAR(20),
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id)
        ON DELETE RESTRICT,
    CHECK (end_time > start_time),
    CHECK (status IN ('scheduled', 'completed', 'cancelled'))
);

CREATE TABLE Team_Game(
    game_id INT,
    team_id INT,
    score INT,
    home_away BOOL NOT NULL,
    PRIMARY KEY (game_id, team_id),
    FOREIGN KEY (team_id) REFERENCES Team(team_id)
        ON DELETE RESTRICT,
    FOREIGN KEY (game_id) REFERENCES Game(game_id)
        ON DELETE RESTRICT,
    UNIQUE (game_id, home_away),
    CHECK (score >= 0)
);

CREATE TABLE Venue_Amenity(
    venue_id INT NOT NULL,
    amenity VARCHAR(20) NOT NULL,
    PRIMARY KEY (venue_id, amenity),
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id)
        ON DELETE RESTRICT
);