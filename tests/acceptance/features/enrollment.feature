Feature: Enroll in a course
  As a student
  I want to enroll in a course
  So that I can take it this semester

  Background:
    Given the students and courses in SPEC.md

  # US-1.1, US-1.2, US-1.4 -- examples X1, X2, X4*, X5*
  Scenario Outline: A student who meets every rule is enrolled and told their credits and fee
    When <student> enrolls in <course>
    Then they are enrolled with <credits> credits and a fee of $<fee>
    And <student> receives a confirmation for <course> of $<fee>
    And <student> is enrolled in <course>
    And <student> has <credits> credits and a fee of $<fee>

    Examples:
      | student | course | credits | fee      |
      | S01     | SE413  | 3       | 300.00   |
      | S14     | ART101 | 16      | 1,500.00 |
      | S14     | SE413  | 18      | 1,650.00 |

  # US-1.3 -- example X3
  Scenario: A student without the prerequisite is told which course is missing
    When S13 enrolls in SE413
    Then they are told "prerequisite CIS350 not completed"
    And S13 receives a rejection for SE413 saying "prerequisite CIS350 not completed"
    And S13 is not enrolled in SE413
    And S13 has 0 credits and a fee of $0.00
    And SE413 has 0 of 30 seats taken

  # US-1.4 -- example X6
  Scenario: A course that would take a student past 18 credits is refused
    When S14 enrolls in CHM110
    Then they are told "credit limit exceeded"
    And S14 receives a rejection for CHM110 saying "credit limit exceeded"
    And S14 is not enrolled in CHM110
    And S14 has 15 credits and a fee of $1,425.00
    And CHM110 has 0 of 40 seats taken

  # US-1.4 -- example X7*
  Scenario: A student with more than 15 credits cannot add even a 1-credit course
    Given S01 has enrolled in MTH201, HIS105, PHY230 and CHM110
    When S01 enrolls in ART101
    Then they are told "credit limit exceeded"
    And S01 receives a rejection for ART101 saying "credit limit exceeded"
    And S01 is not enrolled in ART101
    And S01 has 16 credits and a fee of $1,500.00
    And ART101 has 0 of 1 seats taken

  # US-1.5 -- example X8
  Scenario: A student cannot enroll in a full course
    Given S01 is enrolled in ART101
    When S02 enrolls in ART101
    Then they are told "course is full"
    And S02 receives a rejection for ART101 saying "course is full"
    And S02 is not enrolled in ART101
    And S01 is enrolled in ART101
    And ART101 has 1 of 1 seats taken

  # US-1.6 -- example X9
  Scenario: Enrolling again in a course the student is already in changes nothing
    Given S01 is enrolled in SE413
    When S01 enrolls in SE413
    Then they are told "already enrolled"
    And S01 receives nothing
    And S01 has 3 credits and a fee of $300.00
    And SE413 has 1 of 30 seats taken