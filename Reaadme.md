\# Healthcare Revenue Cycle (RCM) Analytics Dashboard



End-to-end healthcare revenue cycle analysis built with \*\*Python, MySQL and Power BI\*\*: 1,013 claims and 1,858 service lines from 2025, across 8 facilities and 10 payers, turned into a 4-page interactive dashboard that shows where revenue is lost and why.



!\[Executive Overview](images/01\_executive\_overview.png)



\---



\## Business problem



A revenue cycle team needs to know four things:



1\. How much did we bill, and how much did payers actually pay?

2\. Which claims are denied, by which payers, and why?

3\. Which claims are stuck (unsubmitted, pending, past the filing limit)?

4\. Who pays what share of each billed dollar?



\## Key findings



| Finding | Number |

| --- | --- |

| Paid by payers vs billed | \*\*$165.5K of $706.6K\*\* (payer yield 23.4%) |

| Claim denial rate | \*\*20.9%\*\* (212 of 1,013 claims) |

| Dollars denied | \*\*$170.3K\*\*, of which only \*\*$22.9K (13.5%)\*\* recovered |

| Preventable denials | \*\*82.5%\*\* (175 of 212) |

| Top denial causes | Provider not enrolled (47), payer policy review (37), coverage inactive (27) |

| Highest payer denial rate | PYR-02, 26.5% |

| Unresolved claims | 119 claims, $78.0K billed |

| Claims past the payer's timely filing limit | 9 |

| Missing-modifier rate | 8.2% of lines that required one (imaging worst at 12.5%) |



\*\*December insight:\*\* December revenue looks low, but 66 of the 81 pending claims are December claims not yet processed by payers when the data ends. It is a payment-timing effect, not lost revenue.



\*\*Recommendations:\*\* pre-visit eligibility and provider-enrolment checks (would address over half of all denials), payer-specific denial reviews for PYR-02 and PYR-04, and modifier coding training for imaging.



\---



\## Dashboard pages



| Page | What it shows |

| --- | --- |

| \*\*Executive Overview\*\* | KPIs, monthly claims by status, billed-to-paid waterfall, paid by payer, facility scorecard |

| \*\*Denial Analysis\*\* | Denial rate by payer and specialty, denials by root cause, outcome of denied claims, missing-modifier rate |

| \*\*Submission \& Workflow\*\* | Unresolved claims by age and stage, unsubmitted claims by month, facility workflow table |

| \*\*Revenue \& Reimbursement\*\* | Billed vs allowed vs paid by month, payer yield, charge vs allowed by service, payer vs patient share |



Interactive features: sidebar page navigation, Month / Facility / Payer slicers synced across all pages, click-to-filter on every chart, highlight of the worst payer and month.



| Denial Analysis | Submission \& Workflow | Revenue \& Reimbursement |

| --- | --- | --- |

| !\[Denial Analysis](images/02\_denial\_analysis.png) | !\[Submission \& Workflow](images/03\_submission\_workflow.png) | !\[Revenue \& Reimbursement](images/04\_revenue\_reimbursement.png) |



\---



\## Dataset



