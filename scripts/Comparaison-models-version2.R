# 
# library(caret)
# library(pROC)
# library(dplyr)
# library(ggplot2)
# 
# 
# # 0. read data 
# source("scripts/Read-data-version2.R")
# 
# # 1. Train / Test Split 
# set.seed(123)
# train_index <- createDataPartition(churn$Churn, p = 0.8, list = FALSE)
# 
# train_data <- churn[train_index, ]
# test_data  <- churn[-train_index, ]
# y_test <- test_data$Churn   
# 
# 
# # 2. Charger les modèles
# source("scripts/Regression-logistique-version2.R")
# logit_results <- model_results_log
# 
# source("scripts/Random-forest-version2.R")
# rf_results <- model_results_forest
# 
# source("scripts/Xgboost-classifier-version2.R")
# xgb_results2 <- model_results_xgb2
# 
# source("scripts/Xgboost-classifier-version3.R")
# xgb_results3 <- model_results_xgb3
# 
# 
# 
# # 3. Fonction métriques
# compute_metrics <- function(results, model_name) {
#   
#   cm <- confusionMatrix(
#     factor(results$pred_class),
#     factor(y_test),
#     positive = "1"
#   )
#   
#   roc_obj <- roc(y_test, 
#                  results$pred_prob, 
#                  levels = c(0,1), 
#                  direction = "<")
#   
#   data.frame(
#     Model = model_name,
#     Accuracy = as.numeric(cm$overall["Accuracy"]),
#     Precision = as.numeric(cm$byClass["Precision"]),
#     Recall = as.numeric(cm$byClass["Recall"]),
#     F1 = as.numeric(cm$byClass["F1"]),
#     AUC = as.numeric(auc(roc_obj))   
#   )
# }
# 
# 
# # 4. Tableau comparatif
# results_table <- bind_rows(
#   
#   compute_metrics(logit_results, "Logistic_Regression"),
#   compute_metrics(rf_results, "Random_Forest"),
#   compute_metrics(xgb_results2, "xgb_results2"), 
#   compute_metrics(xgb_results3, "xgb_results3")
# )
# 
# 
# print(results_table)
# 
# 
# # 5. Courbes ROC comparées
# roc_logit <- roc(y_test, logit_results$pred_prob, levels = c(0,1), direction = "<")
# roc_rf    <- roc(y_test, rf_results$pred_prob, levels = c(0,1), direction = "<")
# roc_xgb   <- roc(y_test, xgb_results$pred_prob, levels = c(0,1), direction = "<")
# 
# plot(roc_logit, col = "blue", main = "ROC Curve Comparison")
# plot(roc_rf, col = "green", add = TRUE)
# plot(roc_xgb, col = "red", add = TRUE)
# 
# legend(
#   "bottomright",
#   legend = c("Logistic", "Random Forest", "XGBoost"),
#   col = c("blue", "green", "red"),
#   lwd = 2
# )
# 
