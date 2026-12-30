#!/usr/bin/env python3
"""
check.py - grade your SQL practice answers against the reference solutions.

    python check.py --setup          create/rebuild the bankprep database
    python check.py --list           list every problem and whether you answered it
    python check.py A4               grade one problem
    python check.py --all            grade everything you have answered
    python check.py A4 --show        reveal the reference answer (last resort)
    python check.py A4 --run         just run your answer and print the rows

You write your answer in  answers/A4.sql  -- one statement, ending with ';'.
Auto-graded problems are compared by RESULT SET, not by text: any query that
returns the right rows passes. Row order only matters where the problem says
it does. Numbers are compared to 4 decimal places, so ROUND() is forgiving.
Problems marked [manual] (DDL, DML, transactions) cannot be graded this way --
use --show and compare against the model answer yourself.
"""
import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SOLUTIONS = ROOT / "solutions" / "solutions.sql"
ANSWERS = ROOT / "answers"
CONFIG = ROOT / "pgconfig.json"

DEFAULTS = {
    "psql": r"C:\Program Files\PostgreSQL\16\bin\psql.exe",
    "host": "localhost",
    "port": "5432",
    "user": "postgres",
    "dbname": "bankprep",
    "password": "",
}


# --------------------------------------------------------------------------
# connection
# --------------------------------------------------------------------------
def load_config():
    cfg = dict(DEFAULTS)
    if CONFIG.exists():
        try:
            cfg.update({k: str(v) for k, v in json.loads(CONFIG.read_text()).items()})
        except Exception as exc:
            sys.exit(f"Could not read {CONFIG}: {exc}")
    for key, env in (("host", "PGHOST"), ("port", "PGPORT"), ("user", "PGUSER"),
                     ("dbname", "PGDATABASE"), ("password", "PGPASSWORD")):
        if os.environ.get(env):
            cfg[key] = os.environ[env]
    if not Path(cfg["psql"]).exists():
        found = None
        for base in (r"C:\Program Files\PostgreSQL", r"C:\Program Files (x86)\PostgreSQL"):
            p = Path(base)
            if p.exists():
                for ver in sorted(p.iterdir(), reverse=True):
                    cand = ver / "bin" / "psql.exe"
                    if cand.exists():
                        found = str(cand)
                        break
            if found:
                break
        cfg["psql"] = found or "psql"
    return cfg


CFG = load_config()


def run_psql(sql, dbname=None, tuples_only=True, autocommit_db=False):
    """Run SQL through psql. Returns (ok, stdout, stderr)."""
    # -w: never prompt for a password. Without it, psql blocks forever on a
    # hidden prompt instead of returning an error we can report.
    args = [CFG["psql"], "-X", "-q", "-w", "-v", "ON_ERROR_STOP=1",
            "-h", CFG["host"], "-p", CFG["port"], "-U", CFG["user"],
            "-d", dbname or CFG["dbname"]]
    if tuples_only:
        args += ["-A", "-t", "-F", "|", "-P", "null="]
    env = dict(os.environ)
    # Always set PGPASSWORD, even to "": an empty password is a valid answer
    # and must not fall through to a prompt.
    env["PGPASSWORD"] = CFG.get("password", "")
    env.setdefault("PGCONNECT_TIMEOUT", "10")
    try:
        proc = subprocess.run(args, input=sql, capture_output=True, text=True,
                              env=env, timeout=120, encoding="utf-8", errors="replace")
    except FileNotFoundError:
        sys.exit(f"psql not found at {CFG['psql']!r}. Set it in pgconfig.json.")
    except subprocess.TimeoutExpired:
        return False, "", ("psql timed out. If it is waiting for a password, put it in "
                           "pgconfig.json or set the PGPASSWORD environment variable.")
    return proc.returncode == 0, proc.stdout, proc.stderr.strip()


# --------------------------------------------------------------------------
# parsing solutions.sql
# --------------------------------------------------------------------------
def parse_solutions():
    if not SOLUTIONS.exists():
        sys.exit(f"Missing {SOLUTIONS}")
    text = SOLUTIONS.read_text(encoding="utf-8")
    problems, current = {}, None
    order = []
    for line in text.splitlines():
        tag = re.match(r"^--\s*@(\w+)\s*(.*)$", line.strip())
        if tag:
            key, val = tag.group(1).lower(), tag.group(2).strip()
            if key == "id":
                current = {"id": val, "schema": "public", "ordered": False,
                           "mode": "auto", "sql": [], "notes": []}
                problems[val] = current
                order.append(val)
            elif current is not None:
                if key == "schema":
                    current["schema"] = val
                elif key == "ordered":
                    current["ordered"] = val.lower() in ("yes", "true", "1")
                elif key == "mode":
                    current["mode"] = val.lower()
                elif key == "end":
                    current = None
            continue
        if current is not None:
            if line.strip().startswith("--"):
                current["notes"].append(line)
            else:
                current["sql"].append(line)
    for p in problems.values():
        p["sql"] = "\n".join(p["sql"]).strip()
        p["notes"] = "\n".join(p["notes"]).strip()
    return problems, order


