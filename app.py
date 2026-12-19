from flask import Flask, abort, flash, redirect, render_template, request, url_for
from psycopg2 import errors

import db

app = Flask(__name__)
app.secret_key = "shooool-app-secret"


def flash_db_error(exc):
    if isinstance(exc, errors.lookup("23505")):
        flash("Запись не сохранена: нарушена уникальность данных (такая запись уже существует).", "error")
    elif isinstance(exc, errors.lookup("23503")):
        flash("Запись не сохранена: нарушена ссылочная целостность (указана несуществующая связанная запись либо на неё ссылаются другие записи).", "error")
    elif isinstance(exc, errors.lookup("23514")):
        flash("Запись не сохранена: значение не прошло проверку ограничения (check).", "error")
    elif isinstance(exc, errors.lookup("23502")):
        flash("Запись не сохранена: не заполнено обязательное поле.", "error")
    else:
        flash(f"Ошибка базы данных: {exc}", "error")


def nullable(container, key):
    v = container.get(key)
    return v if v not in (None, "") else None


def fk_options_map():
    return {
        "employees": [("position_id", "SELECT position_id AS id, name AS label FROM positions ORDER BY name")],
        "classrooms": [("responsible_employee_id", "SELECT employee_id AS id, last_name || ' ' || first_name AS label FROM employees ORDER BY last_name")],
        "subjects": [("teacher_id", "SELECT employee_id AS id, last_name || ' ' || first_name AS label FROM employees ORDER BY last_name")],
        "classes": [("class_teacher_id", "SELECT employee_id AS id, last_name || ' ' || first_name AS label FROM employees ORDER BY last_name")],
        "students": [("class_id", "SELECT class_id AS id, class_number::text || '-' || class_letter AS label FROM classes ORDER BY class_number, class_letter")],
        "student_parents": [
            ("student_id", "SELECT student_id AS id, last_name || ' ' || first_name AS label FROM students ORDER BY last_name"),
            ("parent_id", "SELECT parent_id AS id, last_name || ' ' || first_name AS label FROM parents ORDER BY last_name"),
        ],
        "lessons": [
            ("classroom_id", "SELECT classroom_id AS id, room_number AS label FROM classrooms ORDER BY room_number"),
            ("subject_id", "SELECT subject_id AS id, subject_name AS label FROM subjects ORDER BY subject_name"),
            ("class_id", "SELECT class_id AS id, class_number::text || '-' || class_letter AS label FROM classes ORDER BY class_number, class_letter"),
            ("employee_id", "SELECT employee_id AS id, last_name || ' ' || first_name AS label FROM employees ORDER BY last_name"),
        ],
        "journal": [
            ("lesson_id", "SELECT l.lesson_id AS id, c.class_number::text || '-' || c.class_letter || ' / ' || s.subject_name AS label FROM lessons l JOIN classes c USING (class_id) JOIN subjects s USING (subject_id) ORDER BY l.lesson_date DESC, l.start_time"),
            ("student_id", "SELECT student_id AS id, last_name || ' ' || first_name AS label FROM students ORDER BY last_name"),
        ],
    }


FK_SQL = fk_options_map()


class Meta:
    def __init__(self, name, pk, columns, labels, list_columns, fkey_columns):
        self.name = name
        self.pk = pk
        self.columns = columns
        self.labels = labels
        self.list_columns = list_columns
        self.fkey_columns = fkey_columns
        self.fk_options = {}
        for col in fkey_columns:
            for fk_col, sql in FK_SQL.get(name, []):
                if fk_col == col:
                    self.fk_options[col] = db.related_pairs(sql)

    @property
    def title(self):
        return TABLE_TITLES[self.name]


TABLE_TITLES = {
    "positions": "Должности", "employees": "Сотрудники", "classrooms": "Кабинеты",
    "subjects": "Предметы", "classes": "Классы", "students": "Ученики",
    "parents": "Родители", "student_parents": "Связи «Ученик — Родитель»",
    "lessons": "Уроки", "journal": "Журнал",
}


