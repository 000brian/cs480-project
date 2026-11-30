import streamlit as st

conn = st.connection('mysql', type='sql')

st.write("## 1. List the Franchise page")
df1 = conn.query("SELECT * FROM Franchise")
st.dataframe(df1)

st.write("## 2. Search for teams")
name_input = st.text_input("Search for a team by name.")
df2 = conn.query(
    "SELECT * FROM Team WHERE name LIKE :name;",
    ttl=3600,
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
