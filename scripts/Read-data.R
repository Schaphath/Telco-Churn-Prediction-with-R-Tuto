
# read data 
path.churn <- here::here("data", "process")
churn <- read.csv(paste(path.churn, "churn_final.csv", sep = "/"), header = T)
