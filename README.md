# Red-sea-shipping-crisis
How the Red Sea attacks diverted shipping from Suez to the Cape. Analysis in R.

# Red Sea crisis and the Suez Canal

After the Houthi attacks started in November 2023, a lot of ships stopped using
the Red Sea and went around Africa instead. I wanted to see how big the shift
was and roughly how much it cost Egypt in canal revenue.

## Data

Daily transit data for the Suez Canal, the Bab el-Mandeb Strait and the Cape of
Good Hope from IMF PortWatch. For revenue I used the Suez Canal Authority's
FY2022/23 figure (about USD 9.4bn) to get an average toll.

## What I did

I compared traffic before and after 19 November 2023 and ran a simple regression
of daily Suez transits on a post-crisis dummy. To estimate lost revenue, I took
the tonnage missing each day compared to the 2023 average and multiplied it by
the average toll per ton.

## Results

Between November 2023 and the end of 2024, daily Suez transits were about 42%
below their pre-crisis level, while traffic around the Cape went up by about 70%,
so ships were rerouted rather than trade disappearing. Ro-Ro ships fell the most
(about 75%), followed by container ships (about 52%).

Egypt lost an estimated USD 5bn+ a year in canal revenue, or around USD 16bn in
total since November 2023. The loss is larger than the 42% drop in transits
suggests, because the ships that left were bigger than average and tolls depend
on size.

Suez vs Cape, daily transits:
![](figures/fig1_suez_vs_cape.png)

All three chokepoints, indexed to the 2023 pre-crisis average:
![](figures/fig2_chokepoints_index.png)

Change at Suez by vessel type:
![](figures/fig3_suez_by_type.png)

Number of vessels vs tonnage at Suez:
![](figures/fig4_suez_vessels_tonnage.png)

Cumulative lost revenue:
![](figures/fig5_suez_cumulative_loss.png)

## Caveats

This is a before/after comparison, so it assumes traffic would have stayed at
its 2023 level without the attacks. Tolls also depend on more than tonnage, so
the revenue figure is an order of magnitude, not an exact number.

## Files

`01_data.R` downloads the data and runs the analysis.
`02_figures.R` makes the charts.
