
######################################################################################################
####################### DOWNLOAD AND CURATE GBIF DATA ################################################
######################################################################################################

library(readxl) # To read the list
setwd("path/to/your/working_directory")

library(readxl)
datos <- read_xlsx("your_species_list.xlsx", sheet = 1)
species_list <- datos[, 1, drop = FALSE]
View(species_list)

### REPEAT WITH NATIVES
nativas <- read_xlsx("your_species_list.xlsx", sheet = 2)
nativas <- nativas[-c(93), ]
species_list <- nativas[, 1, drop = FALSE]

# =========================================================
# 1. Resolve names against the GBIF backbone
# (automatically includes synonyms)
# =========================================================
library(rgbif)

taxa <- name_backbone_checklist(species_list)

# View results
print(taxa[, c(
  "verbatim_name",
  "scientificName",
  "usageKey",
  "matchType"
)])

# =========================================================
# 2. Obtain accepted keys
# =========================================================
library(dplyr)

taxon_keys <- taxa %>%
  pull(usageKey) %>%
  unique() # Removes duplicate finalKeys that would lead to downloading the same data twice

print(taxon_keys)

# =========================================================
# 3. Create GBIF download
# - Spain
# - excludes fossils
# - excludes living specimens
# =========================================================
# pred() and pred_in() are rgbif functions used to build filtering predicates for GBIF downloads
# A "predicate" simply means: a condition that records must meet.

# fill in your gbif.org credentials
user <- "your_gbif_username"
pwd <- "your_gbif_password"
email <- "your_email@example.com"

download_key <- occ_download( # rgbif function to request an occurrence data download
  # Taxa
  pred_in("taxonKey", taxon_keys), # Unlike pred, pred_in is used when you want multiple possible values
  
  # Spain
  pred("country", "ES"),
  
  # Only records with coordinates
  pred("hasCoordinate", TRUE),
  
  # Exclude suspicious coordinates
  pred("hasGeospatialIssue", FALSE),
  
  # Exclude fossils
  pred_not(pred("basisOfRecord", "FOSSIL_SPECIMEN")),
  
  # Exclude botanical gardens, zoos, living collections
  pred_not(pred("basisOfRecord", "LIVING_SPECIMEN")),
  
  format = "SIMPLE_CSV",
  user = user, pwd = pwd, email = email
)

# =========================================================
# 6. Import downloaded data
# =========================================================
library(readxl)
gbif_data <- read_xlsx("path/to/your/downloaded_exotics_file.xlsx")

### TO REPEAT WITH NATIVES
gbif_data <- read.delim("path/to/your/downloaded_natives_file.csv", sep = "\t", quote = "", header = TRUE)

# =========================================================
# 7. Clean coordinates
# - centroids
# - sea
# - capitals
# - 0,0 coordinates
# =========================================================
library(dplyr)
library(CoordinateCleaner)

# =========================================================
# Convert coordinates to numeric
# =========================================================
gbif_data <- gbif_data %>%
  mutate(
    decimalLongitude = as.numeric(
      gsub(",", ".", decimalLongitude)
    ),
    decimalLatitude = as.numeric(
      gsub(",", ".", decimalLatitude)
    )
  )

# =========================================================
# Remove impossible coordinates
# =========================================================
gbif_data <- gbif_data %>%
  filter(
    !is.na(decimalLongitude),
    !is.na(decimalLatitude),
    decimalLatitude >= -90,
    decimalLatitude <= 90,
    decimalLongitude >= -180,
    decimalLongitude <= 180
  )

# =========================================================
# Clean coordinates (centroids, sea, zeros, institutions...)
# =========================================================
clean_flags <- clean_coordinates(
  x = gbif_data,
  lon = "decimalLongitude",
  lat = "decimalLatitude",
  species = "species",
  tests = c(
    "centroids",
    "seas",
    "zeros",
    "equal",
    "institutions"
  )
)

# =========================================================
# 8. Keep only valid records
# =========================================================
gbif_clean <- clean_flags %>%
  filter(.summary == TRUE)

# =========================================================
# 9. Export clean CSV
# =========================================================
write.csv(
  gbif_clean,
  "your_output_filename.csv",
  row.names = FALSE
)

