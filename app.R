library(shiny)

test_performance <- function(sens,spec,prev,n = 1000){
  diseased <- n * prev
  healthy <- n - diseased
  tp <- diseased * sens
  fn <- diseased - tp
  tn <- healthy * spec
  fp <- healthy - tn
  c(TP = tp, FP= fp, TN = tn, FN = fn, PPV = tp/ (tp +fp), NPV = tn / (tn + fn))
}

ui <- fluidPage(
  titlePanel("Diagnostic Test Performance Explorer"),
  sidebarLayout(
    sidebarPanel(
      sliderInput("sens", "Sensitivity",
                  min = 0.5, max = 1, value = 0.9, step = 0.01),
      sliderInput("spec", "Specificity",
                  min = 0.5, max = 1, value = 0.95, step = 0.01),
      sliderInput("prev", "Prevalence",
                  min = 0.001, max = 0.5, value = 0.02, step = 0.001),
      numericInput("n", "Number of people screened",
                   value = 1000, min = 100, step = 100)
    ),
    mainPanel(
      h4("Expected results"),
      tableOutput("table_2x2"),
      textOutput("ppv_text"),
      textOutput("npv_text"),
      uiOutput("explanation"),
      plotOutput("ppv_plot"),
      p(em("Built by Gabrielle Antonova with R Shiny"))
    )
  )
)

server <- function(input, output) {
  
  results <- reactive({
    test_performance(sens = input$sens, spec = input$spec,
                     prev = input$prev, n = input$n)
  })
  
  output$table_2x2 <- renderTable({
    r <- results()
    data.frame(
      "Test result" = c("Positive", "Negative", "Total"),
      "Disease present" = c(r["TP"], r["FN"], r["TP"] + r["FN"]),
      "Disease absent" = c(r["FP"], r["TN"], r["FP"] + r["TN"]),
      "Total" = c(r["TP"] + r["FP"], r["FN"] + r["TN"], input$n),
      check.names = FALSE
    )
  }, digits = 0)
  
  output$ppv_text <- renderText({
    paste("PPV:", paste0(round(results()["PPV"] * 100, 1),"%"))
  })
  output$npv_text <- renderText({
    paste("NPV:", paste0(round(results()["NPV"] * 100, 1),"%"))
  })
  output$explanation <- renderUI({
    r <- results()
    ppv_per100 <- round(r["PPV"] * 100)
    npv_per100 <- round(r["NPV"] * 100, 1)
    
    if (r["PPV"] < 0.5) {
      ppv_message <- "Most positive results here are false alarms. Healthy people far outnumber sick people at this prevalence, so even a small false-positive rate produces more false positives than true positives. A positive screen should be confirmed with a second, more specific test."
    } else {
      ppv_message <- "Most positive results here are true positives. The disease is
        common enough that true positives outnumber the false alarms coming from
        healthy people."
    }
    
    if (r["NPV"] < 0.95) { 
      npv_message <- "A negative result is less reassuring here: with more people sick, more of them are missed by the test."
    } else { 
      npv_message <- "A negative result is very reassuring at this prevalence."
    }
    
    tagList(
      h4("What this means"),
      p(paste0("Of every 100 people who test positive, about ", ppv_per100," actually have the disease and ", 100 - ppv_per100, " do not.")),
      p(paste0("Of every 100 people who test negative, about ", npv_per100, " are truly disease-free.")),
      p(ppv_message),
      p(npv_message)
    )
  })
  
  output$ppv_plot <- renderPlot({
    prev_range <- seq(0.001, 0.5, by = 0.001)
    ppv_curve <- (input$sens * prev_range) /
                 (input$sens * prev_range + (1 - input$spec) * (1 - prev_range))
    npv_curve <- (input$spec * (1 - prev_range)) /
                 (input$spec * (1 - prev_range) + (1 - input$sens) * prev_range)
  
    plot (prev_range, ppv_curve, type = "l", ylim = c(0,1),
          lwd = 2, col = "steelblue",
          xlab = "Prevalence", ylab = "Predictive value",
          main = "How PPV and NPV change with prevalence")
    lines(prev_range, npv_curve,
          lwd = 2, col = "forestgreen")
    points(input$prev, results()["NPV"], pch = 19, cex = 1.8, col = "forestgreen")
    abline(v = input$prev, lty = 2, col = "grey50")
    points(input$prev, results()["PPV"], pch = 19, cex = 1.8, col = "steelblue")
    legend("bottomright", legend = c("PPV", "NPV"),
           col= c("steelblue", "forestgreen"), lwd = 2, bty = "n")
  })
}

shinyApp(ui,server)