variable "role_name"      { type = string }
variable "warehouse_name" { type = string }
variable "database_name"  { type = string }

resource "snowflake_role" "this" {
  name = var.role_name
}

resource "snowflake_grant_privileges_to_role" "warehouse" {
  role_name  = snowflake_role.this.name
  privileges = ["USAGE"]
  on_account_object {
    object_type = "WAREHOUSE"
    object_name = var.warehouse_name
  }
}

resource "snowflake_grant_privileges_to_role" "database" {
  role_name  = snowflake_role.this.name
  privileges = ["USAGE"]
  on_account_object {
    object_type = "DATABASE"
    object_name = var.database_name
  }
}

output "role_name" {
  value = snowflake_role.this.name
}