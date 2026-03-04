

# Packages
library(randomForest)
library(caret)
library(pROC)
library(dplyr)


# read data 
source("scripts/Read-data.R")


set.seed(123)
train_index <- createDataPartition(churn$Churn, p = 0.8, list = FALSE)

train_data <- churn[train_index, ]
test_data  <- churn[-train_index, ]

train_data$Churn <- factor(train_data$Churn, levels = c(0,1))
test_data$Churn  <- factor(test_data$Churn, levels = c(0,1))


rf_model <- randomForest(
  Churn ~ .,
  data = train_data,
  ntree = 1000,
  mtry = floor(sqrt(ncol(train_data)-1)),
  importance = TRUE
)

print(rf_model)

pred_class <- predict(rf_model, test_data)
pred_prob  <- predict(rf_model, test_data, type = "prob")[,2]


confusionMatrix(
  pred_class,
  test_data$Churn,
  positive = "1"
)


roc_obj <- roc(
  response = as.numeric(as.character(test_data$Churn)),
  predictor = pred_prob,
  levels = c(0,1), 
  direction = "<"
)


auc(roc_obj)


plot(roc_obj, print.auc = TRUE)


importance(rf_model)
varImpPlot(rf_model)


model_results <- list(
  pred_prob = pred_prob,
  pred_class = pred_class
)
