
read_xlsx("directory/PCNueEsp.xlsx")

datos <- PCNueEsp

# Create the COD_ID field
datos$COD_ID <- paste0(
  sprintf("%02d", datos$COD_PROVINCIA),  # always 2 digits
  sprintf("%04d", datos$ESTADILLO),      # optional: also pads estadillo
  datos$CLASE,
  datos$SUBCLASE
)

# View the first results
head(datos$COD_ID)

# Export the dataframe to CSV
write.csv(
  datos,
  "PCNueEsp_ID.csv",
  row.names = FALSE
)

# NNT - COORDINATES Merge:

library(readxl)

# Read the CSV and Excel files
data1 <- read.csv("directory/PCNueEsp_ID.csv")
data2 <- read_xlsx("directory/CoordIFN.xlsx")

# Merge using the PARCELA field
datos_unidos <- merge(
  data1,
  data2,
  by = "PARCELA",
  all = TRUE
)

# Export result
write.csv(
  datos_unidos,
  "PCNueEsp_Coord.csv",
  row.names = FALSE
)

data <- read.csv("directory/PCNueEsp_Coord.csv")

# Vector with the required numeric codes (as text)
codExot <- c(
  "307", "207", "17", "18", "33", "258", "92", "376", "62", "61", 
  "392", "79", "279", "48", "11", "292", "364", "64", "264", "236", 
  "235", "27", "28", "34", "457", "356", "217", "317", "464", "336", 
  "436", "275", "435", "335"
)

codNativ <- c(
  "31", "32", "76", "276", "476", "676", "576", "54", "68", "778", 
  "278", "578", "373", "273", "9100", "98", "72", "13", "67", "7103", 
  "478", "900", "74", "515", "415", "315", "215", "36", "1102", "500", 
  "71", "299", "300", "55", "255", "355", "65", "75", "37", "237", 
  "39", "38", "238", "94", "12", "499", "599", "66", "8", "24", 
  "25", "26", "23", "21", "22", "111", "9300", "51", "58", "52", 
  "395", "495", "1095", "595", "47", "105", "44", "45", "244", "42", 
  "243", "43", "41", "46", "344", "6122", "96", "257", "357", "557", 
  "657", "757", "857", "957", "97", "378", "678", "253", "14", "219", 
  "277", "377", "256", "56"
)

# 4. Filter and extract the two data subsets
data_exoticos <- data[data$COD_ESPECIE %in% codExot, ]
data_nativos  <- data[data$COD_ESPECIE %in% codNativ, ]

# 5. Export to two new independent CSV files in the same path
# We use row.names = FALSE to avoid creating an extra column with row numbers
write.csv(data_exoticos, "directory/PCNueEsp_Exoticos.csv", row.names = FALSE)
write.csv(data_nativos,  "directory/PCNueEsp_Nativos.csv",  row.names = FALSE)

