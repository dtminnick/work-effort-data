# work-effort-data
A synthetic data generator for retirement-services transaction processing environments.

# Overview
This repository contains code used to generate a realistic synthetic dataset for evaluating hierarchical Bayesian models of operational work effort.

The project was developed to support a simulation study involving retirement-services transactions while avoiding the use of proprietary operational data. Although the generated data are synthetic, the simulation was designed to reflect the structure and general characteristics of a real operational environment, including transaction types, workload complexity, workforce proficiency, and processing-location differences.

The resulting dataset can be used for:

* Bayesian hierarchical modeling
* Parameter-recovery studies
* Workforce-planning simulations
* Capacity-planning analyses
* Operational forecasting exercises
* Statistical education and research

# Simulated Environment
The simulation represents a retirement-services operations group responsible for processing participant transactions.

# Load the Dataset Directly from GitHub

```{r}
download.file(
  "https://raw.githubusercontent.com/dtminnick/work-effort-data/main/data/model_data.rds",
  destfile = "model_data.rds",
  mode = "wb"
)

model_data <- readRDS("model_data.rds")
```
# Load Ground-Truth Parameters

```{r}
download.file(
  "https://raw.githubusercontent.com/dtminnick/work-effort-data/main/data/truth_parameters.rds",
  destfile = "truth_parameters.rds",
  mode = "wb"
)

truth_parameters <- readRDS("truth_parameters.rds")
```

# Transaction Types
The synthetic data include the following transaction categories:

* Distribution,
* Rollover,
* Participant Loan,
* Beneficiary Change,
* Contribution Correction, and
* Qualified Domestic Relations Order (QDRO).

# Workforce Structure
The simulated workforce consists of associates assigned to three operational environments:

* Onshore,
* Offshore Captive, and
* Offshore Vendor.

Associates vary in proficiency and are assigned individual random effects to represent differences in experience, efficiency, and subject-matter expertise.

# Case Complexity
Transactions are assigned one of three complexity levels:

* Low,
* Medium, and
* High.

Complexity distributions vary by processing location to reflect realistic workload-assignment practices.

# Data Generation Process
Processing effort is generated using a lognormal data-generating process.

Expected effort is influenced by:

* Transaction type,
* Transaction complexity,
* Associate proficiency,
* Processing location, and
* Associate-specific random effects.

A lognormal distribution is used because processing times are strictly positive and operational effort data are often right-skewed.

# Output Variables
The generated dataset includes:

| Variable           | Description                       |
| ------------------ | --------------------------------- |
| case_id            | Unique transaction identifier     |
| associate_id       | Processing associate              |
| location           | Processing location               |
| proficiency        | Associate proficiency score       |
| proficiency_z      | Standardized proficiency score    |
| case_type          | Transaction category              |
| complexity         | Complexity classification         |
| effort_minutes     | Simulated processing effort       |
| log_effort_minutes | Log-transformed processing effort |

# Intended Use
This repository is designed for simulation-based analytics and should not be interpreted as representing actual business performance, operational metrics, staffing practices, or transaction volumes.

All generated data are synthetic and intended solely for modeling, educational, and research purposes.

# Related Project
The dataset was originally created to support a hierarchical Bayesian analysis of processing effort in retirement services operations. The accompanying analysis evaluated:

* Recovery of known simulation parameters,
* Estimation of transaction-type effects,
* Complexity effects,
* Location effects,
* Associate-level variation,
* Posterior prediction of future workload, and
* Operational improvement and savings scenarios.

# License
MIT License
