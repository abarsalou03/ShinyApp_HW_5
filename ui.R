library(shiny)
library(bslib)
library(ggplot2)

df_pizza <- gt::pizzaplace |>
  dplyr::mutate(date_sold = as.Date(date)) |>
  dplyr::select(-c(date, time))

plot_revenue_by_timeframe <- function(
    df,
    timeframe,
    primary_color = "#007bc2"
) {
  
  if (!(timeframe %in% c("month", "quarter", "week"))) {
    cli::cli_abort("Unsupported timeframe")
  }
  
  if (timeframe == "month") fn_aggregate <- lubridate::month
  if (timeframe == "quarter") fn_aggregate <- lubridate::quarter
  if (timeframe == "week") fn_aggregate <- lubridate::week
  
  df |>
    dplyr::mutate(timeframe = fn_aggregate(date_sold)) |>
    dplyr::summarise(
      price = sum(price),
      .by = timeframe
    ) |>
    ggplot(aes(x = timeframe, y = price)) +
    geom_col(fill = primary_color) +
    labs(x = NULL, y = NULL) +
    scale_y_continuous(labels = scales::label_dollar()) +
    theme_minimal(base_size = 24) +
    theme(
      panel.grid.major.x = element_blank(),
      panel.grid.minor = element_blank()
    )
}

ui <- bslib::page_navbar(
  title = "Pizza Dashboard",
  fillable = TRUE,
  header = shinyWidgets::useSweetAlert(),
  
  # ----------- Stats Tab -----------
  bslib::nav_panel(
    "Stats",
    
    bslib::page_sidebar(
      fillable = TRUE,
      
      sidebar = sidebar(
        sliderInput(
          "slider_timepoint",
          "Timeframe",
          min = min(df_pizza$date_sold),
          max = max(df_pizza$date_sold),
          value = range(df_pizza$date_sold)
        ),
        
        selectInput(
          "timeframe_choice",
          "Aggregate by",
          choices = c("month", "week", "quarter"),
          selected = "month"
        )
      ),
      
      bslib::layout_column_wrap(
        bslib::value_box(
          "Pizzas sold",
          value = textOutput("nmbr_pizzas_sold", inline = TRUE),
          showcase = shiny::icon("pizza-slice")
        ),
        bslib::value_box(
          "Revenue generated",
          value = textOutput("revenue_generated", inline = TRUE),
          showcase = shiny::icon("sack-dollar")
        ),
        fill = FALSE
      ),
      
      bslib::card(
        fill = TRUE,
        full_screen = TRUE,
        bslib::card_header("Revenue Plot"),
        bslib::card_body(
          plotOutput("plot_by_timeframe", height = "600px")
        )
      )
    )
  ),
  
  # ----------- Summary Table Tab -----------
  bslib::nav_panel(
    "Summary Table",
    
    bslib::card(
      full_screen = TRUE,
      bslib::card_header("Monthly Revenue Summary"),
      bslib::card_body(
        gt::gt_output("pizza_table")
      )
    )
  )
)

server <- function(input, output, session) {
  
  df_filtered_pizza <- reactive({
    df_pizza |>
      dplyr::filter(
        date_sold >= input$slider_timepoint[1],
        date_sold <= input$slider_timepoint[2]
      )
  })
  
  output$nmbr_pizzas_sold <- renderText({
    scales::comma(nrow(df_filtered_pizza()))
  })
  
  output$revenue_generated <- renderText({
    df_filtered_pizza() |>
      dplyr::summarise(revenue = sum(price, na.rm = TRUE)) |>
      dplyr::pull(revenue) |>
      scales::dollar()
  })
  
  output$plot_by_timeframe <- renderPlot({
    req(df_filtered_pizza())
    plot_revenue_by_timeframe(df_filtered_pizza(), input$timeframe_choice)
  })
  
  output$pizza_table <- gt::render_gt({
    req(df_filtered_pizza())
    df_filtered_pizza() |>
      dplyr::mutate(month = format(date_sold, "%Y-%m")) |>
      dplyr::summarise(
        orders = dplyr::n(),
        revenue = sum(price, na.rm = TRUE),
        .by = month
      ) |>
      dplyr::arrange(desc(revenue)) |>
      gt::gt() |>
      gt::fmt_currency(columns = revenue) |>
      gt::fmt_number(columns = orders, decimals = 0)
  })
}

shinyApp(ui, server)