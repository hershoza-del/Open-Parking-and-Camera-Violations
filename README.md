# Open Parking and Camera Violations

On **August 1, 2022**, New York City officially expanded its network of more than 2,000 automated school-zone speed cameras to operate **24 hours a day, 7 days a week, year-round (24/7)**, eliminating the previous state restriction that turned cameras off between 10:00 PM to 6:00 AM. keeping the multi-million-row municipal dataset scoped for granular cleaning, timestamp standardization, and precinct-level financial analysis.

## Disclaimers

- **With n = 50066, almost every test is significant:** Effect sizes of V, w, η², or any other odds ratios can hoist a large difference.
- **Violations that were left blank were taken out** From the original dataset, there 52,474 rows with unrecorded violations. For the purpose of data analysis, I felt that it was necessary to omit these unrecorded violations for my altered dataset. As a result, I am left with 50,066 rows. 
- **MOST IMPORTANTLY:** Based on my discretion, not all categorical/numerical values from the original dataset were taken into account. Also, the statistical results down below are solely based from my altered dataset. 

## Approach

- **Python (pandas/matplotlib):** cleaned and rearranged the data and a chart for each question (charts can be found on my LinkedIn page)
- **SQL:** exploring and summarizing the data for each question
- **R:** ran statistical tests for each question

## Data

| | |
|---|---|
| Source | https://data.cityofnewyork.us/City-Government/Open-Parking-and-Camera-Violations/nc67-uf89/about_data |
| Coverage | Car tickets on August 1, 2022 |
| Rows |  car crashes |

## Findings

### Question 1: Did speed cameras keep ticketing after 10 PM, and was that unique to them?

**Tests**

| Test | Result | What it means |
|---|---|---|
| Chi-square test of independence (camera type × time window, camera tickets from 6 AM to midnight) | χ²(2) = 231.8, p < 0.001, Cramér's V = 0.11 | The share of tickets issued after 10 PM depends on the camera type (small effect) |
| Standardized residuals | More 10 PM–12 AM tickets than expected: Speed (+14.3). Fewer: Bus lane (−14.2, none issued after 10 PM), Red light (−4.4) | Speed cameras drive the late-night tickets; bus lane cameras issued none after 10 PM |
| Two-proportion test (share of tickets after 10 PM, speed vs. red light) | Speed 9.8% (1,708 of 17,450) vs. red light 5.3% (68 of 1,290); difference = 4.5 points (95% CI 3.2–5.9), χ²(1) = 28.0, p < 0.001 | Even compared with red-light cameras, which already ran 24/7, speed cameras issued a larger share of their tickets after 10 PM |

**Observation**

- 

### Question 2: How much money did the first two hours of 24/7 enforcement bring in?

**Tests**

| Test | Result | What it means |
|---|---|---|
| Totals (speed camera tickets, 10 PM–12 AM, n = 1,708) | Fines = $85,400.00; collected = $89,433.28 (104.7% of fines); still due = $19,142.80; penalties = $19,325.00; interest = $6,438.06; reductions = $2,586.98 | The first two hours brought in about $89,400, more than the fines themselves, with about $19,100 still unpaid |
| Payment status (same tickets) | Paid in full = 1,478; unpaid = 177; partially paid = 17; no balance = 36 | Most late-night speed tickets were paid in full |
| Paired t-test (amount collected vs. fine, per ticket) | Mean difference = +$2.36 (95% CI $1.24–$3.48), t(1707) = 4.13, p < 0.001 | On average, each ticket collected $2.36 more than its fine, because penalties and interest were paid on late tickets |
| Two-proportion test (paid in full, night vs. day speed tickets) | Night 88.4% vs. day 90.1%; difference = −1.7 points (95% CI −3.3 to −0.03), χ²(1) = 4.45, p = 0.035 | Night tickets were slightly less likely to be paid in full, but the gap is very small and only just significant |

**Observation**

- 

### Question 3: Are out-of-state plates less likely to pay in full, within the same ticket type? 

**Tests**

| Test | Result | What it means |
|---|---|---|
| One-sided two-proportion test, hand-written tickets (paid in full, tri-state vs. out-of-state) | Tri-state 91.8% vs. out-of-state 84.7%, χ²(1) = 182.7, p < 0.001 | On hand-written tickets, out-of-state plates are less likely to pay in full |
| One-sided two-proportion test, camera tickets (paid in full, tri-state vs. out-of-state) | Tri-state 91.7% vs. out-of-state 74.4%, χ²(1) = 730.0, p < 0.001 | On camera tickets the gap is much wider (about 17 points vs. 7) |
| Logistic regression (paid in full ~ out-of-state × camera) | Out-of-state OR = 0.50 (95% CI 0.45–0.55); camera OR = 0.99 (0.92–1.06), p = 0.66; interaction OR = 0.54 (0.46–0.62), p < 0.001 | Being out-of-state halves the odds of paying in full on a hand-written ticket and cuts them to about a quarter (OR = 0.27) on a camera ticket. For tri-state plates, ticket type makes no difference |
| Chi-square test of independence (state × paid in full, out-of-state camera tickets, states with 100+ tickets) | χ²(6) = 66.9, p < 0.001, Cramér's V = 0.19; paid-in-full rates range from 61.4% (NC) to 86.9% (MA) | Among out-of-state camera tickets, payment rates differ by state (small effect) |

**Observation**

- 
