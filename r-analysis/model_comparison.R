# Model comparison for the Philips coffee maker course case.
# Based on the course's Project 5 sample code.
library(flexmix)

# In the file picker, select the course-provided coffeemakers_long.csv.
choices <- read.csv(file.choose())

# Compare one to four segments, using three starts per model.
models <- stepFlexmix(
  Choice ~ Philips + Krups + Capacity5 + Capacity10 +
    Price59 + Price79 + Filter + Grinder | Respondent,
  model = FLXMRcondlogit(strata = ~ experiment),
  data = choices,
  k = 1:4,
  nrep = 3,
  control = list(verbose = 0)
)

print(models)

# Select the model with the lowest BIC.
selected_model <- getModel(models, "BIC")
print(summary(selected_model))