def _m(name):
    TABLE_DEFS = {
        "positions": dict(pk="position_id", columns=["name", "category", "salary"],
                          labels={"name": "Название", "category": "Категория", "salary": "Оклад"},
                          list_columns=["name", "category", "salary"], fk=[]),
        "employees": dict(pk="employee_id",
                          columns=["last_name", "first_name", "middle_name", "position_id", "specialization", "birth_date", "phone", "residence_address", "registration_address", "diploma_number", "passport_series", "passport_number"],
                          labels={"last_name": "Фамилия", "first_name": "Имя", "middle_name": "Отчество", "position_id": "Должность", "specialization": "Специализация", "birth_date": "Дата рождения", "phone": "Телефон", "residence_address": "Адрес проживания", "registration_address": "Адрес регистрации", "diploma_number": "Номер диплома", "passport_series": "Серия паспорта", "passport_number": "Номер паспорта"},
                          list_columns=["last_name", "first_name", "position_id", "specialization", "phone"], fk=["position_id"]),
        "classrooms": dict(pk="classroom_id", columns=["room_number", "has_equipment", "floor", "seat_count", "responsible_employee_id"],
                           labels={"room_number": "Номер кабинета", "has_equipment": "Оснащение", "floor": "Этаж", "seat_count": "Кол-во мест", "responsible_employee_id": "Ответственный"},
                           list_columns=["room_number", "has_equipment", "floor", "seat_count", "responsible_employee_id"], fk=["responsible_employee_id"]),
        "subjects": dict(pk="subject_id", columns=["subject_name", "curriculum", "teacher_id"],
                         labels={"subject_name": "Название предмета", "curriculum": "Программа", "teacher_id": "Преподаватель"},
                         list_columns=["subject_name", "teacher_id"], fk=["teacher_id"]),
        "classes": dict(pk="class_id", columns=["class_number", "class_letter", "class_teacher_id"],
                        labels={"class_number": "Класс (номер)", "class_letter": "Буква", "class_teacher_id": "Классный руководитель"},
                        list_columns=["class_number", "class_letter", "class_teacher_id"], fk=["class_teacher_id"]),
        "students": dict(pk="student_id",
                         columns=["photo", "last_name", "first_name", "middle_name", "gender", "birth_date", "phone", "registration_address", "residence_address", "passport_series", "passport_number", "birth_certificate", "class_id"],
                         labels={"photo": "Фото", "last_name": "Фамилия", "first_name": "Имя", "middle_name": "Отчество", "gender": "Пол", "birth_date": "Дата рождения", "phone": "Телефон", "registration_address": "Адрес регистрации", "residence_address": "Адрес проживания", "passport_series": "Серия паспорта", "passport_number": "Номер паспорта", "birth_certificate": "Свидетельство о рождении", "class_id": "Класс"},
                         list_columns=["last_name", "first_name", "class_id", "gender", "birth_date"], fk=["class_id"]),
        "parents": dict(pk="parent_id", columns=["last_name", "first_name", "middle_name", "birth_date", "phone", "education", "workplace", "registration_address", "residence_address"],
                        labels={"last_name": "Фамилия", "first_name": "Имя", "middle_name": "Отчество", "birth_date": "Дата рождения", "phone": "Телефон", "education": "Образование", "workplace": "Место работы", "registration_address": "Адрес регистрации", "residence_address": "Адрес проживания"},
                        list_columns=["last_name", "first_name", "phone", "workplace"], fk=[]),
        "student_parents": dict(pk=["student_id", "parent_id"], columns=["student_id", "parent_id", "relationship"],
                                labels={"student_id": "Ученик", "parent_id": "Родитель", "relationship": "Родственная связь"},
                                list_columns=["student_id", "parent_id", "relationship"], fk=["student_id", "parent_id"]),
        "lessons": dict(pk="lesson_id", columns=["lesson_date", "start_time", "end_time", "classroom_id", "subject_id", "class_id", "employee_id"],
                        labels={"lesson_date": "Дата", "start_time": "Начало", "end_time": "Конец", "classroom_id": "Кабинет", "subject_id": "Предмет", "class_id": "Класс", "employee_id": "Учитель"},
                        list_columns=["lesson_date", "start_time", "end_time", "subject_id", "class_id", "employee_id"], fk=["classroom_id", "subject_id", "class_id", "employee_id"]),
        "journal": dict(pk="journal_id", columns=["lesson_id", "student_id", "attendance", "grade", "comment"],
                        labels={"lesson_id": "Урок", "student_id": "Ученик", "attendance": "Посещаемость", "grade": "Оценка", "comment": "Комментарий"},
                        list_columns=["lesson_id", "student_id", "attendance", "grade"], fk=["lesson_id", "student_id"]),
    }
    d = TABLE_DEFS[name]
    return Meta(name, d["pk"], d["columns"], d["labels"], d["list_columns"], d["fk"])


def get_meta(table):
    for t in TABLE_TITLES:
        if t == table:
            return _m(t)
    return None


