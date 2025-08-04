constructLabyrinth <- function() {
  # In der Funktion wird jede Zeile des Labyrinths Stück für Stück zusammengesetzt. 
  
  startzeilen <- paste0("   S\n", "   |\n", " | v |__________________________________\n")
  
  zeile1 <- "|   _____________ |____  |  _________ |\n"
  zeile2 - "|  _____   ____|_______| | |_  _|   | |\n"
  zeile3 <- "| |___  | |  __________  | | |_ | | | |\n"
  zeile4 <- zeile3
  i <- c(2, 7, 12, 24, 27, 29, 31)
  j <- c(3, 8, 13, 25, 28, 30, 32)
  for (count in 1 bis 7){
    substr(zeile4, i[count], j[count]) <- "__"
  }
  substr(zeile4, 17, 18) <- " |"
  zeile5 <- paste0("|   |  _|", strrep("_",25), "| | |\n")
  zeile6 <- "| |___|    |  __________  | ________| |\n"
  piece1 <- "|________|"
  piece2 <- "_____"
  zeile7 <- paste0(piece1, " | |  ______  | | |  ", piece2, "  |\n"
  zeile8 <- paste0(|    |   | | | ", piece1, " | |_______| |\n")
  zeile9 <- paste0("| |____|___| |____________| |", piece2, "  | |\n")
  zeile10 <- "|_  | _   __  | ____________| |  ___| |\n"
  zeile11 <- "  | |__| |____|________  |    | |   | |\n"
  schlusszeilen <- paste("  | |  | |             | |    | |   | |\n", "  5     3               4      7     1   \n" )
  
  labyrinth <- paste(zeile1, zeile2, zeile3, zeile4, zeile5, zeile6, zeile7, zeile8, zeile9, zeile10, zeile11)
  labyrinth <- paste(startzeilen, labyrinth, schlusszeile)
  
  # Funktioniert ähnlich wie print  
  cat(labyrinth)
}

constructLabyrinth()