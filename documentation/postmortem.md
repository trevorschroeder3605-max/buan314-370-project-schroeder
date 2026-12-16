# Postmortem: the AI assistant as a partner (Part 13)

Written by Trevor, in his own words, after the reports are finished and before recording. Ratings: strong partner · useful with supervision · left more to be desired.

## Task table

*Ratings by Trevor. Evidence: entry numbers and dates from documentation/prompt_log.md.*

| Task | Rating | Evidence (moment from the prompt log) | What I had to supply or catch |
| --- | --- | --- | --- |
| Brainstorming research questions | Strong partner | #7–9 (2026-11-18): first ideas (single-bid contracts, Commodity Flow Survey) had no clear buyer; I asked "ya but what problem is this solving" and it agreed; on "more ideas please. i want it to be a very real problem" it proposed EIA-923, which became the project. | The procurement focus, and pushing back until there was a real buyer behind the data. |
| Refining the problem statements | Strong partner | #10 (11-18) drafted statements; #27–29 (11-30, 12-02) recommended the "what drives the price" framing, which I adopted; final statements rewritten in my own words (#72, 12-16). | Choosing the framing and writing the final three statements myself. |
| Searching for data | Strong partner | #2 (11-16): its downloads were blocked, so it checked publishers' pages and found two dead ends (USAID site offline, California data only 2012–2015); #9 (11-18) found EIA-923. | Downloading the EIA spreadsheets myself (#15). |
| Checking data viability | Strong partner | #13 (2026-11-23): it searched all 38 pages of the instructions and found no rule against using one year; #26 (11-30): asked to find the license, it found EIA's public-domain page and the scorecard's License check became a pass. | Asking whether one year was allowed and asking it to find the license; deciding on 2024 only. |
| Collecting data and recording provenance | Strong partner | #37 (2026-12-02): it found the file address and both release dates and wrote 01_get_data.R, which checks every file's checksum (all 3 matched); #40 it resolved the three UNVERIFIED items by searching my Downloads. | Running the script line by line (#38) and pointing it to where I had downloaded the files. |
| Cleaning and preprocessing | Strong partner | #43 (12-02): the audit found 84 exact copies and 574 contract dates not in MMYY form; #45 I told it to decide by the professor's rules (it changed P3 to keep the row); #47 the script stopped (675 vs 676 supplier changes) and I said "error figure out what went wrong". | Telling it to follow the course rules for every cleaning decision; reporting the error. |
| Building the codebook | Useful with supervision | #49 (12-02): after the codebook ran, it found two errors in its own codebook (a wrong label on contract_exp_mmyy; 1 row rounding to 0.0% missing) and fixed them; #50 all 31 validation tests passed. | Running the scripts and sending the results back. |
| Exploratory analysis | Useful with supervision | #52 (12-02): I wrote my own expectations for each question before any results; #59 I asked to "run the code myself and check it" and ran Q12 in RStudio (0 of 28 pairs changed). | My expectations before seeing results; checking Q12 myself. |
| Prototyping the visualizations | Strong partner | #61 (12-07): it found stray scratch commands saved into two scripts and restored them; #62 I picked which interactions to try and it fixed fig01, fig02 and fig06; #71 I left the figure titles to it. | Choosing which interactions to test; deciding which figures were interactive. |
| The interactive HTML report | Left more to be desired | #63 (2026-12-07): I said "okay thats good" and it took that as keeping all three tried interactions, including fig05, which the trials had shown adds little; I had to choose fig09 as the third interactive figure (#64), and the page itself was not built until the last day (#74–77). | Choosing fig09, keeping all 5,127 dots, and picking the explorer controls. |
| Regression models | Useful with supervision | #65 (12-07): I said "do number 1 for me" and it chose the predictors, keeping every transport category, including Other water with 2 rows (slope +6.94, flagged under 30 rows). | My expected direction for each slope before fitting; later, seeing that the small groups should have been dropped. |
| Version control and GitHub | Left more to be desired | #34 (12-02): it caught that Git was set up with a placeholder email before the first commit; #55 Push was greyed out because an old window was open; #75 (12-16) it couldn't push from its own shell. | Making the GitHub account and token; clicking Push myself. |
| The replication package | Left more to be desired | #66–67 (2026-12-07): the fresh-copy test it wrote first passed 55/55 even though the downloaded copy already held the outputs, so it would have passed if nothing was rebuilt; the test had to be rewritten and rerun (#68: 49 outputs removed, 55/55). | Running both fresh-copy tests on my Mac. |
| The static report in LaTeX | Useful with supervision | #69 (12-07) skeleton with boxes for my text; #72 (12-16) my workbook text went in, compiled with no errors; #77 I compiled it in Overleaf myself. | All the report text in my own words; compiling in Overleaf. |
| Preparing the presentation | N/A (not required) | #78 (12-16): the presentation was dropped for me, so there is no record. | n/a |

