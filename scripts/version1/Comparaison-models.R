
library(caret)
library(pROC)
library(dplyr)
library(ggplot2)


# 0. read data 
source("scripts/Read-data.R")

# 1. Train / Test Split 
set.seed(123)
train_index <- createDataPartition(churn$Churn, p = 0.8, list = FALSE)

train_data <- churn[train_index, ]
test_data  <- churn[-train_index, ]
y_test <- test_data$Churn   


# 2. Charger les modèles
source("scripts/Regression-logistique.R")
logit_results <- model_results

source("scripts/Random-forest.R")
rf_results <- model_results

source("scripts/Xgboost-classifier.R")
xgb_results <- model_results

source("tuning-model/Tuning-Xgboost-model.R")
xgb_train_results <- model_results



# 3. Fonction métriques
compute_metrics <- function(results, model_name) {
  
  cm <- confusionMatrix(
    factor(results$pred_class),
    factor(y_test),
    positive = "1"
  )
  
  roc_obj <- roc(y_test, 
                 results$pred_prob, 
                 levels = c(0,1), 
                 direction = "<")
  
  data.frame(
    Model = model_name,
    Accuracy = as.numeric(cm$overall["Accuracy"]),
    Precision = as.numeric(cm$byClass["Precision"]),
    Recall = as.numeric(cm$byClass["Recall"]),
    F1 = as.numeric(cm$byClass["F1"]),
    AUC = as.numeric(auc(roc_obj))   # ← correction ici
  )
}


# 4. Tableau comparatif
results_table <- bind_rows(
  compute_metrics(logit_results, "Logistic Regression"),
  compute_metrics(rf_results, "Random Forest"),
  compute_metrics(xgb_results, "XGBoost"), 
  compute_metrics(xgb_train_results, "XGBoost_tuning")
)

print(results_table)


# 5. Courbes ROC comparées
roc_logit <- roc(y_test, logit_results$pred_prob, levels = c(0,1), direction = "<")
roc_rf    <- roc(y_test, rf_results$pred_prob, levels = c(0,1), direction = "<")
roc_xgb   <- roc(y_test, xgb_results$pred_prob, levels = c(0,1), direction = "<")

plot(roc_logit, col = "blue", main = "ROC Curve Comparison")
plot(roc_rf, col = "green", add = TRUE)
plot(roc_xgb, col = "red", add = TRUE)

legend(
  "bottomright",
  legend = c("Logistic", "Random Forest", "XGBoost"),
  col = c("blue", "green", "red"),
  lwd = 2
)