# --------------------------------------------------------------------------
# comparison
# --------------------------------------------------------------------------
NUM = re.compile(r"^-?\d+(\.\d+)?$")


def norm_field(f):
    f = f.strip()
    if NUM.match(f):
        v = round(float(f), 4)
        return f"{v:.4f}".rstrip("0").rstrip(".") or "0"
    return f


def to_rows(stdout):
    rows = []
    for line in stdout.splitlines():
        if line.strip() == "":
            continue
        rows.append(tuple(norm_field(f) for f in line.split("|")))
    return rows


def execute(problem, sql):
    """Run a query read-only, in the problem's schema."""
    body = sql.strip().rstrip(";")
    script = (
        "BEGIN;\n"
        "SET TRANSACTION READ ONLY;\n"
        f"SET LOCAL search_path TO {problem['schema']}, public;\n"
        f"{body};\n"
        "ROLLBACK;\n"
    )
    return run_psql(script)


def show_rows(rows, limit=25, indent="      "):
    if not rows:
        return indent + "(no rows)"
    out = [indent + " | ".join(r) for r in rows[:limit]]
    if len(rows) > limit:
        out.append(f"{indent}... and {len(rows) - limit} more rows")
    return "\n".join(out)


def has_answer(pid):
    """True only if answers/<pid>.sql holds real SQL, not just the stub comment."""
    path = ANSWERS / f"{pid}.sql"
    if not path.exists():
        return False
    body = re.sub(r"--[^\n]*", "", path.read_text(encoding="utf-8"))
    # The stub pre-selects the schema with "SET search_path TO ...;" so the file
    # runs straight away in VS Code. That line is scaffolding, not an answer.
    body = re.sub(r"^\s*SET\s+[^;]*;", "", body, flags=re.M | re.I)
    return bool(body.strip())


def grade(problem, verbose=True):
    pid = problem["id"]
    path = ANSWERS / f"{pid}.sql"

    if problem["mode"] != "auto":
        print(f"  {pid:<5} SKIP   [manual] - compare against the model answer: "
              f"python check.py {pid} --show")
        return None

    if not has_answer(pid):
        print(f"  {pid:<5} ----   not answered yet  (answers/{pid}.sql)")
        return None
    mine = re.sub(r"--[^\n]*", "", path.read_text(encoding="utf-8")).strip()

    ok_ref, ref_out, ref_err = execute(problem, problem["sql"])
    if not ok_ref:
        print(f"  {pid:<5} ERROR  reference solution failed: {ref_err.splitlines()[-1] if ref_err else '?'}")
        return None

    ok_mine, my_out, my_err = execute(problem, mine)
    if not ok_mine:
        print(f"  {pid:<5} FAIL   your query did not run:")
        for line in (my_err or "unknown error").splitlines()[:6]:
            print(f"         {line}")
        return False

    ref_rows, my_rows = to_rows(ref_out), to_rows(my_out)
    if not problem["ordered"]:
        ref_cmp, my_cmp = sorted(ref_rows), sorted(my_rows)
    else:
        ref_cmp, my_cmp = ref_rows, my_rows

    if ref_cmp == my_cmp:
        extra = " (row order checked)" if problem["ordered"] else ""
        print(f"  {pid:<5} PASS   {len(my_rows)} row(s){extra}")
        return True

    print(f"  {pid:<5} FAIL   expected {len(ref_rows)} row(s), got {len(my_rows)}")
    if not verbose:
        return False

    if sorted(ref_rows) == sorted(my_rows) and problem["ordered"]:
        print("         Right rows, WRONG ORDER. This problem's answer depends on ORDER BY.")
    else:
        if ref_rows and my_rows and len(ref_rows[0]) != len(my_rows[0]):
            print(f"         You returned {len(my_rows[0])} column(s); "
                  f"the answer has {len(ref_rows[0])}. Check which columns were asked for.")
        missing = [r for r in ref_cmp if r not in my_cmp]
        extra_rows = [r for r in my_cmp if r not in ref_cmp]
        if missing:
            print("         Rows you are MISSING:")
            print(show_rows(missing, indent="           "))
        if extra_rows:
            print("         Rows you returned that should NOT be there:")
            print(show_rows(extra_rows, indent="           "))
    print("       Your result:")
    print(show_rows(my_rows, indent="         "))
    return False


