#!/usr/bin/env python3
"""
TaskShift Supabase seed builder.

Parses the Eloundou et al. (2024) full_labelset.tsv (openai/GPTs-are-GPTs,
commit 0471612f) and emits two CSVs ready for Supabase Table Editor CSV import,
plus a roles.sql with inline INSERTs as a no-CSV fallback.

c_i mapping (locked, supersedes PLAN.md line 110/141):
    E0 -> 0.0   (no exposure)
    E1 -> 0.5   (partial / direct exposure)
    E2 -> 1.0   (full exposure, LLM + tools)

All rows come from Eloundou, so c_i_source = 'eloundou' and flagged = false.
t_i is NOT set here; it is computed in SQL after import (03_compute_t_i.sql)
as the even split 1/N within each onet_code.

Run:  python3 build.py
Inputs: ../full_labelset.tsv
Outputs: roles.csv, tasks.csv, roles.sql (in this folder)
"""
import csv
import os
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
TSV = os.path.join(HERE, "..", "full_labelset.tsv")

C_I = {"E0": 0.0, "E1": 0.5, "E2": 1.0}

def task_id_clean(raw):
    raw = raw.strip()
    if raw.endswith(".0"):
        return raw[:-2]
    return raw

def main():
    with open(TSV, newline="", encoding="utf-8") as f:
        r = csv.reader(f, delimiter="\t")
        header = next(r)
        rows = list(r)

    assert header[1] == "O*NET-SOC Code", header
    assert header[15] == "human_labels", header

    roles = {}
    tasks = []
    bad_labels = Counter()
    for row in rows:
        onet_code = row[1].strip()
        onet_task_id = task_id_clean(row[2])
        description = row[3]
        task_type = row[4].strip()
        onet_title = row[5].strip()
        hl = row[15].strip()

        if hl not in C_I:
            bad_labels[hl] += 1
            continue
        c_i = C_I[hl]

        roles[onet_code] = onet_title
        tasks.append({
            "onet_code": onet_code,
            "onet_task_id": onet_task_id,
            "description": description,
            "task_type": task_type,
            "c_i": c_i,
            "c_i_source": "eloundou",
            "flagged": "false",
        })

    # roles.csv
    with open(os.path.join(HERE, "roles.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["onet_code", "onet_title"])
        for code in sorted(roles):
            w.writerow([code, roles[code]])

    # tasks.csv
    with open(os.path.join(HERE, "tasks.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["onet_code", "onet_task_id", "description", "task_type", "c_i", "c_i_source", "flagged"])
        for t in tasks:
            w.writerow([t["onet_code"], t["onet_task_id"], t["description"], t["task_type"], t["c_i"], t["c_i_source"], t["flagged"]])

    # roles.sql (inline INSERT fallback, no CSV import needed)
    with open(os.path.join(HERE, "roles.sql"), "w", encoding="utf-8") as f:
        f.write("-- Roles seed: 923 distinct O*NET-SOC codes from Eloundou full_labelset.tsv\n")
        f.write("-- Run in Supabase SQL Editor. Safe to re-run (ON CONFLICT does nothing).\n\n")
        f.write("insert into roles (onet_code, onet_title)\nvalues\n")
        lines = []
        for code in sorted(roles):
            title = roles[code].replace("'", "''")
            lines.append(f"  ('{code}', '{title}')")
        f.write(",\n".join(lines))
        f.write("\non conflict (onet_code) do nothing;\n")

    # Diagnostics
    ci_dist = Counter(t["c_i"] for t in tasks)
    tt_dist = Counter(t["task_type"] for t in tasks)
    tp_rows = sum(1 for t in tasks if t["onet_code"] == "19-3099.01")
    print(f"roles: {len(roles)}")
    print(f"tasks: {len(tasks)}")
    print(f"bad_labels skipped: {dict(bad_labels)}")
    print(f"c_i distribution: {dict(ci_dist)}")
    print(f"task_type distribution: {dict(tt_dist)}")
    print(f"19-3099.01 rows: {tp_rows}")
    print("wrote: roles.csv, tasks.csv, roles.sql")

if __name__ == "__main__":
    main()
