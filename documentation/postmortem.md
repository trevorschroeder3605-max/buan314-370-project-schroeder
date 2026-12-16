# Postmortem: the AI assistant as a partner (Part 13)

Written by Trevor, in his own words, after the reports are finished and before recording. Ratings: strong partner · useful with supervision · left more to be desired.

## Task table

| Task | Rating | Evidence (moment from the prompt log) | What I had to supply or catch |
| --- | --- | --- | --- |
| Brainstorming research questions | | | |
| Refining the problem statements | | | |
| Searching for data | | | |
| Checking data viability | | | |
| Collecting data and recording provenance | | | |
| Cleaning and preprocessing | | | |
| Building the codebook | | | |
| Exploratory analysis | | | |
| Prototyping the visualizations | | | |
| The interactive HTML report | | | |
| Regression models | | | |
| Version control and GitHub | | | |
| The replication package | | | |
| The static report in LaTeX | | | |
| Preparing the presentation | | | |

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
