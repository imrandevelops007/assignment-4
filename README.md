# Assignment 4 — Acceptance Testing (Starter Code)

This is the starter code for SE 413/513 Assignment 4. It is the **Course
Registration System** from Assignment 3, with one new feature: course
**waitlists** (story US-4). Everything in `src/`, `serve.py`, and
`tests/system/` is provided and **must not be modified**.

Two documents describe the system, and they do not agree:

- `SPEC.md` -- the development team's **system** specification
  (REQ-1 to REQ-11). The developer wrote REQ-9 to REQ-11 from the first
  draft of US-4. The provided system tests check it, and they all pass.
- `specs/user_stories.md` -- the **customer's** stories, acceptance
  criteria, and the examples agreed in a three-amigos session. This is
  the test basis for your acceptance tests.

## Project layout

```
assignment-4/
|-- src/                       (provided; registration, db, repository, service,
|                               notifier, errors, api -- now with waitlists)
|-- serve.py                   (provided) runs the whole system as one process
|-- SPEC.md                    (provided) system requirements REQ-1..11, HTTP API, seed data
|-- specs/user_stories.md      (provided; you add examples for US-1)
|-- tests/
|   |-- conftest.py            (PROVIDED harness: start_system, system, restart())
|   |-- system/test_waitlist_system.py  (PROVIDED: the developer's system tests)
|   `-- acceptance/
|       |-- conftest.py        (step library provided; you add four Then steps)
|       |-- features/schedule.feature   (worked example, US-3.1)
|       |-- features/*.feature (yours: enrollment, waitlist, operations)
|       `-- test_*.py          (one per feature file; stubs provided)
|-- pyproject.toml, requirements.txt
`-- README.md                  (this file; add your answers below)
```

## Setup

```
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt  # now includes pytest-bdd
```

## Running the system by hand

```
python serve.py
```

prints `READY url=http://127.0.0.1:8000 outbox=...`. In a second terminal,
fill SE499 (3 seats) and join its waitlist:

```
for s in S01 S02 S03; do
  curl -X POST http://127.0.0.1:8000/enrollments -H 'X-API-Key: registrar-key' \
       -H 'Content-Type: application/json' -d "{\"student_id\": \"$s\", \"course_code\": \"SE499\"}"
done
curl -X POST http://127.0.0.1:8000/waitlist -H 'X-API-Key: registrar-key' \
     -H 'Content-Type: application/json' -d '{"student_id": "S04", "course_code": "SE499"}'
curl -X DELETE http://127.0.0.1:8000/enrollments/S01/SE499 -H 'X-API-Key: registrar-key'
curl http://127.0.0.1:8000/students/S04/schedule -H 'X-API-Key: registrar-key'
```

(On Windows PowerShell, use `curl.exe` and escape the inner quotes, or use
Python's `requests`.) `python serve.py --db reg.db` keeps the database
between runs.

## Running the tests

From the project root:

```
pytest                                     # everything
pytest -m system                           # the developer's system tests (provided)
pytest -m acceptance                       # your acceptance scenarios
pytest -m operational                      # your operational acceptance checks
pytest tests/acceptance --gherkin-terminal-reporter -vv   # the report for the product owner
```

## The provided step library

`tests/acceptance/conftest.py` already defines these steps; your
`.feature` lines must match them word for word (students are `S01`...,
courses `SE499`...; lists read `S01, S02 and S03`):

```
Given the students and courses in SPEC.md
Given S01, S02 and S03 are enrolled in SE499         (or: S01 is enrolled in ART101)
Given S04 has enrolled in MTH201, HIS105, PHY230 and CHM110
Given S04 and S05 join the SE499 waitlist            (or: S04 joins the SE499 waitlist)
Given S04 has left the SE499 waitlist

When S01 enrolls in SE413
When S01 withdraws from SE499
When S04 joins the SE499 waitlist                    (or: S13 tries to join the SE499 waitlist)
When S04 leaves the SE499 waitlist
When S14 looks at their schedule
When the system is restarted
When a load balancer checks the system's health without credentials

Then they are enrolled with 3 credits and a fee of $300.00
Then they are told they are number 1 on the waitlist
Then S05 is enrolled in SE499                        (or: S02 and S03 are enrolled in SE499)
Then S04 is not enrolled in SE499
Then S01 has 3 credits and a fee of $300.00
Then S04 is on no waitlist
Then SE499 has 3 of 3 seats taken
Then S04 receives a message that they are number 1 on the SE499 waitlist
Then S01 receives nothing
Then they see the courses MTH201, HIS105, PHY230 and ENG150
Then they see 15 credits and a fee of $1,425.00
Then the system reports that it is healthy
```

You write four more (Section 5(a)):

```
Then they are told "course is full"
Then S05 is number 1 on the SE499 waitlist
Then S05 receives a confirmation for SE499 of $300.00
Then S13 receives a rejection for SE499 saying "prerequisite CIS350 not completed"
```

## Notes

- The starter passes all of its system tests. Some of the agreed examples
  in `specs/user_stories.md` will **fail** when you automate them. Do not
  fix the code: mark those scenarios as strict `xfail` (Section 5(c)).
- `xfail_strict = true` is set in `pyproject.toml`: an `xfail` scenario
  that unexpectedly passes is reported as a failure.
- To give one scenario of a feature file its own marker (such as
  `xfail`), bind it with `@scenario(...)` in the test module **before**
  the `scenarios(...)` call; `scenarios()` skips scenarios already bound.
- Acceptance tests must not import from `src/`: like system tests, they
  see only HTTP and the outbox, through the harness in `tests/conftest.py`.

---

## Your answers (Assignment 4)

### Section 3: Trying the waitlist by hand

With `python serve.py` running, in a second terminal:

```
(.venv) PS E:\assignment-4> python -c "import requests as r; H={'X-API-Key': 'registrar-key'}; [print(s, r.post('http://127.0.0.1:8000/enrollments', headers=H, json={'student_id': s, 'course_code': 'SE499'}).status_code) for s in ['S01', 'S02', 'S03']]"
S01 201
S02 201
S03 201
(.venv) PS E:\assignment-4> python -c "import requests as r; x = r.post('http://127.0.0.1:8000/waitlist', headers={'X-API-Key': 'registrar-key'}, json={'student_id': 'S04', 'course_code': 'SE499'}); print(x.status_code, x.json())"
201 {'course_code': 'SE499', 'position': 1, 'student_id': 'S04'}
(.venv) PS E:\assignment-4> python -c "import requests as r; print(r.delete('http://127.0.0.1:8000/enrollments/S01/SE499', headers={'X-API-Key': 'registrar-key'}).status_code)"
204
(.venv) PS E:\assignment-4> python -c "import requests as r; print(r.get('http://127.0.0.1:8000/students/S04/schedule', headers={'X-API-Key': 'registrar-key'}).json())"
{'courses': [{'code': 'SE499', 'credits': 3, 'title': 'Capstone Seminar'}], 'fee': 300.0, 'student_id': 'S04', 'total_credits': 3, 'waitlisted': []}
```

S04's schedule shows SE499: the freed seat went to S04 automatically.

### Section 4: US-1 examples

The examples X1–X9 are in `specs/user_stories.md` under US-1, with ⋆ on X4, X5 and
X7 (the "more than 15" rule, the 18-credit limit itself, and the fee above 12
credits). All of them are automated in `tests/acceptance/features/enrollment.feature`.

### Section 5(c): The failing agreed examples

Two agreed examples fail. Both are bound with `@scenario(...)` in
`tests/acceptance/test_waitlist.py` and marked `@pytest.mark.xfail(strict=True)`.
The code is left unfixed.

**E1 (US-4.3): skipping a student who can no longer take the course.** The
product owner agreed that a freed seat goes to the longest-waiting student who
can still take the course, so when S04 has 16 credits, S04 is told why and S05
gets the seat. Instead, the system offers the seat only to the first student on
the waitlist: S04 is correctly rejected and removed, but S05 is never enrolled
and the seat stays empty. The system tests pass because SPEC.md REQ-10, written
from the first draft of the story, says exactly that, and
`test_an_ineligible_first_student_is_rejected_and_removed` puts only one student
on the waitlist, so it never checks who should get the seat next.

**E2 (US-4.2): positions move up.** The product owner agreed that a position is
the student's place among those still waiting, so after S04 gets a seat S05 is
number 1, S06 is number 2, and S07 joining next is told 3. Instead, the system
stores the order of joining and never renumbers, so S05 still sees position 2
(and S07 would be told 4). The system tests pass because REQ-9 only says
students are placed "in the order they join", and
`test_the_schedule_shows_waitlist_positions` checks positions before anyone
leaves the waitlist.

**Verification or validation?** Both are **validation** failures. The system
was built right, since it meets its specification (REQ-9, REQ-10) and every
system test passes, but it is not the right product: the specification was
written from the first draft, before the three-amigos session, so it does not
say what the customer agreed. Only acceptance tests, written against the
customer's examples, could notice the difference.

### Section 7(a): Markers and commands

Every acceptance module carries `pytestmark = pytest.mark.acceptance`;
`test_operations.py` also carries `operational`. Run from the project root
(`pip install -r requirements.txt` first):

```
pytest                     # full suite
pytest -v                  # full suite, one line per test
pytest -m system           # the developer's system tests (provided), against SPEC.md
pytest -m acceptance       # all acceptance scenarios, against specs/user_stories.md
pytest -m operational      # operational acceptance (OAT-1, OAT-2)
pytest tests/acceptance/test_waitlist.py --gherkin-terminal-reporter -vv   # report for the product owner
```

Tests are independent: every scenario starts its own `serve.py` with a freshly
seeded database and an empty outbox.