## Six short answers (500–800 words total)

*Written by Trevor without the assistant (2026-12-16).*

**1. Where was the assistant the strongest partner, and what about that task made it so?**

The assistant was pretty good at actually documenting and helping me clean the data, as well as actually helping me find the data. I'm going into procurement, so I wanted to do a project that was surrounded by procurement, but I was having a really hard time figuring out the exact problem, the answer that fit data that I could use for this course. It was able to obviously help me do that with its extensive research capabilities. Once I found the data, it helped me filter the data to solve my problem better. I originally had 36,000 rows, and it brought it down to about 5,000. And the assistant was really helpful in finding problems that I would probably not be able to find if I just was scrolling through the rows. For example, 574 of the contract dates were stored improperly because they had a 0 in front of them and they were automatically dropped. AI was able to find this, so we didn't lose that data. It was also able to find me 84 of the rows that were copied. Overall, I think it was very accurate with data cleansing and organization.

**2. Where did it leave the most to be desired, and what did that cost you?**

The AI left the most to be desired would probably be when picking the actual model predictors. I originally asked it to pick the models that it thinks would be the best fit. Which actually resulted in it end up keeping every single transport category, which included other water that had only 2 rows in it and other mistakes. This resulted in giving Model 1 a inaccurate slope. Of 6.94 per MMBTU for the category other water, based on only using 2 of the rows. This cost me time trying to explain the small groups when I should have just dropped them from the beginning.

**3. One mistake you caught, and how. One you nearly missed.**

One mistake that I caught is when I ran a prompt to help organize and clean some of the data, it ended up deleting a bunch of valuable rows just because there was a 0 in front of the date. Even though it identified it, it just went ahead and deleted it. I fixed this by telling it not to delete them, but rather just delete the zeros and keep the dates as it is. One thing that I nearly missed that my AI did was, for some reason, it ended up trying to morph 2 of the transportation groups together. And I didn't realize this because it labeled it as a rail ship. And for some reason, I thought that was a name of just a rail line. But rather, it was morphing the barge and the rail together. But I caught this and told it to separate it.

**4. One early prompt and one late prompt for similar tasks. What changed in how you ask?**

Originally, I would ask it to just write up code that I could copy and paste into R, but I really wasn't understanding what was happening. Later on, I would adjust these prompts by telling it not to explain every detail of the code, but a basis of what it was trying to do. This kind of helped me understand the direction it was heading and why it was doing what it was doing.

**5. Which part could you now do without an assistant? Which part could you not?**

I think the part that I could do without an assistant would be writing up all the answers for the descriptive and predictive metrics and writing up summaries of what all the charts mean. One thing I think I would have a really hard time struggling with would be all the RStudio coding. And cleaning the data without an assistant would be difficult, especially trying to find errors.

**6. In three sentences, what would you tell a student starting this project next term?**

I would tell a future student to become very familiar with GitHub and how it actually works, as I didn't really understand what it was before this, but now I do, so you can kind of find the errors before they happen. Another thing I would tell a student would be to not just let Claude run unlimited code, as it will try to do things differently than what the professor wants, and this can become confusing in the future if you're trying to figure out why it made a mistake. And another thing, while working with AI assistants, make sure you are making every major decision.
