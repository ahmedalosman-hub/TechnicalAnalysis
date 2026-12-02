# BDA400 - Assignment 6
# Technical Analysis Dashboard using R Shiny

# 1. Load required packages
library(shiny)
library(quantmod)
library(TTR)
library(ggplot2)
library(plotly)
library(DT)

# 2. Define portfolio
stock_symbols <- c("AAPL", "MSFT", "NVDA")

# 3. Define user interface
ui <- fluidPage(
  
  titlePanel("Stock Portfolio - Technical Analysis Dashboard"),
  
  sidebarLayout(
    
    sidebarPanel(
      
      selectInput(
        "symbol",
        "Select Stock:",
        choices = stock_symbols,
        selected = "AAPL"
      ),
      
      dateRangeInput(
        "date_range",
        "Select Date Range:",
        start = Sys.Date() - 365,
        end = Sys.Date()
      ),
      
      selectInput(
        "time_frame",
        "Select Time Frame:",
        choices = c("Daily", "Weekly", "Monthly"),
        selected = "Daily"
      ),
      selectInput(
        "chart_type",
        "Chart Type:",
        choices = c("Line Chart", "Area Chart", "Candlestick")
      ),
      
      checkboxGroupInput(
        "indicators",
        "Technical Indicators:",
        choices = c(
          "Moving Average",
          "RSI",
          "MACD"
        ),
        selected = "Moving Average"
      )
    ),
    
    mainPanel(
      
      plotlyOutput("stock_chart"),
      
      plotOutput("rsi_chart"),
      
      plotOutput("macd_chart"),
      
      DTOutput("signals_table")
    )
  )
)

# 4. Server: Load and analyze stock data

server <- function(input, output, session) {
  
  stock_data <- reactive({
    
    req(input$symbol, input$date_range)
    
    validate(
      need(input$date_range[1] < input$date_range[2],
           "Please select a valid date range.")
    )
    
    tryCatch({
      
      raw_data <- getSymbols(
        input$symbol,
        src = "yahoo",
        from = input$date_range[1],
        to = input$date_range[2] + 1,
        auto.assign = FALSE
      )
      
      validate(
        need(NROW(raw_data) > 30,
             "Not enough stock data for technical analysis.")
      )
      
      if (input$time_frame == "Weekly") {
        raw_data <- xts::to.weekly(raw_data)
      }
      
      if (input$time_frame == "Monthly") {
        raw_data <- xts::to.monthly(raw_data)
      }
      
      raw_data
      
    }, error = function(e) {
      validate(need(FALSE, paste("Data error:", e$message)))
    })
  })
  
  
  analyzed_data <- reactive({
    
    data <- stock_data()
    
    close_price <- Cl(data)
    
    result <- data.frame(
      Date = as.Date(index(data)),
      Open = as.numeric(Op(data)),
      High = as.numeric(Hi(data)),
      Low = as.numeric(Lo(data)),
      Close = as.numeric(close_price)
    )
    
    result$Moving_Average <- as.numeric(SMA(close_price, n = 20))
    
    result$RSI <- as.numeric(RSI(close_price, n = 14))
    
    macd_values <- MACD(
      close_price,
      nFast = 12,
      nSlow = 26,
      nSig = 9
    )
    
    result$MACD <- as.numeric(macd_values[, 1])
    result$Signal_Line <- as.numeric(macd_values[, 2])
    
    result$Trading_Signal <- "Hold"
    
    buy_signal <- c(
      FALSE,
      diff(as.integer(result$MACD > result$Signal_Line)) > 0
    )
    
    sell_signal <- c(
      FALSE,
      diff(as.integer(result$MACD < result$Signal_Line)) > 0
    )
    
    buy_signal[is.na(buy_signal)] <- FALSE
    sell_signal[is.na(sell_signal)] <- FALSE
    
    result$Trading_Signal[
      buy_signal & !is.na(result$RSI) & result$RSI < 70
    ] <- "Buy"
    
    result$Trading_Signal[
      sell_signal & !is.na(result$RSI) & result$RSI > 30
    ] <- "Sell"
    
    result
  })
  
  
  # 5. Interactive stock price chart
  
  output$stock_chart <- renderPlotly({
    
    data <- analyzed_data()
    
    if (input$chart_type == "Candlestick") {
      
      p <- plot_ly(
        data,
        x = ~Date,
        type = "candlestick",
        open = ~Open,
        high = ~High,
        low = ~Low,
        close = ~Close,
        name = input$symbol
      )
      
    } else {
      
      p <- ggplot(data, aes(x = Date, y = Close)) +
        geom_line(color = "steelblue") +
        labs(
          title = paste(input$symbol, "Stock Price"),
          x = "Date",
          y = "Closing Price (USD)"
        ) +
        theme_minimal()
      
      if (input$chart_type == "Area Chart") {
        p <- ggplot(data, aes(x = Date, y = Close)) +
          geom_area(fill = "lightblue", alpha = 0.6) +
          labs(
            title = paste(input$symbol, "Stock Price"),
            x = "Date",
            y = "Closing Price (USD)"
          ) +
          theme_minimal()
      }
      
      p <- ggplotly(p)
    }
    
    if ("Moving Average" %in% input$indicators) {
      
      p <- add_lines(
        p,
        x = data$Date,
        y = data$Moving_Average,
        name = "20-Day Moving Average"
      )
    }
    
    buy_points <- data[data$Trading_Signal == "Buy", ]
    
    sell_points <- data[data$Trading_Signal == "Sell", ]
    
    if (nrow(buy_points) > 0) {
      p <- add_markers(
        p,
        x = buy_points$Date,
        y = buy_points$Close,
        name = "Buy",
        marker = list(color = "green", symbol = "triangle-up")
      )
    }
    
    if (nrow(sell_points) > 0) {
      p <- add_markers(
        p,
        x = sell_points$Date,
        y = sell_points$Close,
        name = "Sell",
        marker = list(color = "red", symbol = "triangle-down")
      )
    }
    
    p
  })
  
  
  # 6. RSI chart
  
  output$rsi_chart <- renderPlot({
    
    req("RSI" %in% input$indicators)
    
    data <- analyzed_data()
    
    ggplot(data, aes(x = Date, y = RSI)) +
      geom_line(color = "purple") +
      geom_hline(yintercept = 70, linetype = "dashed",
                 color = "red") +
      geom_hline(yintercept = 30, linetype = "dashed",
                 color = "green") +
      labs(title = "Relative Strength Index (RSI)",
           x = "Date", y = "RSI") +
      theme_minimal()
    
  })
  
  
  # 7. MACD chart
  
  output$macd_chart <- renderPlot({
    
    req("MACD" %in% input$indicators)
    
    data <- analyzed_data()
    
    ggplot(data, aes(x = Date)) +
      geom_line(aes(y = MACD, color = "MACD")) +
      geom_line(aes(y = Signal_Line, color = "Signal Line")) +
      labs(title = "MACD Indicator",
           x = "Date", y = "Value") +
      theme_minimal()
    
  })
  
  
  # 8. Trading signals table
  
  output$signals_table <- renderDT({
    
    data <- analyzed_data()
    
    datatable(
      tail(
        data[, c("Date", "Close", "RSI",
                 "MACD", "Signal_Line", "Trading_Signal")],
        20
      ),
      options = list(pageLength = 10),
      rownames = FALSE
    )
    
  })
  
}

# 9. Run the Shiny application

shinyApp(ui = ui, server = server)