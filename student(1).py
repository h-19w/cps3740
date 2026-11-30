from dbm import sqlite3
from tkinter import *
from tkinter import ttk
import pymysql
import os
from dotenv import load_dotenv

load_dotenv()

conn = pymysql.connect(
    host=os.getenv("DB_HOST"),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    database=os.getenv("DB_NAME")
)

class Student:
    def __init__(self, root):
        self.root = root
        self.root.geometry('1250x600+100+100')
        self.root.title('Welcome to my first application')
        self.root.configure(background="silver")
        self.root.resizable(False, False)

        title = Label(
            self.root,
            text='[Student Information]',
            bg="silver",
            font=('monospace', 14),
            fg='black'
        )
        title.pack(fill=X)

        self.id_var=StringVar()
        self.stid_var=StringVar()
        self.stname_var=StringVar()
        self.gender_var=StringVar()
        self.email_var=StringVar()
        self.del_var=StringVar()

        Manage_Frame= Frame(self.root, bg='white')
        Manage_Frame.place(x=1035, y=39, width=220, height=350)
        lbl_ID=Label(Manage_Frame, text='ID', bg='white')
        lbl_ID.pack()
        ID_Entry=Entry(Manage_Frame, bg='white', justify='center', bd='2', textvariable=self.id_var)
        ID_Entry.pack()

        lbl_Name=Label(Manage_Frame, bg='white', text='Student Name')
        lbl_Name.pack()
        Name_Entry=Entry(Manage_Frame, justify='center', bd='2', textvariable=self.stname_var)
        Name_Entry.pack()

        lbl_StID=Label(Manage_Frame, bg='white', text='Student_ID')
        lbl_StID.pack()
        StID_Entry=Entry(Manage_Frame, bg='white', bd='2', textvariable=self.stid_var)
        StID_Entry.pack()

        lbl_Gender=Label(Manage_Frame, bg='white', text='Gender')
        lbl_Gender.pack()
        Combo_Gender=ttk.Combobox(Manage_Frame, textvariable=self.gender_var)
        Combo_Gender['value']=('Male', "Female")
        Combo_Gender.pack()

        lbl_Email=Label(Manage_Frame, bg='white', text='Email')
        lbl_Email.pack()
        Email_Entry=Entry(Manage_Frame, bg='white', bd='2', justify='center', textvariable=self.email_var)
        Email_Entry.pack()

        lbl_delete=Label(Manage_Frame, bg='white', text='Delete Student Data', fg='red')
        lbl_delete.pack()
        delete_Entry=Entry(Manage_Frame, bd='2', justify='center', textvariable=self.del_var)
        delete_Entry.pack()

        #---------Button frame-------------
        btn_Frame=Frame(self.root, bg='white')
        btn_Frame.place(x=1035, y=380, width=220, height=350)
        title=Label(btn_Frame, text='Controls', font=('Deco', 14), bg='red', fg='black')
        title.pack()

        add_btn=Button(btn_Frame, text='Add Record', bg='Orange')
        add_btn.place(x=33, y=30, width=150, height=33)

        del_btn=Button(btn_Frame, text='Delete Record', bg='yellow')
        del_btn.place(x=33, y=65, width=150, height=33)

        update_btn=Button(btn_Frame, text='Update Record', bg='white')
        update_btn.place(x=33, y=100, width=150, height=33)

        Clear_btn=Button(btn_Frame, text='Clear Record', bg='black', fg='purple')
        Clear_btn.place(x=33, y=135, width=150, height=33)

        Exit_btn=Button(btn_Frame, text='Exit', bg='green', command=root.quit)
        Exit_btn.place(x=33, y=170, width=150, height=33)

        #------------
        search_Frame=Frame(self.root, bg="light pink")
        search_Frame.place(x=1, y=40, width=1034, height=50)

        lbl_search=Label(search_Frame, text='Search', bg='white', width=8)
        lbl_search.place(x=1, y=12)

        combo_search=ttk.Combobox(search_Frame, justify='right')
        combo_search['value']=['id', 'stid', 'stname', 'email', 'phone']
        combo_search.place(x=95, y=12, width=100, height=25)

        search_Entry=Entry(search_Frame, justify='center', bg="white")
        search_Entry.place(x=210, y=12, width=180, height=25)

        # search_btn = Button(search_Frame, text='Search', bg='red', fg='black')
        search_btn = Button(search_Frame,text='Search',bg='red',fg='black', activebackground='red',activeforeground='black')
        search_btn.place(x=405, y=12, width=80, height=25)

        #--------------display records
        Details_Frame=Frame(self.root, bg="light grey")
        Details_Frame.place(x=1, y=82, width=1048, height=600)
        Scroll_X=Scrollbar(Details_Frame, orient=HORIZONTAL)
        Scroll_Y=Scrollbar(Details_Frame, orient=VERTICAL)

        self.Student_table=ttk.Treeview(Details_Frame, 
        columns=('ID', 'Student Name', 'Student ID', 'Gender', 'Email', 'Phone'),
        xscrollcommand=Scroll_X,
        yscrollcommand=Scroll_Y)

        self.Student_table.place(x=1, y=1, width=1048, height=590)
        Scroll_X.pack(side=BOTTOM, fill=X)
        Scroll_Y.pack(side=BOTTOM, fill=Y)

        Scroll_X.config(command=self.Student_table.xview)
        Scroll_Y.config(command=self.Student_table.yview)
    
        self.Student_table['show']='headings'
        self.Student_table.heading('ID', text='ID')
        self.Student_table.heading('Student Name', text='Student Name')
        self.Student_table.heading('Student ID', text='Student ID')
        self.Student_table.heading('Gender', text='Gender')
        self.Student_table.heading('Email', text='Email')
        self.Student_table.heading('Phone', text='Phone')

        self.Student_table.column('ID', width=100)
        self.Student_table.column('Student Name', width=200)
        self.Student_table.column('Student ID', width=100)
        self.Student_table.column('Gender', width=100)
        self.Student_table.column('Email', width=200)
        self.Student_table.column('Phone', width=100)

        self.fetch_all()


        def add_students(self):
            conn = pymysql.connect(
                host=os.getenv("DB_HOST"),
                user=os.getenv("DB_USER"),
                password=os.getenv("DB_PASSWORD"),
                database=os.getenv("DB_NAME")
            )  
            cur=conn.cursor()
            cur.execute("INSERT INTO students (id, stname, stid, gender, email) VALUES (%s, %s, %s, %s, %s)", (
                self.id_var.get(),
                self.stname_var.get(),
                self.stid_var.get(),
                self.gender_var.get(),
                self.email_var.get()
            ))

            conn.commit()

    def fetch_all(self):
            conn = pymysql.connect(
                host=os.getenv("DB_HOST"),
                user=os.getenv("DB_USER"),
                password=os.getenv("DB_PASSWORD"),
                database=os.getenv("DB_NAME")
            )

            cur = conn.cursor()

            cur.execute("SELECT DATABASE()")
            print("Connected database:", cur.fetchone())

            cur.execute("SELECT * FROM students")
            rows = cur.fetchall()

            print("Retrieved records:", rows)
            print("Number of records:", len(rows))

            self.Student_table.delete(*self.Student_table.get_children())

            for row in rows:
                self.Student_table.insert('', END, values=row)

            print("Treeview records:", len(self.Student_table.get_children()))

            conn.close()
    # delete student record
    def delete(self):
            conn = pymysql.connect(
                host=os.getenv("DB_HOST"),
                user=os.getenv("DB_USER"),
                password=os.getenv("DB_PASSWORD"),
                database=os.getenv("DB_NAME")
            )  
            cur=conn.cursor()
            cur.execute("DELETE FROM students WHERE id=%s", self.del_var.get())
            conn.commit()
            self.fetch_all()
            conn.close()
    # clear entries
    def clear(self):
            self.id_var.set("")
            self.stname_var.set("")
            self.stid_var.set("")
            self.gender_var.set("")
            self.email_var.set("")
            self.del_var.set("")

    def get_cursor(self):
            cursor_row=self.Student_table.focus()
            contents=self.Student_table.item(cursor_row)
            row=contents['values']
            self.id_var.set(row[0])
            self.stname_var.set(row[1])
            self.stid_var.set(row[2])
            self.gender_var.set(row[3])
            self.email_var.set(row[4])

    # update student record
    def update(self):
            conn = pymysql.connect(
                host=os.getenv("DB_HOST"),
                user=os.getenv("DB_USER"),
                password=os.getenv("DB_PASSWORD"),
                database=os.getenv("DB_NAME")
            )  
            cur=conn.cursor()
            cur.execute("UPDATE students SET stname=%s, stid=%s, gender=%s, email=%s WHERE id=%s", (
                self.stname_var.get(),
                self.stid_var.get(),
                self.gender_var.get(),
                self.email_var.get(),
                self.id_var.get()
            ))
            conn.commit()
            self.fetch_all()
            self.clear()
            conn.close()

    def search(self):
            conn = pymysql.connect(
                host=os.getenv("DB_HOST"),
                user=os.getenv("DB_USER"),
                password=os.getenv("DB_PASSWORD"),
                database=os.getenv("DB_NAME")
            )  
            cur=conn.cursor()
            search_by = self.combo_search.get()
            search_value = self.search_Entry.get()
            query = f"SELECT * FROM students WHERE {search_by} LIKE %s"
            cur.execute(query, ('%' + search_value + '%',))
            rows = cur.fetchall()
            if len(rows) != 0:
                self.Student_table.delete(*self.Student_table.get_children())
                for row in rows:
                    self.Student_table.insert('', END, values=row)
            conn.close()
            conn.commit()


root = Tk()
ob = Student(root)
root.mainloop()