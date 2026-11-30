# CS 480 demo UI
---
## Getting started

### 1. Start the MySQL server
Install MySQL server according to the [documentation](https://www.mysql.com/) for your OS and architecture.
Start it up, and configure the root user with a password using `mysql -u root -p`.
In MySQL, configure the database:
```
mysql> CREATE DATABASE sports;
mysql> SOURCE {your path to schema.sql}
mysql> SOURCE {your path to data.sql}
```
Replace the paths with the actual global paths to `schema.sql` and `data.sql`. 
Keep this running.

### 2. Configure Python and Streamlit
Python 3.15.2 was used for this project.
Create a Python virtual environment with `python3 -m venv .venv`, and activate it with `source .venv/bin/activate`.
Install the requirements with `pip install -r requirements.txt`. 
To configure Streamlit's connection to our MySQL database, add a file called `secrets.toml` to `.streamlit`, with this in it:
```
[connections.mysql]
dialect = "mysql"
host = "localhost"
port = 3306
database = "sports"
username = "root"
password = {password}
```
Replace the password with the password you set.

### 3. Run the project
Run the project with `streamlit run main.py`. By default, the UI will be available at `http://localhost:8501`.
