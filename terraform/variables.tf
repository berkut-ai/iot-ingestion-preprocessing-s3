variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "eu-west-1"
}

variable "project_prefix" {
  description = "Prefix for resource naming"
  type        = string
  default     = "truck-telemetry-demo"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "glue_database_name" {
  description = "AWS Glue Data Catalog database name"
  type        = string
  default     = "truck-db-demo"
}

variable "glue_table_name" {
  description = "AWS Glue Data Catalog table name"
  type        = string
  default     = "telemetry"
}

variable "thing_name" {
  description = "AWS IoT Core Thing name"
  type        = string
  default     = "truck"
}

variable "certs_output_dir" {
  description = "Local directory where IoT certificates and .env will be saved"
  type        = string
  default     = "../certs"
}