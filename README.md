# Open Parking and Camera Violations

On **August 1, 2022**, New York City officially expanded its network of more than 2,000 automated school-zone speed cameras to operate **24 hours a day, 7 days a week, year-round (24/7)**, eliminating the previous state restriction that turned cameras off between 10:00 PM to 6:00 AM. My project analyzes the scope of the change.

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
| Rows | car tickets |

## Findings

### Question 1: Did speed cameras keep ticketing after 10 PM, and was that unique to them?

**Tests**

| Test | Result | What it means |
|---|---|---|
| Chi-square test of independence (camera type × time window, camera tickets from 6 AM to midnight) | χ²(2) = 231.8, p < 0.001, Cramér's V = 0.11 | The share of tickets issued after 10 PM depends on the camera type (small effect) |
| Standardized residuals | More 10 PM–12 AM tickets than expected: Speed (+14.3). Fewer: Bus lane (−14.2, none issued after 10 PM), Red light (−4.4) | Speed cameras drive the late-night tickets; bus lane cameras issued none after 10 PM |
| Two-proportion test (share of tickets after 10 PM, speed vs. red light) | Speed 9.8% (1,708 of 17,450) vs. red light 5.3% (68 of 1,290); difference = 4.5 points (95% CI 3.2–5.9), χ²(1) = 28.0, p < 0.001 | Even compared with red-light cameras, which already ran 24/7, speed cameras issued a larger share of their tickets after 10 PM |

**Observation**

- **Speed cameras did keep ticketing after 10 PM.** In their first two hours of 24/7 operation, they issued 1,708 tickets, or 9.8% of everything they issued from 6 AM to midnight. That works out to about 850 tickets an hour, roughly the same pace as 9 PM.
- **Speed cameras were the only type with more late-night tickets than expected.** Their standardized residual for 10 PM–12 AM was +14.3, while red-light (−4.4) and bus lane (−14.2) cameras both came in below what the overall mix would predict.
- **Late-night speeding stood out even against red-light cameras, which already ran 24/7.** Speed cameras issued nearly twice the share of their tickets after 10 PM (9.8% vs. 5.3%). Red-light tickets tapered off at night as traffic thinned; speed tickets did not.
- **Bus lane cameras issued nothing after 10 PM,** because they only ticket while the bus lane rules are in effect.

### Question 2: How much money did the first two hours of 24/7 enforcement bring in?

**Tests**

| Test | Result | What it means |
|---|---|---|
| Totals (speed camera tickets, 10 PM–12 AM, n = 1,708) | Fines = $85,400.00; collected = $89,433.28 (104.7% of fines); still due = $19,142.80; penalties = $19,325.00; interest = $6,438.06; reductions = $2,586.98 | The first two hours brought in about $89,400, more than the fines themselves, with about $19,100 still unpaid |
| Payment status (same tickets) | Paid in full = 1,478; unpaid = 177; partially paid = 17; no balance = 36 | Most late-night speed tickets were paid in full |
| Paired t-test (amount collected vs. fine, per ticket) | Mean difference = +$2.36 (95% CI $1.24–$3.48), t(1707) = 4.13, p < 0.001 | On average, each ticket collected $2.36 more than its fine, because penalties and interest were paid on late tickets |
| Two-proportion test (paid in full, night vs. day speed tickets) | Night 88.4% vs. day 90.1%; difference = −1.7 points (95% CI −3.3 to −0.03), χ²(1) = 4.45, p = 0.035 | Night tickets were slightly less likely to be paid in full, but the gap is very small and only just significant |

**Observation**

- **The first two hours brought in $89,433, which is 104.7% of the $85,400 in fines issued.** That means the city collected more than the face value of the tickets.
- **Late payers made up the difference.** The tickets picked up $19,325 in late penalties and $6,438 in interest, minus $2,587 in reductions. That's why the paired t-test shows each ticket collecting $2.36 more than its fine on average (p < 0.001).
- **Night tickets were paid almost as reliably as day tickets.** 88.4% of late-night speed tickets were paid in full, compared with 90.1% during the day. The 1.7-point gap is only just significant (p = 0.035), so the new hours did not attract drivers who were much less likely to pay.
- **Caveat:** payments are counted as of the dataset's export date (November 2026), so these tickets had about four years to be paid.
  
### Question 3: Are out-of-state plates less likely to pay in full, within the same ticket type? 

**Tests**

| Test | Result | What it means |
|---|---|---|
| One-sided two-proportion test, hand-written tickets (paid in full, tri-state vs. out-of-state) | Tri-state 91.8% vs. out-of-state 84.7%, χ²(1) = 182.7, p < 0.001 | On hand-written tickets, out-of-state plates are less likely to pay in full |
| One-sided two-proportion test, camera tickets (paid in full, tri-state vs. out-of-state) | Tri-state 91.7% vs. out-of-state 74.4%, χ²(1) = 730.0, p < 0.001 | On camera tickets the gap is much wider (about 17 points vs. 7) |
| Logistic regression (paid in full ~ out-of-state × camera) | Out-of-state OR = 0.50 (95% CI 0.45–0.55); camera OR = 0.99 (0.92–1.06), p = 0.66; interaction OR = 0.54 (0.46–0.62), p < 0.001 | Being out-of-state halves the odds of paying in full on a hand-written ticket and cuts them to about a quarter (OR = 0.27) on a camera ticket. For tri-state plates, ticket type makes no difference |
| Chi-square test of independence (state × paid in full, out-of-state camera tickets, states with 100+ tickets) | χ²(6) = 66.9, p < 0.001, Cramér's V = 0.19; paid-in-full rates range from 61.4% (NC) to 86.9% (MA) | Among out-of-state camera tickets, payment rates differ by state (small effect) |

**Observations**

- **Yes, out-of-state plates are less likely to pay in full for both ticket types.** On hand-written tickets, 84.7% of out-of-state plates paid in full, compared with 91.8% of tri-state plates.
- **The gap more than doubles on camera tickets.** Only 74.4% of out-of-state camera tickets were paid in full, compared with 91.7% for tri-state plates, a gap of about 17 points instead of 7.
- **The regression confirms that camera tickets make the gap worse.** Being out-of-state cuts the odds of paying in full roughly in half on a hand-written ticket (OR = 0.50) and to about a quarter on a camera ticket (OR = 0.27). The interaction term is significant (p < 0.001).

## Epilogue: What happened amid and after 24/7 speed cameras?

Though my altered dataset and findings only covered one day, August 1, 2022, it's important to discuss what changes and results were brought into light. 

- **Tickets dropped quickly.** Camera speeding tickets fell 12% from August to September 2022 (Streetsblog NYC) and 30% after one year (NYC DOT). Fewer tickets means fewer drivers speeding past the cameras.
- **Overnight and weekend tickets fell 40% over two years (NYC DOT Speed Camera Report, 2024).**
- **Streets got safer during the new hours.** Traffic deaths in camera zones during the newly added hours fell 25% in the first year (NYC DOT), and camera locations had 9% fewer overnight and weekend injuries than similar locations without cameras (NYC DOT Speed Camera Report, 2024).
