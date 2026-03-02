
library(tensorflow)
library(keras3)
library(dplyr)
library(rsample)


# read data 
path.churn <- here::here("data", "process")
churn <- read.csv(paste(path.churn, "churn_final.csv", sep = "/"), header = T)

#churn$Churn <- as.factor(churn$Churn)



# Train / Test split (80/20)
set.seed(123)

split <- initial_split(churn, prop = 0.8)
train_data <- training(split)
test_data  <- testing(split)

x_train <- as.matrix(select(train_data, -Churn))
y_train <- as.matrix(train_data$Churn)

x_test  <- as.matrix(select(test_data, -Churn))
y_test  <- as.matrix(test_data$Churn)

# Nombre de variables explicatives
n_features <- ncol(x_train)

# Architecture réseau
model <- keras_model_sequential(input_shape = c(n_features))

model |>
  layer_dense(units = 62, activation = "relu") |>
  layer_dropout(rate = 0.2) |>
  layer_dense(units = 32, activation = "relu") |>
  layer_dropout(rate = 0.2) |>
  layer_dense(units = 1, activation = "sigmoid")

summary(model)


# Compilation
model |> compile(
  loss = "binary_crossentropy",
  optimizer = optimizer_adam(),
  metrics = c("accuracy")
)

# Entraînement
history <- model |> fit(
  x_train, y_train,
  epochs = 50,
  batch_size = 32,
  validation_split = 0.2
)

# Évaluation
model |> evaluate(x_test, y_test)



