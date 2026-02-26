
import pandas as pd
from sqlalchemy import create_engine

conn_string = 'postgresql://postgres:12345@localhost/paintings'
db = create_engine(conn_string)
conn = db.connect()

files = ['artist', 'canvas_size','image_link', 'museum', 'museum_hours', 'product_size','subject', 'work']
for file in files:
    df = pd.read_csv(fr'C:\Users\Mansi Kulkarni\Desktop\Paintings_project\{file}.csv')
    df.to_sql(file, con=conn, if_exists='replace', index=False)
    