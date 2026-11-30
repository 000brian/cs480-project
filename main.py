import streamlit as st
from sqlalchemy import text

conn = st.connection('mysql', type='sql')

st.write("## 1. List the Franchise page")
df1 = conn.query("SELECT * FROM Franchise")
st.dataframe(df1)

st.write("## 2. Search for teams")
name_input = st.text_input("Search for a team by name.")
df2 = conn.query(
    "SELECT * FROM Team WHERE name LIKE :name;",
    params={"name": f"%{name_input}%"},
)
st.dataframe(df2)

st.write("## 3. Teams with player counts above 20, ordered by player count")
df2 = conn.query("""SELECT t.name AS team, COUNT(p.player_id) as playerCount
FROM Team t
JOIN Player p
    ON p.team_id = t.team_id
GROUP BY t.team_id
HAVING COUNT(p.player_id) > 20
ORDER BY playerCount;""")
st.dataframe(df2)

st.write("## 4. Insert a player")

player_id_input = st.number_input("Player ID")
name_input = st.text_input("Name")
number_input = st.number_input("Number")
position_input = st.text_input("Position")
team_id_input = st.number_input("Team ID")

if st.button("Add the player!"):
    with conn.session as session:
        session.execute(
            text(
                "INSERT INTO Player VALUES (:player_id, :name, :number, :position, :team_id);"),
                {"player_id": player_id_input,
                "name": name_input,
                "number": number_input,
                "position": position_input,
                "team_id": team_id_input,
                }
        )
        session.commit()

st.write("## 5. Search for player")
name_input_2 = st.text_input("Search for a player by name.")
df5 = conn.query(
    "SELECT * FROM Player WHERE name LIKE :name;",
    params={"name": f"%{name_input_2}%"},
)
st.dataframe(df5)
