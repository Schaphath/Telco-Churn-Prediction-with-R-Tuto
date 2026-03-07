

# Auteur : @Schaphath-Madiba


#============#
#  Packages  #
#============#
library(xgboost)
library(pdp)        # partial dependence plots
library(SHAPforxgboost)  # plots SHAP pour XGBoost
library(ggplot2)
library(caret)



#=============#
#  Read data  #
#=============#
source("scripts_R/version2/Read-data-version2.R")



#==============#
#  Split data  #
#==============#
set.seed(123)
train_index <- createDataPartition(churn$Churn, p = 0.8, list = FALSE)
train_data  <- churn[ train_index, ]
test_data   <- churn[-train_index, ]



#=========================#
#  Charger les artefacts  #
#=========================#
features <- readRDS("models/xgb-model-version2-features.rds")
model_path <- "models/xgb-model-version2.xgb"
xgb_model <- xgb.load(model_path)



#========================#
#  Importance standard   # 
#========================#
importance_matrix <- xgb.importance(
  feature_names = features,
  model         = xgb_model
)


#===============================#
#  Importance globale via SHAP  # 
#===============================#
x_test_mat <- as.matrix(test_data[, features])
names(x_test_mat) <- features

shap_values_glob <- shap.values(
  xgb_model = xgb_model,
  X_train   = x_test_mat
)


#======================================#
#  Rank des features par |SHAP| moyen  #
#======================================#
shap_values_glob$mean_shap_score

shap.plot.summary.wrap2(
  shap_score = shap_values_glob$shap_score,
  X          = x_test_mat,
  top_n      = 10,
  dilute     = FALSE
)

