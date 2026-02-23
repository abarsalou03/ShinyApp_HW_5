# Quick Reference

This serves as a quick reference for the Shiny App. It is a collection of bulleted lists to inform the user of important components, variable names, and reactive values, as well as how they interact.

[Shiny Gallery for Quick Reference](https://shiny.posit.co/r/gallery/)

### Layout description

This is a Navbar app with 2 tabs. One of the tabs being the 'Stats tab' that contains a left sidebar + main content area. The sidebar contains filters (date range slider + aggregation drop down) and the main area shows 2 value boxes + 1 revenue bar plot. The other tab is the 'Summary Table tab' that contains one full-width card containing a gt summary table. 

### Inputs

> sliderInput \| **slider_timepoint** \| Controls date range filtering
(min, max, and value derived from dataset)

> selectInput \| **timeframe_choice** \| Aggregation level (Choices: "month", "week", "quarter")

### Outputs

> textOutput \| **nmbr_pizzas_sold** \| slider_timepoint 

> textOutput \| **revenue_generated** \| slider_timepoint 

> plotOutput \| **plot_by_timeframe** \| slider_timepoint, timeframe_choice 

> gt_Output \| **pizza_table** \| slider_timepoint 

### Reactive components and Server

> reactive() \| **df_filtered_pizza** \| slider_timepoint

> renderText() \| **nmbr_pizza_sold** \| df_filtered_pizza()

> renderText() \| **revenue_generated** \| df_filtered_pizza()

> renderPlot() \| **plot_by_timeframe** \| df_filtered_pizza() and timeframe_choice

> render_gt() \| **pizza_table** \| df_filtered_pizza()


### Functions and Set up

> **plot_revenue_by_timeframe** \| df, timeframe, primary_color \| Purpose: Validates timeframe, Aggregates revenue using lubridate, Returns a ggplot2 bar chart

> **df_pizza** \| (data preparation) \| Purpose: Converts date → date_sold, Removes unnecessary columns, Provides cleaned dataset for filtering