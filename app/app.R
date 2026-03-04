
# Auteur : @Schaphath-Madiba


#=============#
#  Packages   #
#=============#
library(shiny)
library(shinydashboard)
library(DT)
library(dplyr)
library(readr)
library(xgboost)



#=================================#
#   Chargement du modèle XGBoost  #
#=================================#
xgb_model <- xgb.load("xgb-model-version2.xgb")
features  <- readRDS("xgb-model-version2-features.rds")



#======#
#  UI  #
#======#
ui <- dashboardPage(
  skin = "black",
  
  dashboardHeader(
    title = tags$span(
      tags$img(src = "https://img.icons8.com/fluency/24/artificial-intelligence.png", style = "margin-right:8px; vertical-align:middle;"),
      "XGBoost Churn Predictor"
    ),
    titleWidth = 280
  ),
  
  dashboardSidebar(
    width = 280,
    tags$div(
      style = "padding: 20px 15px 10px 15px;",
      tags$p("Suivez les étapes ci-dessous :", style = "color:#aaa; font-size:12px; margin-bottom:10px; letter-spacing:1px; text-transform:uppercase;")
    ),
    sidebarMenu(
      id = "tabs",
      menuItem(HTML("&nbsp;&nbsp;① &nbsp;Importation"), tabName = "import", icon = icon("upload")),
      menuItem(HTML("&nbsp;&nbsp;② &nbsp;Transformation"), tabName = "transform", icon = icon("sliders-h")),
      menuItem(HTML("&nbsp;&nbsp;③ &nbsp;Prédiction"), tabName = "predict", icon = icon("brain"))
    ),
    tags$hr(style = "border-color:#444; margin: 10px 15px;"),
    tags$div(
      style = "padding: 10px 20px; color:#666; font-size:11px;",
      tags$p("Modèle : XGBoost v2"),
      tags$p("Seuil churn : 0.5")
    )
  ),
  
  dashboardBody(
    
    # ---- CSS personnalisé ----
    tags$head(tags$style(HTML("
    
      /* ======== Imports ======== */
      @import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600&family=JetBrains+Mono:wght@400;600&display=swap');

      /* ======== Global ======== */
      body, .content-wrapper, .main-footer { background-color: #0f1117 !important; font-family: 'DM Sans', sans-serif; }
      .skin-black .main-header .logo, .skin-black .main-header .navbar { background-color: #141720 !important; border-bottom: 1px solid #2a2d3a; }
      .skin-black .main-header .logo { color: #e8eaf6 !important; font-weight: 600; letter-spacing: 0.5px; }
      .skin-black .main-sidebar { background-color: #141720 !important; border-right: 1px solid #2a2d3a; }
      .skin-black .sidebar-menu > li > a { color: #8b8fa8 !important; font-size: 13px; transition: all 0.2s; }
      .skin-black .sidebar-menu > li.active > a,
      .skin-black .sidebar-menu > li > a:hover { color: #7c83fd !important; background: rgba(124,131,253,0.08) !important; border-left: 3px solid #7c83fd !important; }
      .skin-black .sidebar-menu > li > a .fa { color: inherit !important; }

      /* ======== Boxes ======== */
      .box { background: #1a1d2e !important; border: 1px solid #2a2d3a !important; border-radius: 12px !important; box-shadow: 0 4px 24px rgba(0,0,0,0.3) !important; margin-bottom: 20px; }
      .box-header { border-bottom: 1px solid #2a2d3a !important; padding: 14px 18px !important; border-radius: 12px 12px 0 0 !important; }
      .box-title { font-size: 13px !important; font-weight: 600 !important; letter-spacing: 1px !important; text-transform: uppercase !important; color: #c5c9e8 !important; }
      .box-body { padding: 18px !important; color: #c5c9e8; }

      /* Box colors */
      .box.box-primary > .box-header { background: linear-gradient(135deg, #1e2340, #252a45) !important; border-left: 3px solid #7c83fd !important; }
      .box.box-info    > .box-header { background: linear-gradient(135deg, #1a2535, #1e2d42) !important; border-left: 3px solid #38bdf8 !important; }
      .box.box-success > .box-header { background: linear-gradient(135deg, #1a2b22, #1e3228) !important; border-left: 3px solid #34d399 !important; }
      .box.box-warning > .box-header { background: linear-gradient(135deg, #2b2415, #332b1a) !important; border-left: 3px solid #fbbf24 !important; }
      .box.box-danger  > .box-header { background: linear-gradient(135deg, #2b1a1f, #33202a) !important; border-left: 3px solid #f87171 !important; }

      /* ======== Boutons ======== */
      .btn-transform {
        background: linear-gradient(135deg, #38bdf8, #0ea5e9) !important;
        color: #0f172a !important; font-weight: 600 !important; font-size: 13px !important;
        border: none !important; border-radius: 8px !important;
        padding: 10px 28px !important; letter-spacing: 0.5px !important;
        transition: all 0.2s !important; box-shadow: 0 4px 14px rgba(56,189,248,0.35) !important;
      }
      .btn-transform:hover { transform: translateY(-1px) !important; box-shadow: 0 6px 20px rgba(56,189,248,0.5) !important; }

      .btn-predict {
        background: linear-gradient(135deg, #7c83fd, #6366f1) !important;
        color: #fff !important; font-weight: 600 !important; font-size: 13px !important;
        border: none !important; border-radius: 8px !important;
        padding: 10px 28px !important; letter-spacing: 0.5px !important;
        transition: all 0.2s !important; box-shadow: 0 4px 14px rgba(124,131,253,0.4) !important;
      }
      .btn-predict:hover { transform: translateY(-1px) !important; box-shadow: 0 6px 20px rgba(124,131,253,0.6) !important; }

      /* ======== Value Boxes ======== */
      .small-box { border-radius: 10px !important; }
      .small-box.bg-blue   { background: linear-gradient(135deg, #1e3a5f, #1e4976) !important; box-shadow: 0 4px 16px rgba(56,139,248,0.2) !important; }
      .small-box.bg-green  { background: linear-gradient(135deg, #1a3b2e, #1e4a38) !important; box-shadow: 0 4px 16px rgba(52,211,153,0.2) !important; }
      .small-box.bg-yellow { background: linear-gradient(135deg, #3b2e10, #4a3a14) !important; box-shadow: 0 4px 16px rgba(251,191,36,0.2) !important; }
      .small-box h3 { font-family: 'JetBrains Mono', monospace !important; font-weight: 600 !important; font-size: 28px !important; }
      .small-box p { font-size: 12px !important; letter-spacing: 1px !important; text-transform: uppercase; }
      .small-box .icon { opacity: 0.3 !important; }

      /* ======== DataTables ======== */
      .dataTables_wrapper { color: #c5c9e8 !important; }
      table.dataTable thead th {
        background: #1f2235 !important; color: #7c83fd !important;
        font-family: 'JetBrains Mono', monospace !important;
        font-size: 11px !important; letter-spacing: 1.2px !important;
        text-transform: uppercase !important; border-bottom: 1px solid #2a2d3a !important;
        padding: 12px 10px !important;
      }
      table.dataTable tbody tr { background: #1a1d2e !important; border-bottom: 1px solid #22253a; }
      table.dataTable tbody tr:hover { background: #21253d !important; }
      table.dataTable tbody td { color: #b0b4d0 !important; font-size: 12.5px !important; padding: 10px !important; }
      .dataTables_info, .dataTables_length label, .dataTables_filter label { color: #666 !important; font-size: 12px !important; }
      .dataTables_paginate .paginate_button { color: #666 !important; border-radius: 5px !important; }
      .dataTables_paginate .paginate_button.current { background: #7c83fd !important; color: #fff !important; border: none !important; }
      select, input[type='search'] {
        background: #0f1117 !important; color: #c5c9e8 !important;
        border: 1px solid #2a2d3a !important; border-radius: 6px !important; padding: 4px 8px !important;
      }

      /* ======== verbatimText ======== */
      pre { background: #0f1117 !important; color: #7c83fd !important; border: 1px solid #2a2d3a !important; border-radius: 8px !important; font-family: 'JetBrains Mono', monospace !important; font-size: 12px !important; padding: 14px !important; }

      /* ======== Help text ======== */
      .help-block { color: #555 !important; font-size: 12px !important; font-style: italic; }

      /* ======== Placeholder / état vide ======== */
      .empty-state {
        text-align: center; padding: 60px 20px; color: #3a3d52;
      }
      .empty-state .empty-icon { font-size: 48px; margin-bottom: 14px; }
      .empty-state p { font-size: 13px; letter-spacing: 0.5px; }

      /* ======== Badges churn dans la table ======== */
      .badge-churn    { background: rgba(248,113,113,0.15); color: #f87171; padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 600; }
      .badge-nochurn  { background: rgba(52,211,153,0.15); color: #34d399; padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 600; }

      /* ======== File input ======== */
      .btn-file { background: #1f2235 !important; color: #7c83fd !important; border: 1px solid #2a2d3a !important; border-radius: 8px !important; }
      .form-control { background: #0f1117 !important; color: #c5c9e8 !important; border: 1px solid #2a2d3a !important; border-radius: 8px !important; }

      /* ======== Scrollbar ======== */
      ::-webkit-scrollbar { width: 6px; height: 6px; }
      ::-webkit-scrollbar-track { background: #0f1117; }
      ::-webkit-scrollbar-thumb { background: #2a2d3a; border-radius: 3px; }
      ::-webkit-scrollbar-thumb:hover { background: #7c83fd; }
      
      /* ======== Section title ======== */
      .section-title {
        font-size: 11px; color: #555; letter-spacing: 2px;
        text-transform: uppercase; margin-bottom: 20px; padding-bottom: 8px;
        border-bottom: 1px solid #2a2d3a;
      }
    "))),
    
    tabItems(
      
      #=====================================================================
      # Onglet 1 : Importation
      #=====================================================================
      tabItem(tabName = "import",
              fluidRow(
                box(
                  title = "📂  Importer un fichier CSV",
                  status = "primary", solidHeader = TRUE, width = 12,
                  tags$p(class = "section-title", "Étape 1 — Source de données"),
                  fileInput("file1", NULL,
                            accept = c("text/csv", "text/comma-separated-values,text/plain"),
                            buttonLabel = tags$span(icon("folder-open"), " Parcourir"),
                            placeholder = "Aucun fichier sélectionné"),
                  helpText("Format attendu : CSV (séparateur virgule). Le fichier doit contenir les variables du modèle XGBoost.")
                )
              ),
              fluidRow(
                box(
                  title = "📊  Aperçu — 100 premières lignes",
                  status = "info", solidHeader = TRUE, width = 12,
                  uiOutput("imported_table_ui")
                )
              ),
              fluidRow(
                box(
                  title = "📋  Résumé du dataset",
                  status = "primary", solidHeader = TRUE, width = 12,
                  fluidRow(
                    valueBoxOutput("n_rows", width = 4),
                    valueBoxOutput("n_cols", width = 4),
                    valueBoxOutput("n_features_match", width = 4)
                  ),
                  br(),
                  verbatimTextOutput("data_info")
                )
              )
      ),
      
      #=====================================================================
      # Onglet 2 : Transform
      #=====================================================================
      tabItem(tabName = "transform",
              fluidRow(
                box(
                  title = "⚙️  Transformation du dataset",
                  status = "info", solidHeader = TRUE, width = 12,
                  tags$p(class = "section-title", "Étape 2 — Mise en forme XGBoost"),
                  tags$p("Cliquez sur le bouton pour aligner le dataset avec les features du modèle, convertir les types et préparer la matrice XGBoost.", style = "color:#8b8fa8; font-size:13px; margin-bottom:16px;"),
                  actionButton("transform_btn", label = tags$span(icon("sliders-h"), "  Transformer"),
                               class = "btn-transform"),
                  helpText("Aucune action n'est effectuée avant ce clic.")
                )
              ),
              fluidRow(
                box(
                  title = "✅  Dataset transformé — Format XGBoost",
                  status = "success", solidHeader = TRUE, width = 12,
                  uiOutput("transformed_table_ui")
                )
              )
      ),
      
      #===========================#
      #   Onglet 3 : Prediction   #
      #===========================#
      tabItem(tabName = "predict",
              fluidRow(
                box(
                  title = "🧠  Prédiction XGBoost",
                  status = "warning", solidHeader = TRUE, width = 12,
                  tags$p(class = "section-title", "Étape 3 — Scoring client"),
                  tags$p("Cliquez sur le bouton pour appliquer le modèle et obtenir les probabilités de churn.", style = "color:#8b8fa8; font-size:13px; margin-bottom:16px;"),
                  actionButton("predict_btn", label = tags$span(icon("brain"), "  Lancer la prédiction"),
                               class = "btn-predict"),
                  helpText("Les résultats n'apparaissent qu'après ce clic.")
                )
              ),
              fluidRow(
                box(
                  title = "📈  Résultats de prédiction",
                  status = "success", solidHeader = TRUE, width = 12,
                  uiOutput("results_table_ui")
                )
              )
      )
    )
  )
)



#===========#
#  SERVER   #
#===========#
server <- function(input, output, session) {
  
  
  #------------------#
  #  Données brutes  #
  #------------------#
  raw_data <- reactive({
    req(input$file1)
    
    df <- read_delim(
      input$file1$datapath,
      delim = ",",
      locale = locale(encoding = "UTF-8"),
      na = c("", "NA"),
      trim_ws = TRUE
    )
    
    common_cols <- intersect(names(df), features)
    if (length(common_cols) == 0) stop("Aucune colonne en commun avec le modèle XGBoost.")
    df <- df[, common_cols, drop = FALSE]
    
    for (col in names(df)) {
      if (is.factor(df[[col]]) || is.character(df[[col]])) {
        df[[col]] <- as.numeric(as.factor(df[[col]]))
      }
    }
    
    if (!all(sapply(df, is.numeric))) stop("Toutes les colonnes doivent être numériques.")
    
    names(df) <- features[match(names(df), features)]
    df
  })
  
  
  #-----------------#
  #  Onglet Import  #
  #-----------------#
  output$imported_table_ui <- renderUI({
    if (is.null(input$file1)) {
      tags$div(class = "empty-state",
               tags$div(class = "empty-icon", icon("upload")),
               tags$p("Importez un fichier CSV pour visualiser les données.")
      )
    } else {
      DTOutput("imported_table")
    }
  })
  
  output$imported_table <- renderDT({
    req(raw_data())
    datatable(head(raw_data(), 100),
              options = list(scrollX = TRUE, pageLength = 10, autoWidth = TRUE,
                             dom = 'lfrtip'),
              caption = "Aperçu : 100 premières lignes"
    )
  }, server = FALSE)
  
  
  #---------------#
  #  Value Boxes  #
  #---------------#
  output$n_rows <- renderValueBox({
    req(input$file1)
    valueBox(value = nrow(raw_data()), subtitle = "Lignes", icon = icon("database"), color = "blue")
  })
  
  output$n_cols <- renderValueBox({
    req(input$file1)
    valueBox(value = ncol(raw_data()), subtitle = "Colonnes", icon = icon("columns"), color = "green")
  })
  
  output$n_features_match <- renderValueBox({
    req(input$file1)
    n_match <- length(intersect(names(raw_data()), features))
    valueBox(value = paste0(n_match, " / ", length(features)),
             subtitle = "Features reconnues", icon = icon("check-circle"), color = "yellow")
  })
  
  
  #------------------#
  #  Info colonnes   #
  #------------------#
  output$data_info <- renderText({
    req(input$file1)
    df <- raw_data()
    types <- paste0(names(df), " [", sapply(df, class), "]")
    paste0("Variables présentes dans le fichier :\n\n", paste(types, collapse = "\n"))
  })
  
  
  #-----------------------#
  #   Onglet Transform    #
  #-----------------------#
  transformed_data <- eventReactive(input$transform_btn, {
    req(raw_data())
    raw_data()  
  }, ignoreNULL = TRUE)  
  
  output$transformed_table_ui <- renderUI({
    if (input$transform_btn == 0) {
      tags$div(class = "empty-state",
               tags$div(class = "empty-icon", icon("sliders-h")),
               tags$p("Cliquez sur « Transformer » pour afficher le dataset mis en forme.")
      )
    } else {
      DTOutput("transformed_table")
    }
  })
  
  output$transformed_table <- renderDT({
    req(transformed_data())
    datatable(transformed_data(),
              options = list(scrollX = TRUE, pageLength = 10, autoWidth = TRUE, dom = 'lfrtip'),
              caption = "Format prêt pour XGBoost"
    )
  }, server = FALSE)
  
  
  
  #-----------------------#
  #   Onglet Prediction   #
  #-----------------------#
  prediction_results <- eventReactive(input$predict_btn, {
    req(transformed_data())
    
    X <- as.matrix(transformed_data()[, features, drop = FALSE])
    pred_prob  <- predict(xgb_model, xgb.DMatrix(data = X))
    pred_class <- ifelse(pred_prob > 0.5, "1", "0")
    comment    <- ifelse(pred_prob > 0.5,
                         "Client susceptible de churner",
                         "Client peu susceptible de churner")
    
    data.frame(
      Id          = 1:nrow(X),
      Churn_Proba = round(pred_prob, 4),
      Churn_Class = pred_class,
      Commentaire = comment,
      stringsAsFactors = FALSE
    )
  }, ignoreNULL = TRUE) 
  
  output$results_table_ui <- renderUI({
    if (input$predict_btn == 0) {
      tags$div(class = "empty-state",
               tags$div(class = "empty-icon", icon("brain")),
               tags$p("Cliquez sur « Lancer la prédiction » pour afficher les résultats.")
      )
    } else {
      DTOutput("results_table")
    }
  })
  
  output$results_table <- renderDT({
    req(prediction_results())
    df <- prediction_results()
    
    # Formatage HTML des badges dans la colonne Classe
    df$Churn_Class <- ifelse(
      df$Churn_Class == "1",
      '<span class="badge-churn">Churn</span>',
      '<span class="badge-nochurn">Stable</span>'
    )
    
    datatable(df,
              escape = FALSE,
              options = list(
                scrollX = FALSE,
                autoWidth = FALSE,
                pageLength = 10,
                dom = 'lfrtip',
                columnDefs = list(
                  list(className = 'dt-center', targets = c(0, 1, 2, 3)),
                  list(width = '80px',  targets = 0),
                  list(width = '160px', targets = 1),
                  list(width = '120px', targets = 2),
                  list(width = '300px', targets = 3)
                )
              ),
              width = "100%",
              colnames = c("ID Client", "Probabilité Churn", "Classe", "Commentaire")
    )
  }, server = FALSE)
  
}


#================#
#   LANCER APP   #
#================#
shinyApp(ui = ui, server = server)


