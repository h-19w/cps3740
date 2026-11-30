

from dbm import sqlite3
from tkinter import *
from tkinter import ttk
import pymysql
import os
from dotenv import load_dotenv
from pathlib import Path

# Find the .env file in the same folder as this Python script
env_path = Path(__file__).resolve().with_name(".env")

print("Looking for .env:", env_path)
print("Does .env exist?", env_path.exists())

load_dotenv(env_path)

print("Database from .env:", repr(os.getenv("DB_NAME")))
print("Host:", repr(os.getenv("DB_HOST")))
print("User:", repr(os.getenv("DB_USER")))

try:
    conn = pymysql.connect(
        host=os.getenv("DB_HOST"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        database=os.getenv("DB_NAME")
    )

    cur = conn.cursor()

    cur.execute("SELECT DATABASE()")
    print("Python connected to:", cur.fetchone())

    cur.execute("SELECT COUNT(*) FROM students")
    print("Python student count:", cur.fetchone())

    conn.close()

except Exception as e:
    print("ERROR:", e)