def fill_fk_display(meta, rows):
    label_cache = {col: dict(meta.fk_options[col]) for col in meta.fk_options}
    out = []
    for row in rows:
        r = dict(row)
        for col in meta.columns:
            if col in label_cache and r.get(col) is not None:
                r[col] = label_cache[col].get(r[col], r[col])
        out.append(r)
    return out


@app.route("/")
def index():
    metas = [_m(t) for t in TABLE_TITLES]
    return render_template("index.html", metas=metas)


@app.route("/t/<table>")
def list_rows(table):
    meta = get_meta(table)
    if not meta:
        abort(404)
    if isinstance(meta.pk, list):
        sql = f"SELECT * FROM {meta.name} ORDER BY {meta.pk[0]}"
    else:
        sql = f"SELECT * FROM {meta.name} ORDER BY {meta.pk}"
    rows = db.query_all(sql)
    rows = fill_fk_display(meta, rows)
    return render_template("list.html", meta=meta, rows=rows, count=len(rows))


def insert_record(meta):
    cols = meta.columns
    params = [nullable(request.form, c) for c in cols]
    placeholders = ", ".join(["%s"] * len(cols))
    sql = f"INSERT INTO {meta.name} ({', '.join(cols)}) VALUES ({placeholders})"
    db.execute(sql, params)


def update_record(meta, rid):
    cols = meta.columns
    params = [nullable(request.form, c) for c in cols]
    sets = ", ".join(f"{c}=%s" for c in cols)
    params.append(rid)
    sql = f"UPDATE {meta.name} SET {sets} WHERE {meta.pk}=%s"
    db.execute(sql, params)


@app.route("/t/<table>/new", methods=["GET", "POST"])
def new_row(table):
    meta = get_meta(table)
    if not meta:
        abort(404)
    if request.method == "POST":
        try:
            insert_record(meta)
            flash("Запись добавлена.", "success")
        except Exception as e:
            flash_db_error(e)
            fields = {c: request.form.get(c, "") for c in meta.columns}
            return render_template("form.html", meta=meta, fields=fields, title="Добавление", id_field=None)
        return redirect(url_for("list_rows", table=table))
    return render_template("form.html", meta=meta,
                           fields={c: "" for c in meta.columns},
                           title="Добавление", id_field=None)


@app.route("/t/<table>/edit", methods=["GET", "POST"])
def edit_row(table):
    meta = get_meta(table)
    if not meta:
        abort(404)
    if isinstance(meta.pk, list):
        sid = request.args.get("sid")
        pid = request.args.get("pid")
        current = db.query_one(
            "SELECT * FROM student_parents WHERE student_id=%s AND parent_id=%s", [sid, pid])
        if not current:
            abort(404)
        identity = {"sid": sid, "pid": pid}
    else:
        rid = request.args.get("id")
        current = db.query_one(f"SELECT * FROM {meta.name} WHERE {meta.pk}=%s", [rid])
        if not current:
            abort(404)
        identity = {"id": rid}
    if request.method == "POST":
        try:
            if isinstance(meta.pk, list):
                db.execute(
                    "UPDATE student_parents SET student_id=%s, parent_id=%s, relationship=%s WHERE student_id=%s AND parent_id=%s",
                    [nullable(request.form, "student_id"), nullable(request.form, "parent_id"),
                     nullable(request.form, "relationship"), sid, pid])
            else:
                update_record(meta, rid)
            flash("Запись обновлена.", "success")
        except Exception as e:
            flash_db_error(e)
            fields = {c: request.form.get(c, "") for c in meta.columns}
            return render_template("form.html", meta=meta, fields=fields, title="Редактирование", id_field=identity)
        return redirect(url_for("list_rows", table=table))
    fields = {c: (current.get(c) if current.get(c) is not None else "") for c in meta.columns}
    return render_template("form.html", meta=meta, fields=fields, title="Редактирование", id_field=identity)


@app.route("/t/<table>/delete", methods=["POST"])
def delete_row(table):
    meta = get_meta(table)
    if not meta:
        abort(404)
    if isinstance(meta.pk, list):
        sid = request.form.get("sid")
        pid = request.form.get("pid")
        try:
            db.execute("DELETE FROM student_parents WHERE student_id=%s AND parent_id=%s", [sid, pid])
            flash("Запись удалена.", "success")
        except Exception as e:
            flash_db_error(e)
        return redirect(url_for("list_rows", table=table))
    rid = request.form.get("id")
    try:
        db.execute(f"DELETE FROM {meta.name} WHERE {meta.pk}=%s", [rid])
        flash("Запись удалена.", "success")
    except Exception as e:
        flash_db_error(e)
    return redirect(url_for("list_rows", table=table))


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)