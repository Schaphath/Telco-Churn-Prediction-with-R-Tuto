

# Auteur : @Schaphath-Madiba


#=============#
#  Read data  #
#=============#
library(dplyr)
source("scripts_R/version2/Read-data-version2.R")


#===============#
#  Echantillon  #
#===============#
set.seed(123)  

n_sample <- 150
indices <- sample(nrow(churn), size = n_sample, replace = FALSE)

data_test <- churn[indices, ]

rownames(data_test) <- NULL

head(data_test)


#========#
#  Save  #
#========#
write.csv(data_test, file = "app/data_test.csv",row.names = F)