# --------------------------------------------------------------------------
# setup
# --------------------------------------------------------------------------
def do_setup():
    print(f"psql     : {CFG['psql']}")
    print(f"server   : {CFG['user']}@{CFG['host']}:{CFG['port']}")
    print(f"database : {CFG['dbname']}")
    ok, out, err = run_psql("SELECT version();", dbname="postgres")
    if not ok:
        sys.exit("Cannot connect to PostgreSQL.\n" + (err or ""))
    print("connected:", out.strip().split(",")[0])

    ok, out, _ = run_psql(
        f"SELECT 1 FROM pg_database WHERE datname = '{CFG['dbname']}';", dbname="postgres")
    if out.strip() != "1":
        print(f"creating database {CFG['dbname']} ...")
        ok, _, err = run_psql(f'CREATE DATABASE "{CFG["dbname"]}";', dbname="postgres")
        if not ok:
            sys.exit("Could not create the database:\n" + err)
    else:
        print(f"database {CFG['dbname']} already exists - its practice schemas will be rebuilt")

    for fname in ("setup/01_schema.sql", "setup/02_seed.sql"):
        path = ROOT / fname
        print(f"running {fname} ...", end=" ", flush=True)
        ok, _, err = run_psql(path.read_text(encoding="utf-8"), tuples_only=False)
        if not ok:
            print("FAILED")
            sys.exit(err)
        print("ok")

    ok, out, _ = run_psql(
        "SELECT table_schema || '.' || table_name FROM information_schema.tables "
        "WHERE table_schema IN ('students','petsociety','empdept','joindemo','payroll',"
        "'empflat','sales','mnchain','movies','bank','library','cascade_demo','unf') "
        "ORDER BY 1;")
    tables = [t for t in out.splitlines() if t.strip()]
    print(f"\nReady: {len(tables)} tables across 14 schemas.")
    print("Start practising:  python check.py --list")


# --------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser(add_help=True, description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("problem", nargs="?", help="problem id, e.g. A4")
    ap.add_argument("--setup", action="store_true", help="create/rebuild the database")
    ap.add_argument("--list", action="store_true", help="list all problems")
    ap.add_argument("--all", action="store_true", help="grade every answered problem")
    ap.add_argument("--show", action="store_true", help="reveal the reference answer")
    ap.add_argument("--run", action="store_true", help="run your answer and print the rows")
    args = ap.parse_args()

    if args.setup:
        return do_setup()

    problems, order = parse_solutions()
    ANSWERS.mkdir(exist_ok=True)

    if args.list:
        done = sum(1 for p in order if has_answer(p))
        print(f"{len(order)} problems, {done} answered\n")
        section = None
        for pid in order:
            p = problems[pid]
            if pid[0] != section:
                section = pid[0]
                print(f"  -- Section {section} " + "-" * 50)
            mark = "[x]" if has_answer(pid) else "[ ]"
            flags = []
            if p["mode"] != "auto":
                flags.append("manual")
            if p["ordered"]:
                flags.append("ordered")
            print(f"  {mark} {pid:<5} {p['schema']:<13}{' ' + ','.join(flags) if flags else ''}")
        return

    if args.all:
        results = [grade(problems[pid], verbose=False) for pid in order]
        p_ = results.count(True)
        f_ = results.count(False)
        print(f"\n  {p_} passed, {f_} failed, "
              f"{results.count(None)} not graded (unanswered or manual)")
        if f_:
            print("  Re-run a failure on its own to see the row-by-row difference.")
        return

    if not args.problem:
        ap.print_help()
        return

    pid = args.problem.strip().upper()
    if pid not in problems:
        close = [p for p in order if p.startswith(pid)]
        sys.exit(f"No problem {pid!r}." + (f" Did you mean: {', '.join(close)}?" if close else
                                           " Run --list to see them all."))
    problem = problems[pid]

    if args.show:
        print(f"--- {pid}   schema: {problem['schema']}   mode: {problem['mode']}"
              f"{'   (row order matters)' if problem['ordered'] else ''}\n")
        if problem["notes"]:
            print(problem["notes"] + "\n")
        print(problem["sql"])
        return

    if args.run:
        path = ANSWERS / f"{pid}.sql"
        if not path.exists():
            sys.exit(f"Write your answer in {path} first.")
        ok, out, err = execute(problem, re.sub(r"--[^\n]*", "", path.read_text(encoding='utf-8')))
        print(err if not ok else (show_rows(to_rows(out), limit=200, indent="  ") or "(no rows)"))
        return

    grade(problem)


if __name__ == "__main__":
    main()
