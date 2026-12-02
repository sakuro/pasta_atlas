variable "app_name" {
  type    = string
  default = "pasta-atlas"
}

variable "environment" {
  type    = string
  default = "production"
}

variable "aws_region" {
  type    = string
  default = "ap-northeast-1"
}

variable "app_domain_name" {
  type    = string
  default = "pasta-atlas.app"
}

# Served by the same distribution, but the maintenance function redirects them to app_domain_name.
variable "app_additional_domain_names" {
  type    = list(string)
  default = ["pasta-atlas.layer8.works"]
}

variable "maps_domain_name" {
  type    = string
  default = "maps.pasta-atlas.app"
}

variable "maps_additional_domain_names" {
  type    = list(string)
  default = ["maps.pasta-atlas.layer8.works"]
}

variable "cloudflare_zone_names" {
  type    = list(string)
  default = ["pasta-atlas.app", "layer8.works"]

  validation {
    condition = alltrue([
      for name in concat([var.app_domain_name], var.app_additional_domain_names, [var.maps_domain_name], var.maps_additional_domain_names) :
      length([for zone in var.cloudflare_zone_names : zone if name == zone || endswith(name, ".${zone}")]) == 1
    ])
    error_message = "Every application and tiles domain name must be in exactly one of cloudflare_zone_names."
  }
}

variable "allowed_origins" {
  type    = list(string)
  default = ["https://pasta-atlas.app", "https://pasta-atlas.layer8.works"]
}

variable "db_username" {
  type    = string
  default = "master"
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "cloudfront_price_class" {
  type    = string
  default = "PriceClass_100"
}

variable "presigned_url_expiry" {
  type    = number
  default = 3600

  validation {
    condition     = var.presigned_url_expiry >= 1 && floor(var.presigned_url_expiry) == var.presigned_url_expiry
    error_message = "presigned_url_expiry must be an integer of at least 1."
  }
}

variable "stale_upload_days" {
  type    = number
  default = 7

  validation {
    condition     = var.stale_upload_days >= 1 && floor(var.stale_upload_days) == var.stale_upload_days
    error_message = "stale_upload_days must be an integer of at least 1."
  }
}

variable "max_upload_image_bytes" {
  type    = number
  default = 655360

  validation {
    condition     = var.max_upload_image_bytes >= 1 && floor(var.max_upload_image_bytes) == var.max_upload_image_bytes
    error_message = "max_upload_image_bytes must be an integer of at least 1."
  }
}

variable "max_upload_image_count" {
  type    = number
  default = 10000

  validation {
    condition     = var.max_upload_image_count >= 1 && floor(var.max_upload_image_count) == var.max_upload_image_count
    error_message = "max_upload_image_count must be an integer of at least 1."
  }
}

variable "github_client_id" {
  type    = string
  default = "Ov23liGNU3RVMN2XrLUC"
}

variable "discord_client_id" {
  type    = string
  default = "1506102791695761548"
}

variable "create_bastion" {
  type    = bool
  default = false
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["172.31.128.0/20", "172.31.144.0/20"]
}

variable "lambda_runtime" {
  type    = string
  default = "ruby4.0"
}

variable "web_adapter_layer_arn" {
  type    = string
  default = "arn:aws:lambda:ap-northeast-1:753240598075:layer:LambdaAdapterLayerArm64:30"
}

variable "app_memory_size" {
  type    = number
  default = 1024
}

variable "app_reserved_concurrency" {
  type    = number
  default = 10
}

variable "admin_iam_user_names" {
  description = "Existing IAM users that may assume the admin role. Set it outside the repository (for example as a workspace variable)."
  type        = list(string)

  validation {
    condition     = length(var.admin_iam_user_names) > 0
    error_message = "At least one IAM user must be allowed to assume the admin role."
  }
}

variable "admin_memory_size" {
  type    = number
  default = 1024
}

variable "admin_reserved_concurrency" {
  type    = number
  default = 2
}

variable "alarm_email" {
  description = "Address that receives CloudWatch alarm notifications. The subscription must be confirmed from the email."
  type        = string
  default     = null
}
