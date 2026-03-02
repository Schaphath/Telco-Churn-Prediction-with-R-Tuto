
# read data 
path.churn <- here::here("data", "process")
churn <- read.csv(paste(path.churn, "churn_final_version2.csv", sep = "/"), header = T)