\*\*Source:\*\* Misata – Healthcare Claims and Denials (https://www.misata.studio/datasets/premium/claims-denials).

8 related tables covering claims, service lines, encounters, patients, payers, providers, facilities and services for calendar year 2025.



\---



\## Tools and workflow



```

Raw CSVs ──► Python (pandas) ──► MySQL ──► Power BI

&#x20;            cleaning \&          database \&   data model, DAX,

&#x20;            validation          SQL analysis  dashboard

&#x20;                   └──────── Claude (AI analytics assistant) ────────┘

```



1\. \*\*Python (pandas):\*\* loaded 8 raw CSVs, standardised column names to snake\_case, converted dates and numbers, trimmed text, ran data-quality checks, exported cleaned CSVs.

2\. \*\*MySQL:\*\* created the `rcm\_healthcare` database, loaded the 8 cleaned tables and wrote SQL analysis queries (claim volume, submission, denials by payer / provider / specialty, timely filing, facility performance, service and modifier analysis, monthly billed vs allowed).

3\. \*\*Power BI:\*\* Power Query load with a folder parameter, star-schema data model, 38 DAX measures, custom theme and page backgrounds, 4 interactive report pages.

4\. \*\*Claude (Anthropic):\*\* used throughout as an AI analytics assistant (details below).



\## AI-assisted analytics



I used \*\*Claude\*\* as an AI analyst alongside my own domain knowledge from two years as a US healthcare AR caller. The aim was to work the way a modern analytics team does: let the AI handle profiling, drafting and design at speed, and keep the business judgement, validation and final decisions with the analyst.



| Where AI added value | What it produced | How I kept it accurate |

| --- | --- | --- |

| \*\*Data profiling\*\* | Profiled every column of all 8 tables and surfaced fields I had overlooked, including `paid\_amount`, `denied\_amount` and a single clean `denial\_cause` column | Confirmed each field in the source CSVs and in MySQL |

| \*\*Finding the money leak\*\* | Traced the billed dollar from $706.6K to $165.5K paid, isolated $170.3K lost to denials, and showed 82.5% of denials were preventable | Reconciled the waterfall to the paid total to the cent; cross-checked counts against my SQL results |

| \*\*Root-cause insight\*\* | Identified provider enrolment, payer policy review and inactive coverage as the top denial drivers, and explained December's revenue dip as a payment-timing effect (pending claims), not lost money | Verified with claim-status and month-level SQL queries |

| \*\*Data modelling and DAX\*\* | Designed a star schema with single-direction relationships and drafted the 38 measures | Tested every KPI in Power BI against expected values before publishing |

| \*\*Dashboard design\*\* | Proposed the page structure, layout grid, colour system, custom theme and page background designs | Reviewed and adjusted the layout and visuals in Power BI Desktop |



\*\*What this shows:\*\* I can use an AI agent productively on a real business problem: giving it clear context, directing it toward the questions that matter, challenging its output, and validating every number before it reaches a stakeholder.



\## Data model



Star schema with `claims` at the centre. All relationships are many-to-one with single-direction filtering.



!\[Data model](images/data\_model.png)



| Table | Rows | Grain |

| --- | --- | --- |

| claims | 1,013 | one claim |

| claim\_lines | 1,858 | one service line |

| encounters | 1,013 | one patient visit |

| facilities | 8 | one facility |

| payers | 10 | one payer |

| providers | 140 | one provider |

| patients | 200 | one patient |

| services | 36 | one service type |

| Dates | 365 | one day (2025) |



\## Sample DAX measures



```DAX

Claim Denial Rate = DIVIDE ( \[Denied Claims], \[Total Claims] )



Preventable Denial Rate = DIVIDE ( \[Preventable Denials], \[Denied Claims] )



Payer Yield = DIVIDE ( \[Paid Amount], \[Billed Amount] )



Avg Days to Payment =

CALCULATE ( AVERAGE ( claims\[days\_to\_remit] ), claims\[claim\_status] = "paid" )



Claims Beyond Timely Filing =

CALCULATE ( \[Total Claims], claims\[Beyond Timely Filing] = TRUE () )

```



\*\*Claim level vs line level:\*\* the 20.9% claim denial rate counts whole claims (212 of 1,013). The 2.2% line denial rate counts individual services (41 of 1,858). Both are shown, clearly labelled, because they answer different questions.



\---



\## Repository structure



```

├── README.md

├── data/        cleaned CSV files (8 tables)

├── python/      data cleaning notebook / script

├── sql/         MySQL schema and analysis queries

├── powerbi/     RCM Revenue Cycle Dashboard.pbix

└── images/      dashboard screenshots and data model

```



\## How to open the dashboard



1\. Install \[Power BI Desktop](https://www.microsoft.com/power-bi/desktop) (free, Windows).

2\. Download `powerbi/RCM Revenue Cycle Dashboard.pbix` and open it.

3\. To refresh from the CSVs: \*\*Home > Transform data > Edit parameters > DataFolder\*\*, point it to your local `data` folder (ending with `\\`), then \*\*Refresh\*\*.



\---



\## Author



\*\*Manoj Prabakar C N\*\* – Chennai, India

Former AR Caller (US healthcare revenue cycle), now building data analytics projects in Python, SQL and Power BI.



Email: manojprabakarcn@gmail.com

