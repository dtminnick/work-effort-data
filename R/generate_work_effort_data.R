
# Set seed.

set.seed(91210)

# Simulation parameters.

n_associates <- 40; n_cases <- 6000

# Case types and their true baseline median effort (minutes).

case_types <- c("Distribution", "Rollover", "Participant Loan",
                "Beneficiary Change", "Contribution Correction", "QDRO")

baseline_median <- c("Distribution" = 20, "Rollover" = 28,
                     "Participant Loan" = 35, "Beneficiary Change" = 18,
                     "Contribution Correction" = 45, "QDRO" = 70)

# Complexity effects on processing effort; low complexity is reference category.

complexity_effect <- c("Low" = 0, "Medium" = log(1.35), "High" = log(1.80))

# Associate proficiency effect.

proficiency_beta <- -0.12

# Location effects.

location_effect <- c("Onshore" = 0, "Offshore Captive" = log(1.05),
                     "Offshore Vendor" = log(1.10))

# Associate-level variation.

associate_sd <- 0.12

# Case-level residual variation.

residual_sd <- 0.35

# Create associate population.

associates <- data.frame(associate_id = sprintf("A%03d", 1:n_associates),
                         location = c(rep("Onshore", 15),
                                      rep("Offshore Captive", 15),
                                      rep("Offshore Vendor", 10)))

# Location-specific proficiency distributions.

associates$proficiency <- NA

associates$proficiency[associates$location == "Onshore"] <- 
    pmin(pmax(rnorm(15, mean = 7.5, sd = 1.5), 1), 10) # 8/1

associates$proficiency[associates$location == "Offshore Captive"] <- 
    pmin(pmax(rnorm(15, mean = 7.0, sd = 1.5), 1), 10) # 7/1

associates$proficiency[associates$location == "Offshore Vendor"] <- 
    pmin(pmax(rnorm(10, mean = 6.5, sd = 1.5), 1), 10) # 6/1

# Standardize proficiency.

associates$proficiency_z <- as.numeric(scale(associates$proficiency))

# Associate random effects.

associates$associate_effect <- rnorm(n_associates, mean = 0, sd = associate_sd)

# Generate individual cases.

cases <- data.frame(case_id = sprintf("C%05d", 1:n_cases),
                    associate_id = sample(associates$associate_id,
                                          n_cases,
                                          replace = TRUE))

# Attach associate information.

associate_index <- match(cases$associate_id, associates$associate_id)

cases$location <- associates$location[associate_index]

cases$proficiency <- associates$proficiency[associate_index]

cases$proficiency_z <- associates$proficiency_z[associate_index]

cases$associate_effect <- associates$associate_effect[associate_index]

# Generate case type.

cases$case_type <- sample(case_types, n_cases, replace = TRUE)

# Generate complexity conditional on location.

cases$complexity <- NA

for (i in seq_len(n_cases)) {
    
    cases$complexity[i] <- switch(cases$location[i],
                                  "Onshore" = sample(c("Low", "Medium", "High"),
                                                     size = 1,
                                                     prob = c(0.20, 0.45, 0.35)),
                                  "Offshore Captive" = sample(c("Low", "Medium", "High"),
                                                              size = 1,
                                                              prob = c(0.35, 0.45, 0.20)),
                                  sample(c("Low", "Medium", "High"),
                                         size = 1,
                                         prob = c(0.55, 0.35, 0.10)))
    
}

# Calculate true expected log effort.

log_effort <- log(baseline_median[cases$case_type]) +
    complexity_effect[cases$complexity] +
    proficiency_beta * cases$proficiency_z +
    location_effect[cases$location] +
    cases$associate_effect

# Generate observed effort.

cases$effort_minutes <- rlnorm(n_cases,
                               meanlog = log_effort,
                               sdlog = residual_sd)

cases$log_effort_minutes <- log(cases$effort_minutes)

# Final modeling dataset.

model_data <- cases[, c("case_id", "associate_id", "location", "proficiency",
                        "proficiency_z", "case_type", "complexity", "effort_minutes",
                        "log_effort_minutes")]

# Convert categorical variables to factors.

model_data$associate_id <- factor(model_data$associate_id)

model_data$location <- factor(model_data$location,
                              levels = c("Onshore", "Offshore Captive", "Offshore Vendor"))

model_data$case_type <- factor(model_data$case_type,
                               levels = c("Beneficiary Change", "Distribution",
                                          "Rollover", "Participant Loan",
                                          "Contribution Correction", "QDRO"))

model_data$complexity <- factor(model_data$complexity,
                                levels = c("Low", "Medium", "High"))

# Ground truth for model evaluation.

truth_case_type <- data.frame(case_type = case_types,
                              baseline_median = unname(baseline_median))

truth_complexity <- data.frame(complexity = names(complexity_effect),
                               effort_multiplier = exp(complexity_effect))

truth_location <- data.frame(location = names(location_effect),
                             effort_multiplier = exp(location_effect))

truth_associates <- associates[, c("associate_id", "location", "proficiency",
                                   "associate_effect")]

truth_parameters <- list(case_type = truth_case_type,
                         complexity = truth_complexity,
                         location = truth_location,
                         associates = truth_associates,
                         proficiency_beta = proficiency_beta,
                         associate_sd = associate_sd,
                         residual_sd = residual_sd)

# Save Data Products

dir.create("data", showWarnings = FALSE)

# Primary modeling dataset

saveRDS(model_data, file = "data/model_data.rds")

# Ground-truth simulation parameters

saveRDS(truth_parameters, file = "data/truth_parameters.rds")

# Optional CSV exports for non-R users

write.csv(model_data, file = "data/model_data.csv", row.names = TRUE)

write.csv(truth_case_type, file = "data/truth_case_type.csv", row.names = TRUE)

write.csv(truth_complexity, file = "data/truth_complexity.csv", row.names = TRUE)

write.csv(truth_location, file = "data/truth_location.csv", row.names = TRUE)

write.csv(truth_associates, file = "data/truth_associates.csv", row.names = TRUE)

# Create a compact parameter table useful for parameter recovery analyses

ground_truth <- data.frame(parameter = c("proficiency_beta", "associate_sd", "residual_sd"),
                           value = c(proficiency_beta, associate_sd, residual_sd))

saveRDS(ground_truth, file = "data/ground_truth.rds")

write.csv(ground_truth, file = "data/ground_truth.csv", row.names = TRUE)

cat("\nSynthetic datasets successfully saved:\n\n",
    "- data/model_data.rds\n",
    "- data/truth_parameters.rds\n",
    "- data/ground_truth.rds\n",
    "- CSV exports\n\n")
