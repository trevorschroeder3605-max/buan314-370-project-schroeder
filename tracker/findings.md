# Findings

A finding is a sentence with a number and a comparison, plus the count behind it. The assistant fills the number columns; Trevor writes the "in my words" column.

| # | Sub-question | Result (numbers) | Count (n) | Source table | Figure | In my words | In report? | In slides? |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Price and quality distributions | Cost median $2.35 (Q1 1.84, Q3 3.33), mean 2.73, max 24.12; 347 above $5, 3 above $10. Heat median 18.7 (mean 20.5); moisture median 19.8; ash 7.5; sulfur 0.57 (mean 1.29) | 5,127 costs | output/tables/q01_distributions.csv | | | | |
| 2 | Price vs. quality | Correlation with cost: moisture -0.563 (n 5,115), heat 0.521, ash 0.405, sulfur 0.223 (n 5,127). Median cost driest fifth $3.59 vs wettest $1.72; lowest-heat fifth $1.74 vs highest $3.55; lowest-ash fifth $1.99 vs highest $3.50; sulfur fifths 2.04, 1.88, 3.12, 3.33, 2.53 | ~1,025 per fifth | q02_price_by_quality_fifths.csv, q02_correlations.csv | | | | |
| 3 | Price by coal type | Median: Bituminous $3.21 (n 2,520), Other coal $2.99 (n 19, flagged), Lignite $2.07 (n 93), Subbituminous $1.96 (n 2,495). IQR: Bituminous 1.82, Subbituminous 0.75 | 5,127 | q03_price_by_coal_type.csv | | | | |
| 4 | Contract vs. spot | Median: Contract $2.37 (n 4,623), Spot $2.20 (n 504); spot minus contract -$0.17 median, -$0.08 mean. IQR: Contract 1.41, Spot 2.20; SD 1.29 both | 5,127 | q04_price_by_purchase_group.csv | | | | |
| 5 | Contract vs. spot within coal type | Bituminous: Contract $3.15 (n 2,257) vs Spot $3.57 (n 263). Subbituminous: Contract $2.02 (n 2,254) vs Spot $1.58 (n 241). Lignite and Other coal: no spot deliveries. IQR Bit: C 1.86 / S 1.75; Sub: C 0.74 / S 0.39 | 5,127 | q05_price_by_coal_type_and_purchase_group.csv | | | | |
| 6 | Price by transport mode | Median: conveyor $1.67 (n 118), rail $2.27 (n 3,567), river $2.54 (n 1,070), truck $3.52 (n 350); flagged: not reported $3.06 (11), tidewater $4.01 (9), other water $10.57 (2) | 5,127 | q06_price_by_transport_mode.csv | | | | |
| 7 | Coal type by transport mode | Subbituminous: rail 96.5% (2,409 of 2,496). Bituminous: rail 45.0%, river 42.5%, truck 11.2%. Lignite: truck 48.4%, rail 25.8%, conveyor 25.8% (n 93). Conveyor total 118 of 5,128 | 5,128 | q07_coal_type_by_transport_mode.csv | | | | |
| 8 | Price by supplier (26 suppliers with 30+ deliveries) | Highest median: Pocahontas Sales & Logistics $6.69 (n 32, bituminous); lowest: Buckskin $1.58 (n 73, subbituminous). Top 9 by median all 100% bituminous | 26 of 124 suppliers | q08_price_by_supplier.csv | | | | |
| 9 | Price by month | All coal monthly median from $2.48 (April, n 410) down to $2.27 (October, n 422); January $2.40, December $2.31 | 401-469 per month | q09_price_by_month.csv | | | | |
| 10 | Price by plant state | Highest medians (30+ rows): NV $4.62 (36), NC $4.53 (235), SC $3.96 (227). Lowest: WY $1.22 (163), NE $1.34 (197), KS $1.58 (149). Flagged under 30: VA, AK, NM, SD | 33 states | q10_price_by_state.csv | | | | |
| 11 | Unusual values | Overall median $2.352 all rows vs $2.346 with one copy per pair vs $2.346 both removed; Bituminous median 3.206 vs 3.234; cost-heat correlation 0.521 vs 0.542 without the 3 over $10; cost-moisture -0.563 vs -0.585 | 5,083-5,128 | q11_sensitivity.csv | | | | |
| 12 | Correlation matrix (all 12 numeric variables, Prompt 6.4) | With cost: moisture -0.56, heat 0.52, ash 0.41, over-$10 flag 0.23, sulfur 0.22, quantity -0.17, months to expiration -0.07, month -0.05, exact-copy flag 0.03, spot -0.02. With above-median: cost 0.70, moisture -0.53, heat 0.48, ash 0.39, sulfur 0.27. Heat vs moisture -0.96; moisture vs sulfur -0.73; heat vs sulfur 0.71; moisture vs ash -0.62. Spot vs months to expiration not computable (every row with a contract date is a contract). 18 pairs at 0.2 or more. Change since Prompt 2.3: largest 0.004, none above 0.05 | 4,607-5,128 pairwise (4,607 complete) | q12_correlation_matrix.csv, q12_correlation_n.csv, q12_pairs_at_least_0.2.csv, q12_change_since_prompt_2.3.csv | output/figures/q12_correlation_heatmap.png | | | |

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
