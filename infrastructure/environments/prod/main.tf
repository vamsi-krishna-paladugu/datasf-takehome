terraform {
  required_providers {
    snowflake = {
      source  = "Snowflake-Labs/snowflake"
      version = "~> 0.90"
    }
  }
}

provider "snowflake" {
  account = var.snowflake_account
  user    = var.snowflake_user
  role    = "ACCOUNTADMIN"
}

variable "snowflake_account" { type = string }
variable "snowflake_user"    { type = string }

module "public_access" {
  source         = "../../modules/snowflake_role"
  role_name      = "PUBLIC_ACCESS"
  warehouse_name = "COMPUTE_WH"
  database_name  = "DATASF_COMPENSATION"
}

module "hr_analyst" {
  source         = "../../modules/snowflake_role"
  role_name      = "HR_ANALYST"
  warehouse_name = "COMPUTE_WH"
  database_name  = "DATASF_COMPENSATION"
}

module "auditor" {
  source         = "../../modules/snowflake_role"
  role_name      = "AUDITOR"
  warehouse_name = "COMPUTE_WH"
  database_name  = "DATASF_COMPENSATION"
}