setwd("TODO")

numbers_to_string <- function(numeric_values) {
  raw_values <- as.raw(numeric_values)
  result_string <- rawToChar(raw_values)
  return(result_string)
}

input <- read.csv("ressources/Zahlencode_Tuer.csv")$x

# Entschlüsselt den Input!