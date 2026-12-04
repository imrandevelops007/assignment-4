Feature: Operational acceptance
  As the operations team that runs the registration system
  We want to monitor it and restart it safely
  So that students are never affected by routine operations

  Background:
    Given the students and courses in SPEC.md

  # OAT-1
  Scenario: A load balancer can check the system's health without credentials
    When a load balancer checks the system's health without credentials
    Then the system reports that it is healthy

  # OAT-2
  Scenario: Restarting the system loses no enrollment and no waitlist place
    Given S01, S02 and S03 are enrolled in SE499
    And S04 and S05 join the SE499 waitlist
    When the system is restarted
    Then S01, S02 and S03 are enrolled in SE499
    And SE499 has 3 of 3 seats taken
    And S01 has 3 credits and a fee of $300.00
    And S04 is number 1 on the SE499 waitlist
    And S05 is number 2 on the SE499 waitlist