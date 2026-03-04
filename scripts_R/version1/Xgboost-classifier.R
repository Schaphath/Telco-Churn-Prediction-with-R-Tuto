
library(xgboost)
library(caret)
library(pROC)
library(dplyr)


# read data 
source("scripts/Read-data.R")


set.seed(123)

# Split train / test
train_index <- createDataPartition(churn$Churn, p = 0.8, list = FALSE)

train_data <- churn[train_index, ]
test_data  <- churn[-train_index, ]

# Séparer X et y
x_train <- as.matrix(select(train_data, -Churn))
y_train <- train_data$Churn

x_test  <- as.matrix(select(test_data, -Churn))
y_test  <- test_data$Churn



dtrain <- xgb.DMatrix(data = x_train, label = y_train)
dtest  <- xgb.DMatrix(data = x_test, label = y_test)


params <- list(
  objective = "binary:logistic",   
  eval_metric = "auc",             
  max_depth = 2,
  eta = 0.1,
  subsample = 0.8,
  colsample_bytree = 0.8
)

watchlist <- list(train = dtrain, eval = dtest)

xgb_model <- xgb.train(
  params = params,
  data = dtrain,
  nrounds = 500,
  watchlist = watchlist,
  early_stopping_rounds = 20,
  print_every_n = 10
)


pred_prob <- predict(xgb_model, dtest)

# Convertir en classes (seuil 0.5)
pred_class <- ifelse(pred_prob > 0.5, 1, 0)


confusionMatrix(
  factor(pred_class),
  factor(y_test), 
  positive = "1"
)



roc_obj <- roc(
  response = y_test,
  predictor = pred_prob,
  levels = c(0,1),
  direction = "<"
)


auc(roc_obj)


plot(roc_obj, print.auc = TRUE)



importance_matrix <- xgb.importance(
  feature_names = colnames(x_train),
  model = xgb_model
)

xgb.plot.importance(importance_matrix)



model_results <- list(
  pred_prob = pred_prob,
  pred_class = pred_class
)
