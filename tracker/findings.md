# Findings

A finding is a sentence with a number and a comparison, plus the count behind it. The assistant fills the number columns; Trevor writes the "in my words" column.

| # | Sub-question | Result (numbers) | Count (n) | Source table | Figure | In my words | In report? | In slides? |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |

## R screen (2026-11-30, Prompt 2.3, read only; source: scratch/part2_screen_output.txt)

- Matches the 2026-11-23 Python check on every number below.
- Cost ($/MMBtu): min 0.00, Q1 1.84, median 2.35, mean 2.73, Q3 3.33, max 24.12 (n = 5,128).
- Average cost by moisture fifth (n ≈ 1,025 each): 3.68, 3.27, 2.70, 2.10, 1.90.
- Share above monthly median by moisture fifth: 0.84, 0.68, 0.53, 0.28, 0.17.
- Heat content vs. moisture correlation: −0.96.
- Coal rank: BIT 2,520 · SUB 2,496 · LIG 93 · RC 11 · WC 8.

## Preliminary screen (2026-11-23, read only, Python quick check)

- Coal receipts at regulated utility plants, 2024: 5,128 rows, all with a numeric cost.
- Cost (cents per MMBtu): median 235.2, mean 273.0, min 0, max 2,412.4.
- Correlation with cost: moisture −0.56, heat content 0.52, ash 0.41, sulfur 0.22, quantity −0.17, spot purchase −0.02.
- Purchase types: contract 4,573, spot 505, new contract 50.
- Primary transport: rail 3,568, river 1,070, truck 350, conveyor 118.
