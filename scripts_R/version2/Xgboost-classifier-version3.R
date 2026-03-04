


##========================================##
##     ENTRAINEMENT MODELE XGBOOST        ##
##========================================##


#=============#
#  Packages   #
#=============#
library(xgboost)
library(caret)
library(pROC)


#=============#
#  Read data  #
#=============#
source("scripts/version2/Read-data-version2.R")


#==============#
#  Split data  #
#==============#
set.seed(123)
train_index <- createDataPartition(churn$Churn, p = 0.8, list = FALSE)
train_data  <- churn[ train_index, ]
test_data   <- churn[-train_index, ]



#============================#
#  Mise en forme de données  #
#============================#
x_train <- as.matrix(train_data[, names(train_data) != "Churn"])
y_train <- train_data$Churn

x_test  <- as.matrix(test_data[,  names(test_data)  != "Churn"])
y_test  <- test_data$Churn



#======================================#
#  Gestion des classes déséquilibrées  #
#======================================#
scale_pos <- sum(y_train == 0) / sum(y_train == 1)

dtrain <- xgb.DMatrix(data = x_train, label = y_train)
dtest  <- xgb.DMatrix(data = x_test,  label = y_test)


#====================#
#  Cross validation  #
#====================#
grid <- expand.grid(
  max_depth        = c(3, 5, 7),
  eta              = c(0.01, 0.05, 0.1),
  subsample        = c(0.7, 0.9),
  colsample_bytree = c(0.7, 0.9)
)


#===================#
# Pré-entrainement  #
#===================#
best_auc   <- 0
best_params <- NULL

for (i in seq_len(nrow(grid))) {
  
  params_i <- list(
    objective        = "binary:logistic",
    eval_metric      = "auc",
    max_depth        = grid$max_depth[i],
    eta              = grid$eta[i],
    subsample        = grid$subsample[i],
    colsample_bytree = grid$colsample_bytree[i],
    scale_pos_weight = scale_pos,
    seed             = 123
  )
  
  cv <- xgb.cv(
    params               = params_i,
    data                 = dtrain,
    nrounds              = 500,
    nfold                = 5,
    early_stopping_rounds = 20,
    verbose              = 0
  )
  
  auc_i <- max(cv$evaluation_log$test_auc_mean)
  
  if (auc_i > best_auc) {
    best_auc    <- auc_i
    best_params <- params_i
    best_nrounds <- cv$best_iteration
  }
}

cat(sprintf("Best CV AUC: %.4f | nrounds: %d\n", best_auc, best_nrounds))
cat("Best params:\n"); print(best_params)



#================#
#  Entrainement  #
#================#
best_params$seed <- NULL

xgb_model <- xgb.train(
  params    = best_params,
  data      = dtrain,
  nrounds   = best_nrounds,
  watchlist = list(train = dtrain, eval = dtest),
  print_every_n = 50,
  verbose   = 1
)



#==============#
#  Evaluation  #
#==============#
seuil <- 0.5
pred_prob  <- predict(xgb_model, dtest)
pred_class <- factor(as.integer(pred_prob > seuil), levels = c(0, 1))



#========================#
#  Matrice de confusion  #
#========================#
conf.matrix2 <- confusionMatrix(pred_class, factor(y_test,levels = c(0, 1)), positive = "1")
conf.matrix2


#=======#
#  ROC  #
#=======#
roc_obj <- roc(
  response  = y_test,
  predictor = pred_prob,
  levels    = c(0, 1),
  direction = "<",
  quiet     = TRUE
)

cat("AUC:", auc(roc_obj), "\n")
plot(roc_obj, print.auc = TRUE, main = "ROC – XGBoost - Version 2")



#============================#
#  Importance des variables  #
#============================#
importance_matrix <- xgb.importance(feature_names = colnames(x_train), model = xgb_model)
xgb.plot.importance(importance_matrix, main = "Variable Importance – XGBoost - Version 2")



#=============#
#  Résultats  #
#=============#
model_results_xgb2 <- list(
  pred_prob  = pred_prob,
  pred_class = pred_class
)


#==========================#
#  Sauvegarder des models  #
#==========================#
# saveRDS(xgb_model, "models/xgb-model-version2.rds")

xgb.save(xgb_model, "models/xgb-model-version2.xgb")
saveRDS(colnames(x_train), "models/xgb-model-version2-features.rds")



