"""Runs features/waitlist.feature (US-4 Waitlist for a full course) -- Section 5(c).

Two agreed examples fail against the system as built. They are bound here
with @scenario(...) BEFORE the scenarios(...) call, so they can carry their
own strict xfail; scenarios() then runs every other scenario in the file.
"""

import pytest
from pytest_bdd import scenario, scenarios

pytestmark = pytest.mark.acceptance


@pytest.mark.xfail(
    strict=True,
    reason="US-4.3, example E1: the product owner agreed that a seat goes to the "
           "longest-waiting student who can still take the course, but the system "
           "(SPEC.md REQ-10) offers it only to the first student; when that student "
           "is ineligible the seat stays empty and the next student (S05) is never enrolled.",
)
@scenario("features/waitlist.feature",
          "A waiting student who can no longer take the course is skipped")
def test_e1_ineligible_first_student_is_skipped():
    pass


@pytest.mark.xfail(
    strict=True,
    reason="US-4.2, example E2: the product owner agreed that a position is the "
           "student's place among those still waiting, but the system (SPEC.md REQ-9) "
           "stores the order of joining and never renumbers, so S05 stays at "
           "position 2 after S04 gets a seat (and S07 would be told 4, not 3).",
)
@scenario("features/waitlist.feature",
          "Waiting students move up when the student ahead of them gets a seat")
def test_e2_positions_move_up():
    pass


scenarios("features/waitlist.feature")